//! Die Messlatte selbst testen: an den künstlichen Testbons mit bekannter
//! Wahrheit muss das Soll als Ergebnis 100 % ergeben, und jede gezielte
//! Verfälschung muss genau in der passenden Kennzahl auftauchen.

use std::path::PathBuf;

use bench::report::{build_report, regressions};
use bench::score::{score_case, summarize};
use bench::set::{load_set, Case};
use receipt_core::receipt::{Item, ItemType, ReceiptResult, Status, Truth};

fn set() -> Vec<Case> {
    let dir = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../testbons/kuenstlich");
    let cases = load_set(&dir).expect("Testbons laden");
    assert!(cases.len() >= 40, "zu wenige Testbons: {}", cases.len());
    cases
}

/// Quellzeilen-IDs einer Soll-Position: alle OCR-Zeilen, deren Mitte in der
/// Soll-Box liegt.
fn ids_in(case: &Case, t: &receipt_core::receipt::TruthItem) -> Vec<String> {
    let Some(src) = t.source else { return vec![] };
    case.ocr
        .lines()
        .filter(|(p, l)| {
            *p == src.page
                && src
                    .bbox
                    .contains_point(l.bbox.center_x(), l.bbox.center_y())
        })
        .map(|(_, l)| l.id.clone())
        .collect()
}

/// Das Soll als Ergebnis einer „perfekten Engine“.
fn oracle(case: &Case, t: &Truth) -> ReceiptResult {
    ReceiptResult {
        schema_version: 1,
        receipt_id: t.receipt_id.clone(),
        engine: "orakel".into(),
        engine_version: "1".into(),
        store: t.store.clone(),
        date: t.date.clone(),
        time: t.time.clone(),
        currency: t.currency.clone(),
        total_cents: Some(t.total_cents),
        tax: t.tax.clone(),
        payment: t.payment.clone(),
        items: t
            .items
            .iter()
            .map(|i| Item {
                item_type: i.item_type,
                name: i.name.clone(),
                qty: i.qty,
                unit: i.unit,
                unit_price_cents: i.unit_price_cents,
                amount_cents: i.amount_cents,
                tax_code: i.tax_code.clone(),
                source_line_ids: ids_in(case, i),
                confidence: None,
            })
            .collect(),
        checks: vec![],
        status: Status::Ok,
        runtime_ms: Some(0.0),
        cost_micro_eur: Some(0),
        debug: None,
    }
}

#[test]
fn orakel_ergibt_hundert_prozent() {
    let cases = set();
    let scores: Vec<_> = cases
        .iter()
        .map(|c| {
            let t = c.truth.as_ref().expect("truth.json");
            score_case(t, Some(&oracle(c, t)), &c.ocr)
        })
        .collect();
    for s in &scores {
        assert!(s.fully_correct, "{} nicht korrekt: {s:?}", s.id);
        assert!(
            s.pairs.iter().all(|p| p.source_ok != Some(false)),
            "{}: Bildstelle",
            s.id
        );
    }
    let s = summarize(&scores);
    assert_eq!(s.f1, 1.0);
    assert_eq!(s.fully_correct_rate, 1.0);
    assert_eq!(s.false_green_rate, 0.0);
    assert_eq!(s.phantoms, 0);
    assert_eq!(s.swallowed_duplicates, 0);
    assert_eq!(s.source_hit_rate, Some(1.0));
    assert!(
        s.duplicate_groups >= 10,
        "Set braucht viele Duplikat-Gruppen, hat {}",
        s.duplicate_groups
    );
}

#[test]
fn set_deckt_pflichtmerkmale_ab() {
    let cases = set();
    for tag in [
        "duplikate",
        "menge",
        "gewicht",
        "rabatt",
        "pfand",
        "storno",
        "mehrseitig",
        "foto",
        "flach",
    ] {
        let n = cases
            .iter()
            .filter(|c| c.truth.as_ref().unwrap().tags.iter().any(|t| t == tag))
            .count();
        assert!(n >= 4, "Merkmal {tag}: nur {n} Fälle");
    }
    let hold = cases
        .iter()
        .filter(|c| c.truth.as_ref().unwrap().holdout)
        .count();
    let share = hold as f64 / cases.len() as f64;
    assert!((0.15..=0.25).contains(&share), "Holdout-Anteil {share}");
    // Varianten eines Bons liegen immer gemeinsam im Holdout oder nicht.
    for c in &cases {
        let t = c.truth.as_ref().unwrap();
        for d in &cases {
            let u = d.truth.as_ref().unwrap();
            if t.group_id() == u.group_id() {
                assert_eq!(t.holdout, u.holdout, "{} / {}", c.id, d.id);
            }
        }
    }
}

#[test]
fn soll_ist_in_sich_stimmig() {
    // Die Wahrheit erfüllt selbst alle Prüfregeln (sonst taugt sie nicht als Soll).
    for c in set() {
        let t = c.truth.as_ref().unwrap();
        let r = oracle(&c, t);
        let checks = receipt_core::checks::run_all(&receipt_core::checks::CheckInput {
            items: &r.items,
            total_cents: r.total_cents,
            tax: &r.tax,
            payment: r.payment.as_ref(),
            amount_line_ids: &[],
            printed_item_count: t.printed_item_count,
            date: r.date.as_deref(),
            today: Some("2026-12-31"),
        });
        assert!(
            receipt_core::checks::all_green(&checks),
            "{}: {:#?}",
            c.id,
            checks.iter().filter(|x| x.failed()).collect::<Vec<_>>()
        );
    }
}

/// Erster Fall mit einer Duplikat-Gruppe.
fn mit_duplikat(cases: &[Case]) -> (&Case, usize) {
    for c in cases {
        let t = c.truth.as_ref().unwrap();
        for (i, a) in t.items.iter().enumerate() {
            if t.items.iter().enumerate().any(|(j, b)| {
                j != i
                    && b.name == a.name
                    && b.amount_cents == a.amount_cents
                    && b.item_type == a.item_type
            }) {
                return (c, i);
            }
        }
    }
    panic!("kein Duplikat im Set");
}

#[test]
fn verschlucktes_duplikat_wird_gezaehlt() {
    let cases = set();
    let (c, i) = mit_duplikat(&cases);
    let t = c.truth.as_ref().unwrap();
    let mut r = oracle(c, t);
    r.items.remove(i);
    let s = score_case(t, Some(&r), &c.ocr);
    assert_eq!(s.swallowed_duplicates, 1);
    assert_eq!(s.unmatched_truth.len(), 1);
    assert!(s.false_green, "grün, aber falsch");
    assert!(!s.fully_correct);
}

#[test]
fn zusammengefasstes_duplikat_ist_falsch() {
    // „2 × MILCH 2,38“ statt zweier Zeilen: zählt als zwei fehlende und ein Phantom.
    let cases = set();
    let (c, i) = mit_duplikat(&cases);
    let t = c.truth.as_ref().unwrap();
    let mut r = oracle(c, t);
    let name = r.items[i].name.clone();
    let amount = r.items[i].amount_cents;
    let j = r
        .items
        .iter()
        .enumerate()
        .position(|(j, x)| j != i && x.name == name && x.amount_cents == amount)
        .unwrap();
    r.items[i].amount_cents *= 2;
    r.items[i].qty = Some(2.0);
    r.items.remove(j);
    let s = score_case(t, Some(&r), &c.ocr);
    assert!(s.swallowed_duplicates >= 2);
    assert_eq!(s.unmatched_result.len(), 1);
}

#[test]
fn phantom_aus_der_zahlung_landet_in_zone_zahlung() {
    let cases = set();
    let c = cases.iter().find(|c| c.id.ends_with("-flach")).unwrap();
    let t = c.truth.as_ref().unwrap();
    let zahlung = t
        .zones
        .iter()
        .find(|z| z.zone == receipt_core::receipt::Zone::Zahlung)
        .unwrap();
    let line = c
        .ocr
        .lines()
        .find(|(p, l)| {
            *p == zahlung.page
                && l.bbox.center_y() > zahlung.top
                && l.bbox.center_y() < zahlung.bottom
        })
        .unwrap()
        .1;
    let mut r = oracle(c, t);
    r.items.push(Item {
        item_type: ItemType::Article,
        name: line.text.clone(),
        qty: None,
        unit: None,
        unit_price_cents: None,
        amount_cents: 1234,
        tax_code: None,
        source_line_ids: vec![line.id.clone()],
        confidence: None,
    });
    let s = score_case(t, Some(&r), &c.ocr);
    assert_eq!(
        s.phantoms_by_zone.get("zahlung"),
        Some(&1),
        "{:?}",
        s.phantoms_by_zone
    );
    assert!(s.false_green);
}

#[test]
fn falscher_betrag_menge_summe_kopf() {
    let cases = set();
    let c = &cases[0];
    let t = c.truth.as_ref().unwrap();
    let base = oracle(c, t);

    let mut r = base.clone();
    r.items[0].amount_cents += 1;
    let s = score_case(t, Some(&r), &c.ocr);
    assert_eq!((s.unmatched_truth.len(), s.unmatched_result.len()), (1, 1));
    assert_eq!(s.matched_amount_only, t.items.len() - 1);

    let mut r = base.clone();
    r.total_cents = Some(t.total_cents + 100);
    assert!(!score_case(t, Some(&r), &c.ocr).total_ok);

    let mut r = base.clone();
    r.date = Some("2000-01-01".into());
    let s = score_case(t, Some(&r), &c.ocr);
    assert!(!s.head_ok && !s.fully_correct);

    let mut r = base.clone();
    r.status = Status::NeedsReview;
    r.date = Some("2000-01-01".into());
    let s = score_case(t, Some(&r), &c.ocr);
    assert!(s.flagged && !s.false_green);
}

#[test]
fn regression_wird_erkannt_holdout_nicht() {
    let cases = set();
    let good: Vec<_> = cases
        .iter()
        .map(|c| {
            let t = c.truth.as_ref().unwrap();
            score_case(t, Some(&oracle(c, t)), &c.ocr)
        })
        .collect();
    let before = build_report("orakel", "1", "kuenstlich", good.clone());
    // Nur einen Holdout-Fall verschlechtern: keine Regression.
    let mut worse_hold = good.clone();
    let hc = cases
        .iter()
        .position(|c| c.truth.as_ref().unwrap().holdout)
        .unwrap();
    worse_hold[hc] = score_case(cases[hc].truth.as_ref().unwrap(), None, &cases[hc].ocr);
    assert!(regressions(&build_report("x", "2", "k", worse_hold), &before).is_empty());
    // Einen Trainingsfall verschlechtern: Regression.
    let mut worse_train = good;
    let tc = cases
        .iter()
        .position(|c| !c.truth.as_ref().unwrap().holdout)
        .unwrap();
    worse_train[tc] = score_case(cases[tc].truth.as_ref().unwrap(), None, &cases[tc].ocr);
    assert!(!regressions(&build_report("x", "2", "k", worse_train), &before).is_empty());
}
