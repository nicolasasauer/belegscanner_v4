//! Positions-Pipeline aus Konzept 3 (Engine `pipeline`).
//!
//! Stufen, jede mit nachvollziehbaren Zwischendaten (in `debug` des
//! Ergebnisses, in der App als `lines_json` gespeichert):
//!
//! 1. **Zeilen** ([`zeilen`]): Grundlinie mit Schräglage, Überlappung
//!    mehrseitiger Bons (3.1, 3.3)
//! 2. **Betragsspalte** (3.4): Häufung der rechten Kanten von Beträgen. Nur
//!    ein Betrag in der Spalte ist ein Positionsbetrag.
//! 3. **Zonen** (3.5): Kopf bis vor die erste Position, Positionszone bis zur
//!    letzten Summenzeile vor der Zahlung, danach Zahlung, MwSt, Fuß. Alles
//!    außerhalb der Positionszone ist nie eine Position.
//! 4. **Zeilentyp** (3.6) je Zeile mit Begründung
//! 5. **Positionen** (3.7): Mengen- und Gewichtszeilen ergänzen die
//!    Nachbarposition, deren Rechnung aufgeht; Identität = Quellzeilen
//! 6. **Prüfungen** (3.8) mit eindeutiger Ziffernreparatur und Konfidenz je
//!    Position
//!
//! Gegenüber `baseline-akt` (Grundmessung) kommen Schräglage, Überlappung,
//! Spalte, Zonen und Zeilentyp dazu; Schlüsselwörter sind nur noch Hinweise
//! für Grenzen und Typ.

pub mod zeilen;

use serde::Serialize;

use crate::checks::{self, CheckInput, CheckResult};
use crate::engine::{Engine, EngineContext};
use crate::engines::baseline_akt::{
    classify, fits, is_payment, is_subtotal, is_total, is_vat, item_count, parse_payment,
    parse_tax, set_qty, strip_detail, Line,
};
use crate::ocr::OcrDocument;
use crate::receipt::{
    Confidence, Item, ItemType, ReceiptResult, Status, Store, RESULT_SCHEMA_VERSION,
};
use crate::rows::{Row, RowPart};
use crate::text;
use zeilen::Zeile;

pub struct Pipeline;

/// Zone einer Zeile (3.5).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize)]
#[serde(rename_all = "snake_case")]
pub enum Zone {
    Kopf,
    Positionen,
    Summe,
    Nachher,
}

/// Zeilentyp (3.6).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize)]
#[serde(rename_all = "SCREAMING_SNAKE_CASE")]
pub enum Typ {
    Kopf,
    Artikel,
    Rabatt,
    Pfand,
    Storno,
    Gebuehr,
    MengeDetail,
    GewichtDetail,
    NameFortsetzung,
    Zwischensumme,
    Summe,
    Zahlung,
    Mwst,
    Fuss,
    Rauschen,
}

/// Diagnose je Bonzeile (wird als `debug.zeilen` ausgegeben).
#[derive(Debug, Clone, Serialize)]
pub struct ZeilenInfo {
    pub page: u32,
    pub line_ids: Vec<String>,
    pub text: String,
    pub zone: Zone,
    pub typ: Typ,
    /// Betrag am Zeilenende in Cent.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub betrag: Option<i64>,
    /// Betrag steht in der Betragsspalte.
    pub in_spalte: bool,
    /// Kurze Begründung des Typs.
    pub grund: String,
}

struct Z {
    zeile: Zeile,
    norm: String,
    lower: String,
    betrag: Option<text::TrailingAmount>,
    /// Rechte Kante des Teils mit dem Betrag.
    rechts: Option<f64>,
    detail: Option<(f64, i64, bool)>,
}

impl Z {
    fn neu(zeile: Zeile) -> Self {
        let norm = zeile.text();
        let mut betrag = text::trailing_amount(&norm);
        let detail = text::quantity_detail(&norm);
        // „2 x 1,29“ allein: der Betrag am Ende ist der Einzelpreis.
        if betrag.is_some()
            && detail.is_some()
            && text::trailing_amount(&strip_detail(&norm)).is_none()
        {
            betrag = None;
        }
        let rechts = betrag
            .as_ref()
            .and_then(|_| zeile.letzter_teil().map(|t| t.bbox.right));
        Z {
            lower: norm.to_lowercase(),
            norm,
            betrag,
            rechts,
            detail,
            zeile,
        }
    }
    fn als_line(&self) -> Line {
        Line {
            row: Row {
                page: self.zeile.page,
                parts: self
                    .zeile
                    .teile
                    .iter()
                    .map(|t| RowPart {
                        id: t.id.clone(),
                        text: t.text.clone(),
                        bbox: t.bbox,
                    })
                    .collect(),
            },
            norm: self.norm.clone(),
            lower: self.lower.clone(),
            amount: self.betrag.clone(),
        }
    }
    fn ist_trenner(&self) -> bool {
        let t = self.norm.trim();
        t.len() >= 5 && t.chars().all(|c| matches!(c, '-' | '=' | '_' | '*' | ' '))
    }
}

/// Betragsspalte je Seite: die rechte Kante, an der die meisten Beträge
/// enden. Toleranz: 4 % der Seitenbreite.
fn betragsspalte(zs: &[Z], ocr: &OcrDocument) -> Vec<(u32, f64, f64)> {
    let mut out = vec![];
    for p in &ocr.pages {
        let tol = 0.04 * p.width.max(1) as f64;
        let kanten: Vec<f64> = zs
            .iter()
            .filter(|z| z.zeile.page == p.index)
            .filter_map(|z| z.rechts)
            .collect();
        let beste = kanten
            .iter()
            .map(|&k| {
                let n = kanten.iter().filter(|&&o| (o - k).abs() <= tol).count();
                (n, k)
            })
            .max_by(|a, b| a.0.cmp(&b.0).then(b.1.total_cmp(&a.1)));
        if let Some((_, k)) = beste {
            // Mittel der Kanten im Bereich, damit ein Ausreißer nicht zählt.
            let im: Vec<f64> = kanten
                .iter()
                .copied()
                .filter(|o| (o - k).abs() <= tol)
                .collect();
            let mitte = im.iter().sum::<f64>() / im.len() as f64;
            out.push((p.index, mitte, tol));
        }
    }
    out
}

impl Engine for Pipeline {
    fn id(&self) -> &'static str {
        "pipeline"
    }
    fn version(&self) -> &'static str {
        "0.1.0"
    }

    fn recognize(&self, ocr: &OcrDocument, ctx: &EngineContext) -> ReceiptResult {
        let started = std::time::Instant::now();
        let gebildet = zeilen::bilden(ocr);
        let zs: Vec<Z> = gebildet
            .zeilen
            .into_iter()
            .map(Z::neu)
            .filter(|z| !z.norm.trim().is_empty())
            .collect();

        // --- Betragsspalte
        let spalten = betragsspalte(&zs, ocr);
        let in_spalte = |z: &Z| -> bool {
            match (z.rechts, spalten.iter().find(|s| s.0 == z.zeile.page)) {
                (Some(r), Some(&(_, x, tol))) => (r - x).abs() <= tol,
                _ => false,
            }
        };

        // --- Zonen
        let sonder = |z: &Z| {
            is_total(&z.lower) || is_subtotal(&z.lower) || is_payment(&z.lower) || is_vat(&z.lower)
        };
        let erste_pos = zs.iter().position(|z| {
            z.betrag.is_some() && in_spalte(z) && !sonder(z) && text::find_date(&z.norm).is_none()
        });
        // Mengenzeilen direkt davor (Stil „2 x 1,29“ über dem Artikel) gehören dazu.
        let start = erste_pos.map(|i| {
            let mut s = i;
            while s > 0 && zs[s - 1].detail.is_some() && zs[s - 1].betrag.is_none() {
                s -= 1;
            }
            s
        });
        let zahlung = start.and_then(|s| {
            zs.iter()
                .enumerate()
                .skip(s)
                .find(|(_, z)| z.betrag.is_some() && is_payment(&z.lower) && !is_total(&z.lower))
                .map(|(i, _)| i)
        });
        // Letzte Summenzeile vor der Zahlung (Zwischensummen sind Marker).
        let grenze = zahlung.unwrap_or(zs.len());
        let summe_idx = start.and_then(|s| {
            (s..grenze)
                .rev()
                .find(|&i| zs[i].betrag.is_some() && is_total(&zs[i].lower))
                .or_else(|| {
                    (s..zs.len()).find(|&i| zs[i].betrag.is_some() && is_total(&zs[i].lower))
                })
        });
        let ende = summe_idx.or(zahlung).unwrap_or_else(|| {
            start
                .and_then(|s| (s..zs.len()).find(|&i| is_vat(&zs[i].lower)))
                .unwrap_or(zs.len())
        });
        let total_cents = summe_idx.and_then(|i| zs[i].betrag.as_ref().map(|a| a.cents));

        let mut info: Vec<ZeilenInfo> = zs
            .iter()
            .enumerate()
            .map(|(i, z)| {
                let zone = match start {
                    Some(s) if i < s => Zone::Kopf,
                    None => Zone::Kopf,
                    _ if i < ende => Zone::Positionen,
                    _ if Some(i) == summe_idx => Zone::Summe,
                    _ => Zone::Nachher,
                };
                let typ = match zone {
                    Zone::Kopf => Typ::Kopf,
                    Zone::Summe => Typ::Summe,
                    Zone::Nachher if z.betrag.is_some() && is_payment(&z.lower) => Typ::Zahlung,
                    Zone::Nachher if is_vat(&z.lower) || z.norm.contains('%') => Typ::Mwst,
                    Zone::Nachher => Typ::Fuss,
                    Zone::Positionen => Typ::Rauschen,
                };
                ZeilenInfo {
                    page: z.zeile.page,
                    line_ids: z.zeile.line_ids(),
                    text: z.norm.clone(),
                    zone,
                    typ,
                    betrag: z.betrag.as_ref().map(|a| a.cents),
                    in_spalte: in_spalte(z),
                    grund: String::new(),
                }
            })
            .collect();

        // --- Zeilentyp und Positionen in der Positionszone
        let mut items: Vec<Item> = vec![];
        // Zeile der Position, je Position.
        let mut item_zeile: Vec<usize> = vec![];
        let mut amount_ids: Vec<String> = vec![];
        let von = start.unwrap_or(zs.len());
        for i in von..ende.min(zs.len()) {
            let z = &zs[i];
            let (typ, grund) = if z.ist_trenner() {
                (Typ::Rauschen, "Trennlinie".to_string())
            } else if is_subtotal(&z.lower) {
                (
                    Typ::Zwischensumme,
                    "Zwischensumme ist Marker, keine Position".to_string(),
                )
            } else if let Some(muster) = ctx.vorlage.as_ref().and_then(|v| {
                let n = text::normalize_name(
                    z.betrag
                        .as_ref()
                        .map_or(z.norm.as_str(), |a| &z.norm[..a.start]),
                );
                v.kein_artikel.iter().find(|m| **m == n)
            }) {
                (
                    Typ::Rauschen,
                    format!("Vorlage: „{muster}“ ist kein Artikel"),
                )
            } else if let Some(a) = z.betrag.as_ref().filter(|_| !is_total(&z.lower)) {
                let spalte = in_spalte(z);
                let vor = z.norm[..a.start].trim().to_string();
                let inline = text::quantity_detail(&vor).filter(|&(q, p, _)| fits(q, p, a.cents));
                let name = if inline.is_some() {
                    strip_detail(&vor)
                } else {
                    vor
                };
                let item_type = classify(&z.lower, a.cents);
                let mut it = Item {
                    item_type,
                    name,
                    qty: None,
                    unit: None,
                    unit_price_cents: None,
                    amount_cents: a.cents,
                    tax_code: a.tax_code.clone(),
                    source_line_ids: z.zeile.line_ids(),
                    confidence: if spalte {
                        None
                    } else {
                        Some(Confidence::Pruefen)
                    },
                };
                if let Some((q, p, kg)) = inline {
                    set_qty(&mut it, q, p, kg);
                }
                if let Some(t) = z.zeile.letzter_teil() {
                    amount_ids.push(t.id.clone());
                }
                items.push(it);
                item_zeile.push(i);
                let typ = match item_type {
                    ItemType::Discount | ItemType::Coupon => Typ::Rabatt,
                    ItemType::Deposit | ItemType::DepositReturn => Typ::Pfand,
                    ItemType::Storno => Typ::Storno,
                    ItemType::Fee => Typ::Gebuehr,
                    ItemType::Article => Typ::Artikel,
                };
                let grund = if spalte {
                    "Betrag in der Betragsspalte".to_string()
                } else {
                    "Betrag außerhalb der Spalte".to_string()
                };
                (typ, grund)
            } else if let Some((_, _, kg)) = z.detail {
                if kg {
                    (Typ::GewichtDetail, "Gewicht × Preis je kg".to_string())
                } else {
                    (Typ::MengeDetail, "Menge × Einzelpreis".to_string())
                }
            } else {
                (Typ::Rauschen, "Text ohne Betrag".to_string())
            };
            info[i].typ = typ;
            info[i].grund = grund;
        }

        // Mengen- und Gewichtszeilen der Nachbarposition zuordnen, deren
        // Rechnung aufgeht. Bei zwei passenden Nachbarn entscheidet die
        // Richtung, die auf diesem Bon sonst eindeutig ist.
        let details: Vec<usize> = (von..ende.min(zs.len()))
            .filter(|&i| matches!(info[i].typ, Typ::MengeDetail | Typ::GewichtDetail))
            .collect();
        let nachbar = |i: usize, oben: bool| -> Option<usize> {
            let zi = if oben { i.checked_sub(1)? } else { i + 1 };
            item_zeile.iter().position(|&z| z == zi)
        };
        let passt = |i: usize, k: Option<usize>, items: &[Item]| -> Option<usize> {
            let k = k?;
            let (q, p, _) = zs[i].detail?;
            (items[k].qty.is_none() && fits(q, p, items[k].amount_cents)).then_some(k)
        };
        // Ausgangswert aus der Vorlage (Mengenzeile über oder unter dem Artikel).
        let mut oben_stimmen = ctx.vorlage.as_ref().map_or(0, |v| v.menge_oben.signum());
        for &i in &details {
            match (
                passt(i, nachbar(i, true), &items),
                passt(i, nachbar(i, false), &items),
            ) {
                (Some(_), None) => oben_stimmen += 1,
                (None, Some(_)) => oben_stimmen -= 1,
                _ => {}
            }
        }
        let mut reparaturen: Vec<serde_json::Value> = vec![];
        for &i in &details {
            let o = passt(i, nachbar(i, true), &items);
            let u = passt(i, nachbar(i, false), &items);
            let ziel = match (o, u) {
                (Some(a), Some(b)) => Some(if oben_stimmen >= 0 { a } else { b }),
                (a, b) => a.or(b),
            };
            let (mut q, mut p, kg) = zs[i].detail.unwrap();
            let k = match ziel {
                Some(k) => {
                    // Passt nur mit Rundungstoleranz: gibt es genau eine
                    // Ziffernverwechslung, mit der die Rechnung exakt aufgeht?
                    if genau(q, p) != items[k].amount_cents.abs() {
                        if let Some((q2, p2)) = detail_reparatur(&zs[i].norm, items[k].amount_cents)
                        {
                            reparaturen.push(serde_json::json!({"zeile": info[i].text, "menge": q2, "einzelpreis": p2}));
                            (q, p) = (q2, p2);
                            items[k].confidence = Some(Confidence::Pruefen);
                        }
                    }
                    k
                }
                None => {
                    // Rechnung geht nicht auf: eindeutige Ziffernverwechslung in
                    // der Mengenzeile oder im Betrag der Nachbarposition?
                    let kandidaten: Vec<usize> =
                        [nachbar(i, oben_stimmen >= 0), nachbar(i, oben_stimmen < 0)]
                            .into_iter()
                            .flatten()
                            .filter(|&k| items[k].qty.is_none())
                            .collect();
                    let mut gefunden = None;
                    for k in kandidaten {
                        if let Some((q2, p2)) = detail_reparatur(&zs[i].norm, items[k].amount_cents)
                        {
                            reparaturen.push(serde_json::json!({"zeile": info[i].text, "menge": q2, "einzelpreis": p2}));
                            (q, p) = (q2, p2);
                            gefunden = Some(k);
                            break;
                        }
                        let soll = genau(q, p);
                        let neg = items[k].amount_cents < 0;
                        if ziffern_varianten(&items[k].amount_cents.abs().to_string())
                            .iter()
                            .filter_map(|v| v.parse::<i64>().ok())
                            .filter(|&v| v == soll)
                            .count()
                            == 1
                        {
                            reparaturen.push(serde_json::json!({"position": k, "alt": items[k].amount_cents, "neu": if neg { -soll } else { soll }}));
                            items[k].amount_cents = if neg { -soll } else { soll };
                            gefunden = Some(k);
                            break;
                        }
                    }
                    match gefunden {
                        Some(k) => {
                            items[k].confidence = Some(Confidence::Pruefen);
                            k
                        }
                        None => {
                            info[i]
                                .grund
                                .push_str("; keine Position, deren Rechnung aufgeht");
                            continue;
                        }
                    }
                }
            };
            set_qty(&mut items[k], q, p, kg);
            let ids = zs[i].zeile.line_ids();
            if item_zeile[k] > i {
                let mut neu = ids;
                neu.append(&mut items[k].source_line_ids);
                items[k].source_line_ids = neu;
            } else {
                items[k].source_line_ids.extend(ids);
            }
            info[i].grund.push_str(&format!("; ergänzt Position {k}"));
        }

        // Name fehlt (nur Betrag in der Zeile): Text der Zeile darüber, wenn
        // sie keinen Betrag hat.
        for (k, &zi) in item_zeile.iter().enumerate() {
            if items[k].name.chars().filter(|c| c.is_alphabetic()).count() >= 2 || zi == 0 {
                continue;
            }
            if info[zi - 1].typ == Typ::Rauschen && zi > von && !zs[zi - 1].ist_trenner() {
                items[k].name = zs[zi - 1].norm.trim().to_string();
                let mut ids = zs[zi - 1].zeile.line_ids();
                ids.append(&mut items[k].source_line_ids);
                items[k].source_line_ids = ids;
                info[zi - 1].typ = Typ::NameFortsetzung;
                info[zi - 1].grund = format!("Name von Position {k}");
            }
        }

        // --- Kopf
        let kopf_ende = start.unwrap_or(zs.len());
        let store_name = zs[..kopf_ende.min(zs.len())]
            .iter()
            .take(5)
            .map(|z| z.zeile.text())
            .find(|t| t.chars().filter(|c| c.is_alphabetic()).count() >= 3);
        let mut date = None;
        let mut time = None;
        for z in &zs {
            if let Some(d) = text::find_date(&z.norm) {
                if ctx.today.as_deref().is_none_or(|t| d.as_str() <= t) {
                    date = Some(d);
                    time = text::find_time(&z.norm);
                    break;
                }
            }
        }

        // --- Nach der Summe: MwSt-Tabelle, Zahlung, Artikelanzahl
        let nach: Vec<Line> = zs[(ende + 1).min(zs.len())..]
            .iter()
            .map(Z::als_line)
            .collect();
        let tax = parse_tax(&nach);
        let payment = parse_payment(&nach, total_cents);
        let printed_item_count = zs.iter().find_map(|z| item_count(&z.lower));

        // --- Prüfungen, eindeutige Ziffernreparatur, Konfidenz
        let pruefe = |items: &[Item]| {
            checks::run_all(&CheckInput {
                items,
                total_cents,
                tax: &tax,
                payment: payment.as_ref(),
                amount_line_ids: &amount_ids,
                printed_item_count,
                date: date.as_deref(),
                today: ctx.today.as_deref(),
            })
        };
        let mut checks = pruefe(&items);
        let mut reparatur = None;
        if let Some(total) = total_cents {
            if gescheitert(&checks, "sum") {
                if let Some((k, neu)) = checks::unique_digit_repair(&items, total) {
                    let mut versuch = items.clone();
                    versuch[k].amount_cents = neu;
                    let neu_checks = pruefe(&versuch);
                    // Nur übernehmen, wenn keine andere Prüfung dadurch scheitert
                    // und eine zweite Rechnung (MwSt oder Zahlung) sie bestätigt.
                    let bestaetigt = neu_checks.iter().any(|c| {
                        c.passed() && (c.name.starts_with("tax_per_rate") || c.name == "payment")
                    });
                    if bestaetigt && !neu_checks.iter().any(|c| c.failed()) {
                        reparatur = Some((k, items[k].amount_cents, neu));
                        items = versuch;
                        items[k].confidence = Some(Confidence::Pruefen);
                        checks = neu_checks;
                    }
                }
            }
        }
        konfidenz(&mut items, &checks);
        ocr_konfidenz(&mut items, ocr);

        let status = if items.is_empty() && total_cents.is_none() {
            Status::Failed
        } else if checks::all_green(&checks)
            && !items
                .iter()
                .any(|i| i.confidence == Some(Confidence::Unsicher))
        {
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
                "zeilen": info,
                "spalten": spalten.iter().map(|(p, x, tol)| serde_json::json!({"page": p, "x": x, "toleranz": tol})).collect::<Vec<_>>(),
                "ueberlappung": gebildet.ueberlappung,
                "reparatur": reparatur.map(|(k, alt, neu)| serde_json::json!({"position": k, "alt": alt, "neu": neu})),
                "zeilen_reparaturen": reparaturen,
            })),
        }
    }
}

/// Menge × Einzelpreis, kaufmännisch auf Cent gerundet.
fn genau(q: f64, p: i64) -> i64 {
    (q * p as f64).round() as i64
}

/// Alle Varianten von `s`, in denen genau eine Ziffer nach den typischen
/// OCR-Verwechslungen ([`checks::DIGIT_CONFUSIONS`]) getauscht ist.
fn ziffern_varianten(s: &str) -> Vec<String> {
    let zeichen: Vec<char> = s.chars().collect();
    let mut out = vec![];
    for (i, c) in zeichen.iter().enumerate() {
        for &(a, b) in checks::DIGIT_CONFUSIONS {
            let neu = if *c == a {
                b
            } else if *c == b {
                a
            } else {
                continue;
            };
            let mut v = zeichen.clone();
            v[i] = neu;
            out.push(v.into_iter().collect());
        }
    }
    out
}

/// Genau eine Ziffernverwechslung in der Mengenzeile, mit der Menge ×
/// Einzelpreis exakt den Betrag ergibt. Sonst `None` (nie raten).
fn detail_reparatur(zeile: &str, betrag: i64) -> Option<(f64, i64)> {
    let mut treffer: Vec<(f64, i64)> = ziffern_varianten(zeile)
        .iter()
        .filter_map(|v| text::quantity_detail(v))
        .filter(|&(q, p, _)| genau(q, p) == betrag.abs())
        .map(|(q, p, _)| (q, p))
        .collect();
    treffer.sort_by(|a, b| a.0.total_cmp(&b.0).then(a.1.cmp(&b.1)));
    treffer.dedup();
    (treffer.len() == 1).then(|| treffer[0])
}

/// Unter dieser OCR-Konfidenz eines Namensworts ist die Position unsicher.
pub const OCR_UNSICHER: f64 = 0.75;
/// Unter dieser OCR-Konfidenz eines Namensworts ist die Position zu prüfen.
pub const OCR_PRUEFEN: f64 = 0.85;

/// Kleinste OCR-Konfidenz der Namenswörter einer Position. Zahlen zählen
/// nicht: Die sichern Zeilenrechnung, Summe und MwSt ab.
fn namens_konfidenz(it: &Item, ocr: &OcrDocument) -> Option<f64> {
    let ist_name = |w: &str| {
        let l = w.to_lowercase();
        w.chars().filter(|c| c.is_alphabetic()).count() >= 2
            && !matches!(l.as_str(), "kg" | "stk" | "st" | "eur" | "eur/kg" | "x")
    };
    let mut min: Option<f64> = None;
    for id in &it.source_line_ids {
        let Some((_, line)) = ocr.line(id) else {
            continue;
        };
        let werte: Vec<f64> = if line.words.is_empty() {
            line.confidence
                .filter(|_| ist_name(&line.text))
                .into_iter()
                .collect()
        } else {
            line.words
                .iter()
                .filter(|w| ist_name(&w.text))
                .filter_map(|w| w.confidence)
                .collect()
        };
        for v in werte {
            min = Some(min.map_or(v, |m: f64| m.min(v)));
        }
    }
    min
}

/// Senkt die Konfidenz je Position nach der OCR-Konfidenz des Namens.
fn ocr_konfidenz(items: &mut [Item], ocr: &OcrDocument) {
    for it in items.iter_mut() {
        let Some(k) = namens_konfidenz(it, ocr) else {
            continue;
        };
        let stufe = if k < OCR_UNSICHER {
            Confidence::Unsicher
        } else if k < OCR_PRUEFEN {
            Confidence::Pruefen
        } else {
            continue;
        };
        if it.confidence.is_none_or(|c| c < stufe) {
            it.confidence = Some(stufe);
        }
    }
}

fn gescheitert(checks: &[CheckResult], name: &str) -> bool {
    checks.iter().any(|c| c.name == name && c.failed())
}

/// Konfidenz je Position (3.8): betroffen von einer gescheiterten Prüfung →
/// unsicher; sonst bleibt eine schon gesetzte Stufe, alles andere ist sicher.
fn konfidenz(items: &mut [Item], checks: &[CheckResult]) {
    for c in checks.iter().filter(|c| c.failed()) {
        for &k in &c.items {
            if let Some(it) = items.get_mut(k) {
                it.confidence = Some(Confidence::Unsicher);
            }
        }
    }
    let summe_falsch = gescheitert(checks, "sum");
    for it in items.iter_mut() {
        if it.confidence.is_none() {
            it.confidence = Some(if summe_falsch {
                Confidence::Pruefen
            } else {
                Confidence::Sicher
            });
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::engine::engine_by_id;

    fn fall(name: &str) -> OcrDocument {
        let p = format!(
            "{}/../../testbons/kuenstlich/{name}/ocr.json",
            env!("CARGO_MANIFEST_DIR")
        );
        serde_json::from_str(&std::fs::read_to_string(p).unwrap()).unwrap()
    }

    #[test]
    fn registriert() {
        assert!(engine_by_id("pipeline").is_some());
    }

    #[test]
    fn foto_mit_schraeglage_zwei_gleiche_milch() {
        let r = Pipeline.recognize(&fall("K001-foto"), &EngineContext::default());
        let milch: Vec<&Item> = r
            .items
            .iter()
            .filter(|i| i.name.starts_with("MILCH"))
            .collect();
        assert_eq!(
            milch.len(),
            2,
            "zwei gleiche Zeilen ergeben zwei Positionen"
        );
        assert_ne!(milch[0].source_line_ids, milch[1].source_line_ids);
        assert_eq!(r.total_cents, Some(995));
        assert_eq!(r.items.iter().map(|i| i.amount_cents).sum::<i64>(), 995);
        let broetchen = r.items.iter().find(|i| i.name == "BROETCHEN").unwrap();
        assert_eq!(broetchen.qty, Some(6.0));
        assert_eq!(broetchen.unit_price_cents, Some(35));
        // „APFFLSAFT“ ist ein OCR-Lesefehler (Wortkonfidenz niedrig): die
        // Position ist unsicher, der Bon braucht einen Blick, auch wenn alle
        // Rechnungen aufgehen.
        let saft = r.items.iter().find(|i| i.name.starts_with("APFF")).unwrap();
        assert_eq!(saft.confidence, Some(Confidence::Unsicher));
        assert_eq!(r.status, Status::NeedsReview);
        assert!(checks::all_green(&r.checks));
        let richtig = r.items.iter().find(|i| i.name == "BUTTER").unwrap();
        assert_eq!(richtig.confidence, Some(Confidence::Sicher));
    }

    /// Kleiner Bon aus Zeilen (links Text, rechts Betrag), flach.
    fn bon(zeilen: &[(&str, &str)]) -> OcrDocument {
        use crate::ocr::*;
        let mut lines = vec![];
        for (i, (l, r)) in zeilen.iter().enumerate() {
            let y = 20.0 + 30.0 * i as f64;
            if !l.is_empty() {
                lines.push(OcrLine {
                    id: format!("L{i}"),
                    text: l.to_string(),
                    bbox: BBox::new(20.0, y, 20.0 + 12.0 * l.len() as f64, y + 20.0),
                    corners: None,
                    confidence: None,
                    angle: Some(0.0),
                    words: vec![],
                });
            }
            if !r.is_empty() {
                lines.push(OcrLine {
                    id: format!("R{i}"),
                    text: r.to_string(),
                    bbox: BBox::new(580.0 - 12.0 * r.len() as f64, y, 580.0, y + 20.0),
                    corners: None,
                    confidence: None,
                    angle: Some(0.0),
                    words: vec![],
                });
            }
        }
        OcrDocument {
            schema_version: 1,
            receipt_id: "t".into(),
            source: OcrSource::default(),
            pages: vec![OcrPage {
                index: 0,
                width: 600,
                height: 1000,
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
    fn zonen_betraege_ausserhalb_sind_keine_positionen() {
        let d = bon(&[
            ("MARKT", ""),
            ("Bon 1,23", ""),
            ("BROT", "2,49 A"),
            ("MILCH", "1,19 B"),
            ("SUMME", "3,68"),
            ("Gegeben BAR", "5,00"),
            ("Rückgeld", "1,32"),
            ("Betrag EUR", "3,68"),
        ]);
        let r = Pipeline.recognize(&d, &EngineContext::default());
        let namen: Vec<&str> = r.items.iter().map(|i| i.name.as_str()).collect();
        assert_eq!(namen, vec!["BROT", "MILCH"]);
        assert_eq!(r.total_cents, Some(368));
        assert_eq!(r.status, Status::Ok);
    }

    #[test]
    fn mengenzeile_oben_oder_unten_nach_rechnung() {
        let d = bon(&[
            ("MARKT", ""),
            ("2 x 1,19", ""),
            ("MILCH", "2,38 B"),
            ("BROT", "2,49 A"),
            ("  3 Stk x 0,35", ""),
            ("SUMME", "5,92"),
        ]);
        let r = Pipeline.recognize(&d, &EngineContext::default());
        assert_eq!(r.items.len(), 2);
        assert_eq!(r.items[0].qty, Some(2.0));
        assert_eq!(r.items[0].source_line_ids, vec!["L1", "L2", "R2"]);
        // 3 × 0,35 = 1,05 passt zu keiner Position: wird nicht zugeordnet.
        assert_eq!(r.items[1].qty, None);
        assert!(r
            .debug
            .unwrap()
            .to_string()
            .contains("keine Position, deren Rechnung aufgeht"));
    }

    #[test]
    fn ziffernreparatur_nur_wenn_eindeutig() {
        // 1,617 × 1,99 = 3,22 ≠ 3,62; mit 8 statt 6: 1,817 × 1,99 = 3,62.
        assert_eq!(
            detail_reparatur("1,617 kg x 1,99 EUR/kg", 362),
            Some((1.817, 199))
        );
        // Gegenprobe: keine Variante passt.
        assert_eq!(detail_reparatur("1,617 kg x 1,99 EUR/kg", 500), None);
        // Gegenprobe: mehrdeutig (zwei Varianten ergeben 0,00 · …) wird nicht geraten.
        assert_eq!(detail_reparatur("2 x 0,00", 0), None);
        assert_eq!(ziffern_varianten("18"), vec!["78", "16", "13", "10"]);
    }

    #[test]
    fn betrag_im_namen_ist_kein_preis() {
        // „1,5L“ steht im Namen, nicht in der Betragsspalte.
        let d = bon(&[("MARKT", ""), ("COLA 1,5L", "1,29 A"), ("SUMME", "1,29")]);
        let r = Pipeline.recognize(&d, &EngineContext::default());
        assert_eq!(r.items.len(), 1);
        assert_eq!(r.items[0].name, "COLA 1,5L");
        assert_eq!(r.items[0].amount_cents, 129);
    }

    #[test]
    fn kopf_und_zahlung_sind_nie_positionen() {
        let r = Pipeline.recognize(&fall("K001-foto"), &EngineContext::default());
        for it in &r.items {
            let n = it.name.to_lowercase();
            assert!(
                !n.contains("summe") && !n.contains("gegeben") && !n.contains("mwst"),
                "{n}"
            );
        }
    }
}
