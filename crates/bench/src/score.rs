//! Kennzahlen aus Konzept 6: Bewertung je Fall und zusammengefasst.

use std::collections::BTreeMap;

use serde::{Deserialize, Serialize};

use receipt_core::ocr::OcrDocument;
use receipt_core::receipt::{Item, ReceiptResult, Status, TaxLine, Truth, TruthItem, Zone};
use receipt_core::text::{name_similarity, normalize_name};

use crate::matching::max_weight_matching;

/// Mindestähnlichkeit der Namen für ein Paar (Konzept 6).
pub const NAME_THRESHOLD: f64 = 0.8;
/// Toleranz für Mengen (kg mit drei Nachkommastellen).
const QTY_EPS: f64 = 0.0005;

/// Ein Paar Soll ↔ Ist.
#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
pub struct Pair {
    pub truth: usize,
    pub result: usize,
    pub name_similarity: f64,
    /// Menge stimmt (oder ist im Soll nicht angegeben).
    pub qty_ok: bool,
    /// Bildstelle stimmt; `None`, wenn Soll oder Ist keine Stelle haben.
    pub source_ok: Option<bool>,
}

/// Bewertung eines Falls.
#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
pub struct CaseScore {
    pub id: String,
    pub group: String,
    pub holdout: bool,
    pub tags: Vec<String>,
    /// Kein Ergebnis der Engine vorhanden (zählt als leer und falsch).
    pub missing_result: bool,
    pub status: Option<Status>,
    pub truth_items: usize,
    pub result_items: usize,
    pub pairs: Vec<Pair>,
    pub unmatched_truth: Vec<usize>,
    pub unmatched_result: Vec<usize>,
    /// Paare, wenn nur der Betrag zählt (Diagnose: Namen- vs. Betragsfehler).
    pub matched_amount_only: usize,
    /// Gruppen gleicher Soll-Positionen (n ≥ 2).
    pub duplicate_groups: usize,
    /// Davon Gruppen, in denen das Ist weniger Positionen hat.
    pub duplicate_groups_short: usize,
    /// Fehlende Positionen in diesen Gruppen (Summe n − m).
    pub swallowed_duplicates: usize,
    /// Ist-Positionen ohne Soll-Gegenstück, nach Zone.
    pub phantoms_by_zone: BTreeMap<String, usize>,
    pub total_ok: bool,
    /// `None`, wenn das Soll keine MwSt-Tabelle hat.
    pub tax_ok: Option<bool>,
    pub store_ok: Option<bool>,
    pub date_ok: Option<bool>,
    pub head_ok: bool,
    pub items_ok: bool,
    /// Alle Felder und Positionen stimmen (Leitkennzahl).
    pub fully_correct: bool,
    /// Engine meldet „alle Prüfungen bestanden“.
    pub green: bool,
    pub false_green: bool,
    /// Engine hat den Beleg als „prüfen“ markiert.
    pub flagged: bool,
    pub runtime_ms: Option<f64>,
    pub cost_micro_eur: Option<i64>,
}

fn same_tax(a: &[TaxLine], b: &[TaxLine]) -> bool {
    let key = |t: &TaxLine| (t.rate_permille, t.gross_cents, t.net_cents, t.tax_cents);
    let mut x: Vec<_> = a.iter().map(key).collect();
    let mut y: Vec<_> = b.iter().map(key).collect();
    // Netto/Steuer nur vergleichen, wenn das Soll sie hat.
    for (i, t) in a.iter().enumerate() {
        if t.net_cents.is_none() || t.tax_cents.is_none() {
            x[i].2 = None;
            x[i].3 = None;
        }
    }
    if a.iter().all(|t| t.net_cents.is_none()) {
        for k in &mut y {
            k.2 = None;
            k.3 = None;
        }
    }
    x.sort();
    y.sort();
    x == y
}

fn store_matches(truth: &Truth, result: &ReceiptResult) -> Option<bool> {
    let t = truth
        .store
        .chain
        .as_deref()
        .or(truth.store.name.as_deref())?;
    let candidates = [result.store.chain.as_deref(), result.store.name.as_deref()];
    let t = normalize_name(t);
    Some(candidates.iter().flatten().any(|c| {
        let c = normalize_name(c);
        c == t || c.contains(&t)
    }))
}

fn qty_matches(t: &TruthItem, r: &Item) -> bool {
    match t.qty {
        None => r.qty.is_none() || (r.qty.unwrap() - 1.0).abs() < QTY_EPS,
        Some(q) => {
            let rq = r.qty.unwrap_or(1.0);
            (q - rq).abs() < QTY_EPS
        }
    }
}

fn source_matches(t: &TruthItem, r: &Item, ocr: &OcrDocument) -> Option<bool> {
    let src = t.source?;
    if r.source_line_ids.is_empty() {
        return None;
    }
    let pad = src.bbox.height() * 0.5;
    let mut any = false;
    for id in &r.source_line_ids {
        if let Some((page, b)) = ocr.bbox_of(id) {
            any = true;
            let cy = b.center_y();
            if page == src.page && cy >= src.bbox.top - pad && cy <= src.bbox.bottom + pad {
                return Some(true);
            }
        }
    }
    if any {
        Some(false)
    } else {
        None
    }
}

/// Zone, in der eine Ist-Position liegt (über die Mitte ihrer ersten
/// Quellzeile und die Zonenbänder des Solls).
fn zone_of(r: &Item, truth: &Truth, ocr: &OcrDocument) -> String {
    for id in &r.source_line_ids {
        if let Some((page, b)) = ocr.bbox_of(id) {
            let cy = b.center_y();
            if let Some(z) = truth
                .zones
                .iter()
                .find(|z| z.page == page && cy >= z.top && cy <= z.bottom)
            {
                return z.zone.as_str().to_string();
            }
        }
    }
    "unbekannt".to_string()
}

/// Bewertet einen Fall. `result = None` heißt: Engine hat nichts geliefert.
pub fn score_case(truth: &Truth, result: Option<&ReceiptResult>, ocr: &OcrDocument) -> CaseScore {
    let empty;
    let r = match result {
        Some(r) => r,
        None => {
            empty = ReceiptResult {
                schema_version: 1,
                receipt_id: truth.receipt_id.clone(),
                engine: String::new(),
                engine_version: String::new(),
                store: Default::default(),
                date: None,
                time: None,
                currency: None,
                total_cents: None,
                tax: vec![],
                payment: None,
                items: vec![],
                checks: vec![],
                status: Status::Failed,
                runtime_ms: None,
                cost_micro_eur: None,
                debug: None,
            };
            &empty
        }
    };

    // Paare: Betrag exakt, Typ gleich, Name ≥ 0,8. Gewicht: 1000 je Paar
    // (Anzahl zuerst), dann Namensähnlichkeit, Bildstelle und Menge.
    let weights: Vec<Vec<Option<f64>>> = truth
        .items
        .iter()
        .map(|t| {
            r.items
                .iter()
                .map(|ri| {
                    if ri.amount_cents != t.amount_cents || ri.item_type != t.item_type {
                        return None;
                    }
                    let sim = name_similarity(&t.name, &ri.name);
                    if sim < NAME_THRESHOLD {
                        return None;
                    }
                    let src = match source_matches(t, ri, ocr) {
                        Some(true) => 5.0,
                        _ => 0.0,
                    };
                    let q = if qty_matches(t, ri) { 1.0 } else { 0.0 };
                    Some(1000.0 + sim * 10.0 + src + q)
                })
                .collect()
        })
        .collect();
    let matched = max_weight_matching(&weights);
    let pairs: Vec<Pair> = matched
        .iter()
        .map(|&(ti, ri)| Pair {
            truth: ti,
            result: ri,
            name_similarity: name_similarity(&truth.items[ti].name, &r.items[ri].name),
            qty_ok: qty_matches(&truth.items[ti], &r.items[ri]),
            source_ok: source_matches(&truth.items[ti], &r.items[ri], ocr),
        })
        .collect();
    let unmatched_truth: Vec<usize> = (0..truth.items.len())
        .filter(|i| !matched.iter().any(|(t, _)| t == i))
        .collect();
    let unmatched_result: Vec<usize> = (0..r.items.len())
        .filter(|i| !matched.iter().any(|(_, x)| x == i))
        .collect();

    let amount_only: Vec<Vec<Option<f64>>> = truth
        .items
        .iter()
        .map(|t| {
            r.items
                .iter()
                .map(|ri| (ri.amount_cents == t.amount_cents).then_some(1.0))
                .collect()
        })
        .collect();
    let matched_amount_only = max_weight_matching(&amount_only).len();

    // Verschluckte Duplikate: Soll-Gruppen gleicher Positionen (Typ, Betrag,
    // Name), n ≥ 2, im Ist mit weniger zugeordneten Positionen.
    let mut groups: BTreeMap<(String, i64, String), (usize, usize)> = BTreeMap::new();
    for (i, t) in truth.items.iter().enumerate() {
        let key = (
            t.item_type.as_str().to_string(),
            t.amount_cents,
            normalize_name(&t.name),
        );
        let e = groups.entry(key).or_default();
        e.0 += 1;
        if pairs.iter().any(|p| p.truth == i) {
            e.1 += 1;
        }
    }
    let dup: Vec<_> = groups.values().filter(|(n, _)| *n >= 2).collect();
    let duplicate_groups = dup.len();
    let duplicate_groups_short = dup.iter().filter(|(n, m)| m < n).count();
    let swallowed_duplicates = dup.iter().map(|(n, m)| n - m).sum();

    let mut phantoms_by_zone = BTreeMap::new();
    for &ri in &unmatched_result {
        *phantoms_by_zone
            .entry(zone_of(&r.items[ri], truth, ocr))
            .or_insert(0) += 1;
    }

    let total_ok = r.total_cents == Some(truth.total_cents);
    let tax_ok = (!truth.tax.is_empty()).then(|| same_tax(&truth.tax, &r.tax));
    let store_ok = store_matches(truth, r);
    let date_ok = truth.date.as_ref().map(|d| r.date.as_ref() == Some(d));
    let head_ok = store_ok.unwrap_or(true) && date_ok.unwrap_or(true);
    let items_ok =
        unmatched_truth.is_empty() && unmatched_result.is_empty() && pairs.iter().all(|p| p.qty_ok);
    let fully_correct =
        result.is_some() && items_ok && total_ok && tax_ok.unwrap_or(true) && head_ok;
    let green = r.status == Status::Ok;

    CaseScore {
        id: truth.receipt_id.clone(),
        group: truth.group_id().to_string(),
        holdout: truth.holdout,
        tags: truth.tags.clone(),
        missing_result: result.is_none(),
        status: result.map(|r| r.status),
        truth_items: truth.items.len(),
        result_items: r.items.len(),
        pairs,
        unmatched_truth,
        unmatched_result,
        matched_amount_only,
        duplicate_groups,
        duplicate_groups_short,
        swallowed_duplicates,
        phantoms_by_zone,
        total_ok,
        tax_ok,
        store_ok,
        date_ok,
        head_ok,
        items_ok,
        fully_correct,
        green,
        false_green: green && !fully_correct,
        flagged: !green,
        runtime_ms: r.runtime_ms,
        cost_micro_eur: r.cost_micro_eur,
    }
}

/// Zusammengefasste Kennzahlen über mehrere Fälle.
#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Default)]
pub struct Summary {
    pub cases: usize,
    pub missing_results: usize,
    pub truth_items: usize,
    pub result_items: usize,
    pub matched_items: usize,
    pub precision: f64,
    pub recall: f64,
    pub f1: f64,
    /// F1, wenn nur der Betrag zählt (Diagnose).
    pub f1_amount_only: f64,
    pub qty_correct_rate: f64,
    /// Anteil der Paare mit passender Bildstelle (nur Paare, wo bekannt).
    pub source_hit_rate: Option<f64>,
    pub duplicate_groups: usize,
    pub duplicate_groups_short: usize,
    pub swallowed_duplicates: usize,
    pub phantoms: usize,
    pub phantoms_by_zone: BTreeMap<String, usize>,
    pub total_hit_rate: f64,
    pub tax_hit_rate: Option<f64>,
    pub head_hit_rate: f64,
    /// Bon ohne Korrektur korrekt (Leitkennzahl).
    pub fully_correct_rate: f64,
    /// Grün, aber falsch, bezogen auf alle Fälle.
    pub false_green_rate: f64,
    pub green_rate: f64,
    /// Anteil der falschen Bons, die markiert waren.
    pub flag_hit_rate: Option<f64>,
    pub runtime_ms_mean: Option<f64>,
    pub cost_micro_eur_total: i64,
}

fn rate(n: usize, d: usize) -> f64 {
    if d == 0 {
        0.0
    } else {
        n as f64 / d as f64
    }
}

pub fn summarize<'a>(scores: impl IntoIterator<Item = &'a CaseScore>) -> Summary {
    let v: Vec<&CaseScore> = scores.into_iter().collect();
    let mut s = Summary {
        cases: v.len(),
        ..Default::default()
    };
    if v.is_empty() {
        return s;
    }
    let mut amount_only = 0;
    let mut qty_ok = 0;
    let (mut src_ok, mut src_known) = (0, 0);
    let (mut tax_ok, mut tax_known) = (0, 0);
    let mut wrong = 0;
    let mut wrong_flagged = 0;
    let mut runtimes = vec![];
    for c in &v {
        s.missing_results += usize::from(c.missing_result);
        s.truth_items += c.truth_items;
        s.result_items += c.result_items;
        s.matched_items += c.pairs.len();
        amount_only += c.matched_amount_only;
        qty_ok += c.pairs.iter().filter(|p| p.qty_ok).count();
        for p in &c.pairs {
            if let Some(ok) = p.source_ok {
                src_known += 1;
                src_ok += usize::from(ok);
            }
        }
        s.duplicate_groups += c.duplicate_groups;
        s.duplicate_groups_short += c.duplicate_groups_short;
        s.swallowed_duplicates += c.swallowed_duplicates;
        for (z, n) in &c.phantoms_by_zone {
            *s.phantoms_by_zone.entry(z.clone()).or_insert(0) += n;
            s.phantoms += n;
        }
        if let Some(ok) = c.tax_ok {
            tax_known += 1;
            tax_ok += usize::from(ok);
        }
        if !c.fully_correct {
            wrong += 1;
            wrong_flagged += usize::from(c.flagged);
        }
        if let Some(ms) = c.runtime_ms {
            runtimes.push(ms);
        }
        s.cost_micro_eur_total += c.cost_micro_eur.unwrap_or(0);
    }
    let n = v.len();
    s.precision = rate(s.matched_items, s.result_items);
    s.recall = rate(s.matched_items, s.truth_items);
    s.f1 = f1(s.precision, s.recall);
    s.f1_amount_only = f1(
        rate(amount_only, s.result_items),
        rate(amount_only, s.truth_items),
    );
    s.qty_correct_rate = rate(qty_ok, s.matched_items);
    s.source_hit_rate = (src_known > 0).then(|| rate(src_ok, src_known));
    s.total_hit_rate = rate(v.iter().filter(|c| c.total_ok).count(), n);
    s.tax_hit_rate = (tax_known > 0).then(|| rate(tax_ok, tax_known));
    s.head_hit_rate = rate(v.iter().filter(|c| c.head_ok).count(), n);
    s.fully_correct_rate = rate(v.iter().filter(|c| c.fully_correct).count(), n);
    s.false_green_rate = rate(v.iter().filter(|c| c.false_green).count(), n);
    s.green_rate = rate(v.iter().filter(|c| c.green).count(), n);
    s.flag_hit_rate = (wrong > 0).then(|| rate(wrong_flagged, wrong));
    s.runtime_ms_mean =
        (!runtimes.is_empty()).then(|| runtimes.iter().sum::<f64>() / runtimes.len() as f64);
    s
}

fn f1(p: f64, r: f64) -> f64 {
    if p + r == 0.0 {
        0.0
    } else {
        2.0 * p * r / (p + r)
    }
}

/// Zonen in fester Reihenfolge (für Berichte).
pub fn zone_names() -> Vec<&'static str> {
    [
        Zone::Kopf,
        Zone::Positionen,
        Zone::Summe,
        Zone::Zahlung,
        Zone::Mwst,
        Zone::Fuss,
    ]
    .iter()
    .map(|z| z.as_str())
    .chain(["unbekannt"])
    .collect()
}

#[cfg(test)]
mod tests {
    use super::*;
    use receipt_core::ocr::*;
    use receipt_core::receipt::*;

    fn ocr() -> OcrDocument {
        OcrDocument {
            schema_version: 1,
            receipt_id: "t".into(),
            source: OcrSource::default(),
            pages: vec![],
        }
    }

    fn ti(name: &str, amount: i64) -> TruthItem {
        TruthItem {
            item_type: ItemType::Article,
            name: name.into(),
            qty: None,
            unit: None,
            unit_price_cents: None,
            amount_cents: amount,
            tax_code: None,
            source: None,
        }
    }

    fn ri(name: &str, amount: i64) -> Item {
        Item {
            item_type: ItemType::Article,
            name: name.into(),
            qty: None,
            unit: None,
            unit_price_cents: None,
            amount_cents: amount,
            tax_code: None,
            source_line_ids: vec![],
            confidence: None,
        }
    }

    fn truth(items: Vec<TruthItem>, total: i64) -> Truth {
        Truth {
            schema_version: 1,
            receipt_id: "t".into(),
            group: None,
            holdout: false,
            tags: vec![],
            store: Store {
                name: Some("Laden".into()),
                chain: None,
            },
            date: Some("2026-11-03".into()),
            time: None,
            currency: None,
            total_cents: total,
            tax: vec![],
            payment: None,
            items,
            zones: vec![],
            printed_item_count: None,
            note: None,
        }
    }

    fn result(items: Vec<Item>, total: i64, status: Status) -> ReceiptResult {
        ReceiptResult {
            schema_version: 1,
            receipt_id: "t".into(),
            engine: "x".into(),
            engine_version: "1".into(),
            store: Store {
                name: Some("LADEN".into()),
                chain: None,
            },
            date: Some("2026-11-03".into()),
            time: None,
            currency: None,
            total_cents: Some(total),
            tax: vec![],
            payment: None,
            items,
            checks: vec![],
            status,
            runtime_ms: None,
            cost_micro_eur: None,
            debug: None,
        }
    }

    #[test]
    fn perfekt() {
        let t = truth(vec![ti("MILCH", 119), ti("MILCH", 119)], 238);
        let r = result(vec![ri("MILCH", 119), ri("MILCH", 119)], 238, Status::Ok);
        let c = score_case(&t, Some(&r), &ocr());
        assert!(c.fully_correct);
        assert!(!c.false_green);
        assert_eq!(c.duplicate_groups, 1);
        assert_eq!(c.swallowed_duplicates, 0);
        let s = summarize([&c]);
        assert_eq!(s.f1, 1.0);
        assert_eq!(s.fully_correct_rate, 1.0);
    }

    #[test]
    fn verschlucktes_duplikat_und_falsch_gruen() {
        let t = truth(
            vec![ti("MILCH", 119), ti("MILCH", 119), ti("BROT", 200)],
            438,
        );
        let r = result(vec![ri("MILCH", 119), ri("BROT", 200)], 438, Status::Ok);
        let c = score_case(&t, Some(&r), &ocr());
        assert_eq!(c.pairs.len(), 2);
        assert_eq!(c.swallowed_duplicates, 1);
        assert_eq!(c.duplicate_groups_short, 1);
        assert!(!c.fully_correct);
        assert!(c.false_green, "grün gemeldet, aber eine Position fehlt");
        let s = summarize([&c]);
        assert!((s.precision - 1.0).abs() < 1e-9);
        assert!((s.recall - 2.0 / 3.0).abs() < 1e-9);
        assert_eq!(s.false_green_rate, 1.0);
        assert_eq!(s.flag_hit_rate, Some(0.0));
    }

    #[test]
    fn phantom_nach_zone() {
        let mut t = truth(vec![ti("MILCH", 119)], 119);
        t.zones = vec![
            ZoneBand {
                zone: Zone::Positionen,
                page: 0,
                top: 0.0,
                bottom: 100.0,
            },
            ZoneBand {
                zone: Zone::Zahlung,
                page: 0,
                top: 100.0,
                bottom: 200.0,
            },
        ];
        let mut doc = ocr();
        doc.pages.push(OcrPage {
            index: 0,
            width: 100,
            height: 200,
            image: None,
            blocks: vec![OcrBlock {
                id: "b".into(),
                bbox: BBox::default(),
                lines: vec![OcrLine {
                    id: "L9".into(),
                    text: "BAR 5,00".into(),
                    bbox: BBox::new(0.0, 150.0, 50.0, 160.0),
                    corners: None,
                    confidence: None,
                    angle: None,
                    words: vec![],
                }],
            }],
        });
        let mut phantom = ri("BAR", 500);
        phantom.source_line_ids = vec!["L9".into()];
        let r = result(vec![ri("MILCH", 119), phantom], 119, Status::NeedsReview);
        let c = score_case(&t, Some(&r), &doc);
        assert_eq!(c.phantoms_by_zone.get("zahlung"), Some(&1));
        assert!(c.flagged);
        let s = summarize([&c]);
        assert_eq!(s.flag_hit_rate, Some(1.0));
    }

    #[test]
    fn name_unscharf_betrag_exakt_typ_gleich() {
        let t = truth(vec![ti("BUTTER", 199)], 199);
        let mut wrong_type = ri("BUTTER", 199);
        wrong_type.item_type = ItemType::Discount;
        for (r, ok) in [
            (ri("BUTTFR", 199), true),
            (ri("BUTTER", 198), false),
            (ri("KÄSE", 199), false),
            (wrong_type, false),
        ] {
            let c = score_case(&t, Some(&result(vec![r], 199, Status::Ok)), &ocr());
            assert_eq!(c.pairs.len() == 1, ok);
        }
    }

    #[test]
    fn menge_zaehlt_fuer_bon_ohne_korrektur() {
        let mut t1 = ti("BROT", 258);
        t1.qty = Some(2.0);
        let t = truth(vec![t1], 258);
        let r = result(vec![ri("BROT", 258)], 258, Status::Ok);
        let c = score_case(&t, Some(&r), &ocr());
        assert_eq!(c.pairs.len(), 1);
        assert!(!c.items_ok);
        assert!(!c.fully_correct);
    }

    #[test]
    fn fehlendes_ergebnis() {
        let t = truth(vec![ti("MILCH", 119)], 119);
        let c = score_case(&t, None, &ocr());
        assert!(c.missing_result);
        assert!(!c.fully_correct);
        assert!(c.flagged);
    }
}
