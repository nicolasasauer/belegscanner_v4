//! Grundmessung: der Ansatz des Beleglesers aus auto-kosten-tracker,
//! übertragen auf Kassenbon-Positionen.
//!
//! Übernommen sind die Teile, die dort zuverlässig laufen:
//! - Bonzeilen aus Koordinaten (`rowsFromBoxes`, siehe [`crate::rows`])
//! - Normalisierung in Zahlenkontexten („45, 03“, O → 0) und Datum mit
//!   Leerzeichen ([`crate::text`])
//! - Menge × Preis ≈ Betrag als Bestätigung, welche Zahlen zusammengehören
//! - allgemeine statt kettenspezifische Regeln (Schlüsselwörter für Summe,
//!   Zahlung, MwSt)
//!
//! Bewusst **nicht** enthalten, weil es das im Auto Tracker nicht gibt und
//! erst die Pipeline aus Konzept 3 (M2) bringt: Zonen, Betragsspalte,
//! Grundlinie mit Schräglage, Seitenüberlappung, Zeilentyp mit Konfidenz.
//! Die Engine ist damit eine ehrliche Grundlinie, gegen die M2 sich messen
//! muss.

use std::sync::OnceLock;

use regex::Regex;

use crate::checks::{self, CheckInput};
use crate::engine::{Engine, EngineContext};
use crate::ocr::OcrDocument;
use crate::receipt::{
    Item, ItemType, Payment, ReceiptResult, Status, Store, TaxLine, Unit, RESULT_SCHEMA_VERSION,
};
use crate::rows::{rows_from_document, Row};
use crate::text;

pub struct BaselineAkt;

fn re(cell: &'static OnceLock<Regex>, p: &str) -> &'static Regex {
    cell.get_or_init(|| Regex::new(p).unwrap())
}

pub(crate) fn is_subtotal(l: &str) -> bool {
    static R: OnceLock<Regex> = OnceLock::new();
    re(&R, r"zwischensumme|zw\.?-?\s?summe|subtotal|zwi-summe").is_match(l)
}

pub(crate) fn is_total(l: &str) -> bool {
    static R: OnceLock<Regex> = OnceLock::new();
    !is_subtotal(l)
        && re(
            &R,
            r"\bsumme\b|\bsumme\s|gesamt|zu zahlen|\btotal\b|endbetrag|zahlbetrag",
        )
        .is_match(l)
}

pub(crate) fn is_payment(l: &str) -> bool {
    static R: OnceLock<Regex> = OnceLock::new();
    re(
        &R,
        r"gegeben|\bbar\b|r[üu]ckgeld|zur[üu]ck|girocard|ec-?karte|kreditkarte|kartenzahlung|\bkarte\b|visa|mastercard|maestro|apple ?pay|google ?pay|paypal",
    )
    .is_match(l)
}

pub(crate) fn is_vat(l: &str) -> bool {
    static R: OnceLock<Regex> = OnceLock::new();
    re(&R, r"mwst|\bust\b|ust\.|steuer|netto|brutto").is_match(l)
}

pub(crate) fn classify(l: &str, cents: i64) -> ItemType {
    static STORNO: OnceLock<Regex> = OnceLock::new();
    static LEER: OnceLock<Regex> = OnceLock::new();
    static PFAND: OnceLock<Regex> = OnceLock::new();
    static RABATT: OnceLock<Regex> = OnceLock::new();
    static COUPON: OnceLock<Regex> = OnceLock::new();
    static FEE: OnceLock<Regex> = OnceLock::new();
    if re(&STORNO, r"storno").is_match(l) {
        ItemType::Storno
    } else if re(&LEER, r"leergut|pfandbon|pfandr[üu]ck").is_match(l) {
        ItemType::DepositReturn
    } else if re(&PFAND, r"pfand|einweg|mehrweg").is_match(l) {
        if cents < 0 {
            ItemType::DepositReturn
        } else {
            ItemType::Deposit
        }
    } else if re(&COUPON, r"coupon|gutschein").is_match(l) && cents < 0 {
        ItemType::Coupon
    } else if re(&RABATT, r"rabatt|preisvorteil|nachlass|aktion|ersparnis").is_match(l) || cents < 0
    {
        ItemType::Discount
    } else if re(&FEE, r"t[üu]te|tragetasche|geb[üu]hr|servicegeb").is_match(l) {
        ItemType::Fee
    } else {
        ItemType::Article
    }
}

pub(crate) struct Line {
    pub(crate) row: Row,
    pub(crate) norm: String,
    pub(crate) lower: String,
    pub(crate) amount: Option<text::TrailingAmount>,
}

impl Engine for BaselineAkt {
    fn id(&self) -> &'static str {
        "baseline-akt"
    }
    fn version(&self) -> &'static str {
        "0.1.0"
    }

    fn recognize(&self, ocr: &OcrDocument, ctx: &EngineContext) -> ReceiptResult {
        let started = std::time::Instant::now();
        let lines: Vec<Line> = rows_from_document(ocr)
            .into_iter()
            .map(|row| {
                let norm = text::normalize_numbers(&row.text());
                let mut amount = text::trailing_amount(&norm);
                // „2 x 1,29“ allein: der Betrag am Ende ist der Einzelpreis.
                if amount.is_some()
                    && text::quantity_detail(&norm).is_some()
                    && text::trailing_amount(&strip_detail(&norm)).is_none()
                {
                    amount = None;
                }
                Line {
                    lower: norm.to_lowercase(),
                    norm,
                    amount,
                    row,
                }
            })
            .collect();

        // Summe: erste Zeile mit Summenwort (keine Zwischensumme) und Betrag.
        let total_idx = lines
            .iter()
            .position(|l| l.amount.is_some() && is_total(&l.lower));
        let total_cents = total_idx.and_then(|i| lines[i].amount.as_ref().map(|a| a.cents));
        let first_amount = lines
            .iter()
            .position(|l| l.amount.is_some() || text::quantity_detail(&l.norm).is_some());
        let end = total_idx.unwrap_or_else(|| {
            lines
                .iter()
                .position(|l| l.amount.is_some() && is_payment(&l.lower))
                .unwrap_or(lines.len())
        });

        let mut items: Vec<Item> = vec![];
        let mut amount_ids: Vec<String> = vec![];
        // Mengenzeilen ohne Betrag, die noch einer Position zugeordnet werden.
        let mut pending_detail: Option<(usize, f64, i64, bool)> = None;
        if let Some(start) = first_amount {
            let mut i = start;
            while i < end {
                let l = &lines[i];
                let tax_row = l.norm.contains('%') && text::all_amounts(&l.norm).len() >= 2;
                let skip = is_subtotal(&l.lower)
                    || is_total(&l.lower)
                    || tax_row
                    || (is_vat(&l.lower) && l.amount.is_some());
                if skip {
                    i += 1;
                    continue;
                }
                match &l.amount {
                    None => {
                        if let Some((q, p, kg)) = text::quantity_detail(&l.norm) {
                            // Gehört zur Position darüber, wenn die Rechnung passt,
                            // sonst zur nächsten.
                            if let Some(last) = items.last_mut() {
                                if fits(q, p, last.amount_cents) && last.qty.is_none() {
                                    set_qty(last, q, p, kg);
                                    last.source_line_ids.extend(l.row.line_ids());
                                    i += 1;
                                    continue;
                                }
                            }
                            pending_detail = Some((i, q, p, kg));
                        }
                    }
                    Some(a) => {
                        let before = l.norm[..a.start].trim().to_string();
                        let detail = text::quantity_detail(&before);
                        let mut name = before.clone();
                        let mut ids = l.row.line_ids();
                        if let Some((q, p, _)) = detail {
                            if fits(q, p, a.cents) {
                                name = strip_detail(&before);
                            }
                        }
                        // Mengenzeile mit Betrag, Name steht in der Zeile darüber.
                        if (name.is_empty()
                            || (detail.is_some()
                                && name.chars().filter(|c| c.is_alphabetic()).count() < 2))
                            && i > 0
                            && lines[i - 1].amount.is_none()
                            && i > start.saturating_sub(1)
                        {
                            name = lines[i - 1].norm.trim().to_string();
                            let mut prev_ids = lines[i - 1].row.line_ids();
                            prev_ids.extend(ids);
                            ids = prev_ids;
                        }
                        let item_type = classify(&l.lower, a.cents);
                        let mut it = Item {
                            item_type,
                            name,
                            qty: None,
                            unit: None,
                            unit_price_cents: None,
                            amount_cents: a.cents,
                            tax_code: a.tax_code.clone(),
                            source_line_ids: ids,
                            confidence: None,
                        };
                        if let Some((q, p, kg)) = detail {
                            if fits(q, p, a.cents) {
                                set_qty(&mut it, q, p, kg);
                            }
                        }
                        if let Some((di, q, p, kg)) = pending_detail.take() {
                            if di + 1 == i && it.qty.is_none() && fits(q, p, a.cents) {
                                set_qty(&mut it, q, p, kg);
                                let mut ids = lines[di].row.line_ids();
                                ids.extend(it.source_line_ids);
                                it.source_line_ids = ids;
                            }
                        }
                        amount_ids
                            .push(l.row.parts.last().map(|p| p.id.clone()).unwrap_or_default());
                        items.push(it);
                    }
                }
                i += 1;
            }
        }

        // Kopf: Markt = erste Zeile mit Buchstaben, Datum und Uhrzeit = erster Treffer.
        let store_name = lines
            .iter()
            .take(5)
            .map(|l| l.row.text())
            .find(|t| t.chars().filter(|c| c.is_alphabetic()).count() >= 3);
        let mut date = None;
        let mut time = None;
        for l in &lines {
            if let Some(d) = text::find_date(&l.row.text()) {
                if ctx.today.as_deref().is_none_or(|t| d.as_str() <= t) {
                    date = Some(d);
                    time = text::find_time(&l.row.text());
                    break;
                }
            }
        }

        // Nach der Summe: MwSt-Tabelle, Zahlung, Artikelanzahl.
        let after = total_idx.map(|i| i + 1).unwrap_or(lines.len());
        let tax = parse_tax(&lines[after.min(lines.len())..]);
        let payment = parse_payment(&lines[after.min(lines.len())..], total_cents);
        let printed_item_count = lines.iter().find_map(|l| item_count(&l.lower));

        let checks = checks::run_all(&CheckInput {
            items: &items,
            total_cents,
            tax: &tax,
            payment: payment.as_ref(),
            amount_line_ids: &amount_ids,
            printed_item_count,
            date: date.as_deref(),
            today: ctx.today.as_deref(),
        });
        let status = if items.is_empty() && total_cents.is_none() {
            Status::Failed
        } else if checks::all_green(&checks) {
            Status::Ok
        } else {
            Status::NeedsReview
        };

        ReceiptResult {
            schema_version: RESULT_SCHEMA_VERSION,
            receipt_id: ocr.receipt_id.clone(),
            engine: self.id().into(),
            engine_version: self.version().into(),
            store: Store {
                name: store_name,
                chain: None,
            },
            date,
            time,
            currency: Some("EUR".into()),
            total_cents,
            tax,
            payment,
            items,
            checks,
            status,
            runtime_ms: Some(started.elapsed().as_secs_f64() * 1000.0),
            cost_micro_eur: Some(0),
            debug: Some(serde_json::json!({
                "rows": lines.iter().map(|l| l.norm.clone()).collect::<Vec<_>>(),
            })),
        }
    }
}

/// Menge × Preis ≈ Betrag (wie im Auto Tracker: kleine Rundungstoleranz).
pub(crate) fn fits(q: f64, p: i64, amount: i64) -> bool {
    ((q * p as f64).round() as i64 - amount.abs()).abs() <= checks::line_math_tolerance_cents(q)
}

pub(crate) fn set_qty(it: &mut Item, q: f64, p: i64, kg: bool) {
    it.qty = Some(q);
    it.unit_price_cents = Some(p);
    it.unit = Some(if kg { Unit::Kg } else { Unit::Stk });
}

pub(crate) fn strip_detail(s: &str) -> String {
    static R: OnceLock<Regex> = OnceLock::new();
    let r = re(
        &R,
        r"(?i)\d{1,4}(?:[.,]\d{1,3})?\s*(?:stk|st|kg)?\.?\s*[x×\*]\s*(?:EUR\s?|€\s?)?\d{1,5}[.,]\d{2,3}(?:\s?(?:EUR|€))?(?:\s?/\s?kg)?",
    );
    r.replace(s, "")
        .split_whitespace()
        .collect::<Vec<_>>()
        .join(" ")
}

pub(crate) fn item_count(l: &str) -> Option<u32> {
    static R: OnceLock<Regex> = OnceLock::new();
    let c = re(
        &R,
        r"(?:anzahl\s+artikel|artikelanzahl|anzahl\s+positionen|positionen)\s*:?\s*(\d{1,3})\b",
    )
    .captures(l)?;
    c[1].parse().ok()
}

pub(crate) fn parse_tax(lines: &[Line]) -> Vec<TaxLine> {
    static RATE: OnceLock<Regex> = OnceLock::new();
    static CODE: OnceLock<Regex> = OnceLock::new();
    static SATZ_LUECKE: OnceLock<Regex> = OnceLock::new();
    let rate_re = re(&RATE, r"(\d{1,2})(?:[.,](\d{1,2}))?\s?%");
    let code_re = re(&CODE, r"^\s*([A-D]|[1-3])\b");
    // „19, 0%“ (Leerzeichen nach dem Komma im Satz) → „19,0%“.
    let luecke = re(&SATZ_LUECKE, r"(\d{1,2})\s?[,.]\s(\d)\s?%");
    let positiv = |t: &str| -> Vec<i64> {
        text::all_amounts(t)
            .into_iter()
            .filter(|a| *a > 0)
            .collect()
    };
    let mut out = vec![];
    for (i, l) in lines.iter().enumerate() {
        let norm = luecke.replace_all(&l.norm, "$1,$2%").into_owned();
        let Some(m) = rate_re.captures(&norm) else {
            continue;
        };
        let whole = m.get(0).unwrap();
        let rest = format!("{} {}", &norm[..whole.start()], &norm[whole.end()..]);
        let int: i64 = m[1].parse().unwrap_or(0);
        let frac: i64 = m
            .get(2)
            .map(|f| {
                let s = format!("{:0<2}", f.as_str());
                s[..1].parse().unwrap_or(0)
            })
            .unwrap_or(0);
        let rate_permille = int * 10 + frac;
        let mut amounts = positiv(&rest);
        if amounts.len() < 2 {
            // Umgebrochene Zeile (K42: „B 7%“, die Werte in der nächsten
            // Zeile): nur übernehmen, wenn Netto + Steuer = Brutto und die
            // Steuer zum Satz passt.
            let naechste = lines
                .get(i + 1)
                .filter(|n| {
                    rate_re
                        .captures(&luecke.replace_all(&n.norm, "$1,$2%"))
                        .is_none()
                })
                .map(|n| positiv(&n.norm))
                .filter(|a| {
                    a.len() == 3 && {
                        let mut v = a.clone();
                        v.sort();
                        let (tax, net, gross) = (v[0], v[1], v[2]);
                        net + tax == gross
                            && ((net * rate_permille) as f64 / 1000.0 - tax as f64).abs() <= 1.0
                    }
                });
            match naechste {
                Some(a) => amounts = a,
                None => continue,
            }
        }
        let code = code_re
            .captures(&norm[..whole.start()])
            .map(|c| c[1].to_string());
        let gross = *amounts.iter().max().unwrap();
        let (net, tax) = if amounts.len() >= 3 {
            let mut rest: Vec<i64> = amounts.clone();
            rest.retain(|a| *a != gross);
            if rest.len() >= 2 && rest[0] + rest[1] == gross {
                (Some(rest[0].max(rest[1])), Some(rest[0].min(rest[1])))
            } else {
                (None, None)
            }
        } else {
            let small = *amounts.iter().min().unwrap();
            (Some(gross - small), Some(small))
        };
        out.push(TaxLine {
            code,
            rate_permille,
            net_cents: net,
            tax_cents: tax,
            gross_cents: gross,
        });
    }
    out
}

pub(crate) fn parse_payment(lines: &[Line], total: Option<i64>) -> Option<Payment> {
    static GIVEN: OnceLock<Regex> = OnceLock::new();
    static CHANGE: OnceLock<Regex> = OnceLock::new();
    static CARD: OnceLock<Regex> = OnceLock::new();
    static TIP: OnceLock<Regex> = OnceLock::new();
    let mut p = Payment::default();
    let mut karten: Vec<i64> = vec![];
    for l in lines {
        let Some(a) = &l.amount else { continue };
        if re(&TIP, r"trinkgeld|\btip\b|\btipp\b|bedienungsgeld").is_match(&l.lower) {
            p.tip_cents.get_or_insert(a.cents.abs());
        } else if re(&CHANGE, r"r[üu]ckgeld|zur[üu]ck").is_match(&l.lower) {
            p.change_cents.get_or_insert(a.cents.abs());
        } else if re(
            &CARD,
            r"girocard|ec-?karte|kreditkarte|kartenzahlung|\bkarte\b|visa|mastercard|maestro|apple ?pay|google ?pay|paypal",
        )
        .is_match(&l.lower)
        {
            karten.push(a.cents);
        } else if re(&GIVEN, r"gegeben|\bbar\b").is_match(&l.lower) {
            p.given_cents.get_or_insert(a.cents);
            p.method.get_or_insert("bar".into());
        }
    }
    // Kartenbetrag: der zur Summe (plus Trinkgeld) passt, sonst der erste
    // gelesene, damit eine Abweichung auffällt statt still zu verschwinden.
    let soll = total.map(|t| t + p.tip_cents.unwrap_or(0));
    if let Some(k) = karten.iter().find(|&&k| Some(k) == soll).or(karten.first()) {
        p.card_cents = Some(*k);
        p.method.get_or_insert("karte".into());
    }
    if p == Payment::default() {
        None
    } else {
        Some(p)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::ocr::*;

    /// Baut eine einfache OCR mit einer ML-Kit-Zeile je Bonzeile.
    fn doc(rows: &[&str]) -> OcrDocument {
        let lines = rows
            .iter()
            .enumerate()
            .map(|(i, t)| OcrLine {
                id: format!("L{i}"),
                text: t.to_string(),
                bbox: BBox::new(10.0, 10.0 + 30.0 * i as f64, 500.0, 30.0 + 30.0 * i as f64),
                corners: None,
                confidence: None,
                angle: None,
                words: vec![],
            })
            .collect();
        OcrDocument {
            schema_version: 1,
            receipt_id: "t".into(),
            source: OcrSource::default(),
            pages: vec![OcrPage {
                index: 0,
                width: 600,
                height: 2000,
                image: None,
                blocks: vec![OcrBlock {
                    id: "b".into(),
                    bbox: BBox::default(),
                    lines,
                }],
            }],
        }
    }

    #[test]
    fn einfacher_bon() {
        let d = doc(&[
            "FRISCHMARKT MUSTERSTADT",
            "Hauptstr. 1",
            "MILCH 3,5% 1,19 A",
            "MILCH 3,5% 1,19 A",
            "BROT 2 x 1,29 2,58 A",
            "Rabatt -0,50 A",
            "Pfand 0,25 A",
            "SUMME 4,71",
            "Gegeben BAR 10,00",
            "Rückgeld 5,29",
            "A 19,00% 3,96 0,75 4,71",
            "03.11.2026 14:12",
        ]);
        let r = BaselineAkt.recognize(
            &d,
            &EngineContext {
                today: Some("2026-12-10".into()),
                ..Default::default()
            },
        );
        assert_eq!(r.total_cents, Some(471));
        assert_eq!(r.items.len(), 5, "{:#?}", r.items);
        assert_eq!(r.items[0].source_line_ids, vec!["L2"]);
        assert_eq!(r.items[1].source_line_ids, vec!["L3"]);
        assert_eq!(r.items[2].qty, Some(2.0));
        assert_eq!(r.items[2].name, "BROT");
        assert_eq!(r.items[3].item_type, ItemType::Discount);
        assert_eq!(r.items[4].item_type, ItemType::Deposit);
        assert_eq!(r.date.as_deref(), Some("2026-11-03"));
        assert_eq!(r.time.as_deref(), Some("14:12"));
        assert_eq!(r.tax.len(), 1);
        assert_eq!(r.tax[0].rate_permille, 190);
        assert_eq!(r.tax[0].net_cents, Some(396));
        assert_eq!(r.status, Status::Ok, "{:#?}", r.checks);
    }

    #[test]
    fn mengenzeile_darueber_und_darunter() {
        let d = doc(&[
            "LADEN",
            "2 x 1,29",
            "BROT 2,58",
            "BANANEN 1,36",
            "0,456 kg x 2,99 EUR/kg",
            "SUMME 3,94",
        ]);
        let r = BaselineAkt.recognize(&d, &EngineContext::default());
        assert_eq!(r.items.len(), 2, "{:#?}", r.items);
        assert_eq!(r.items[0].qty, Some(2.0));
        assert_eq!(r.items[0].source_line_ids, vec!["L1", "L2"]);
        assert_eq!(r.items[1].qty, Some(0.456));
        assert_eq!(r.items[1].unit, Some(Unit::Kg));
    }
}
