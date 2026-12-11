//! Prüfregeln aus Konzept 3.8 als reine Funktionen.
//!
//! Jede Regel liefert ein [`CheckResult`]. Eine Regel, für die Angaben
//! fehlen (z. B. keine MwSt-Tabelle gelesen), ist `skipped` und zählt weder
//! als bestanden noch als gescheitert.

use std::collections::{BTreeMap, HashMap};

use serde::{Deserialize, Serialize};

use crate::receipt::{Item, ItemType, Payment, TaxLine};

/// Ausgang einer Prüfung.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Outcome {
    Passed,
    Failed,
    Skipped,
}

/// Ergebnis einer Prüfregel.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct CheckResult {
    /// z. B. `sum`, `tax_per_rate`, `tax_arithmetic`, `line_math`,
    /// `payment`, `amount_column`, `plausibility`.
    pub name: String,
    pub outcome: Outcome,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub expected_cents: Option<i64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub actual_cents: Option<i64>,
    /// Kurze Begründung, auf Deutsch.
    #[serde(default, skip_serializing_if = "String::is_empty")]
    pub message: String,
    /// Betroffene Positionen (Index in `items`) oder Zeilen-IDs.
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub items: Vec<usize>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub line_ids: Vec<String>,
}

impl CheckResult {
    fn new(name: &str, outcome: Outcome) -> Self {
        Self {
            name: name.to_string(),
            outcome,
            expected_cents: None,
            actual_cents: None,
            message: String::new(),
            items: vec![],
            line_ids: vec![],
        }
    }
    fn skipped(name: &str, why: &str) -> Self {
        let mut c = Self::new(name, Outcome::Skipped);
        c.message = why.to_string();
        c
    }
    pub fn passed(&self) -> bool {
        self.outcome == Outcome::Passed
    }
    pub fn failed(&self) -> bool {
        self.outcome == Outcome::Failed
    }
}

/// Σ Positionen (mit Vorzeichen) = Bonsumme.
pub fn check_sum(items: &[Item], total_cents: Option<i64>) -> CheckResult {
    let Some(total) = total_cents else {
        return CheckResult::skipped("sum", "keine Summe gelesen");
    };
    if items.is_empty() {
        let mut c = CheckResult::new("sum", Outcome::Failed);
        c.expected_cents = Some(total);
        c.actual_cents = Some(0);
        c.message = "keine Positionen".into();
        return c;
    }
    let sum: i64 = items.iter().map(|i| i.amount_cents).sum();
    let mut c = CheckResult::new(
        "sum",
        if sum == total {
            Outcome::Passed
        } else {
            Outcome::Failed
        },
    );
    c.expected_cents = Some(total);
    c.actual_cents = Some(sum);
    if sum != total {
        c.message = format!("Differenz {}", fmt_cents(sum - total));
    }
    c
}

/// Σ Positionen je Steuerkennzeichen = Brutto der MwSt-Zeile mit diesem
/// Kennzeichen. Eine Prüfung je Zeile der Tabelle, damit sichtbar wird,
/// welche Gruppe falsch ist.
pub fn check_tax_per_rate(items: &[Item], tax: &[TaxLine]) -> Vec<CheckResult> {
    if tax.is_empty() {
        return vec![CheckResult::skipped(
            "tax_per_rate",
            "keine MwSt-Tabelle gelesen",
        )];
    }
    let mut by_code: HashMap<&str, (i64, Vec<usize>)> = HashMap::new();
    for (i, it) in items.iter().enumerate() {
        if let Some(code) = it.tax_code.as_deref() {
            let e = by_code.entry(code).or_default();
            e.0 += it.amount_cents;
            e.1.push(i);
        }
    }
    let mut out = vec![];
    for line in tax {
        let Some(code) = line.code.as_deref() else {
            out.push(CheckResult::skipped(
                "tax_per_rate",
                "MwSt-Zeile ohne Kennzeichen",
            ));
            continue;
        };
        let (sum, idx) = by_code.get(code).cloned().unwrap_or_default();
        let ok = sum == line.gross_cents;
        let mut c = CheckResult::new(
            "tax_per_rate",
            if ok { Outcome::Passed } else { Outcome::Failed },
        );
        c.expected_cents = Some(line.gross_cents);
        c.actual_cents = Some(sum);
        c.items = idx;
        c.message = if ok {
            format!("{code} ({})", fmt_rate(line.rate_permille))
        } else {
            format!(
                "Fehler bei {}-Artikeln ({code}): Differenz {}",
                fmt_rate(line.rate_permille),
                fmt_cents(sum - line.gross_cents)
            )
        };
        out.push(c);
    }
    out
}

/// Netto + Steuer = Brutto, Steuer ≈ Netto × Satz (± 1 Cent je Zeile).
pub fn check_tax_arithmetic(tax: &[TaxLine]) -> CheckResult {
    let full: Vec<_> = tax
        .iter()
        .filter(|t| t.net_cents.is_some() && t.tax_cents.is_some())
        .collect();
    if full.is_empty() {
        return CheckResult::skipped("tax_arithmetic", "keine vollständige MwSt-Zeile");
    }
    let mut bad = vec![];
    for (i, t) in full.iter().enumerate() {
        let net = t.net_cents.unwrap();
        let tx = t.tax_cents.unwrap();
        let expected_tax = (net as f64 * t.rate_permille as f64 / 1000.0).round() as i64;
        if net + tx != t.gross_cents || (expected_tax - tx).abs() > 1 {
            bad.push(i);
        }
    }
    let mut c = CheckResult::new(
        "tax_arithmetic",
        if bad.is_empty() {
            Outcome::Passed
        } else {
            Outcome::Failed
        },
    );
    if !bad.is_empty() {
        c.message = format!("{} MwSt-Zeile(n) rechnen nicht", bad.len());
    }
    c.items = bad;
    c
}

/// Σ Brutto der MwSt-Tabelle = Bonsumme (fängt falsch gelesene Tabellen).
pub fn check_tax_total(tax: &[TaxLine], total_cents: Option<i64>) -> CheckResult {
    let Some(total) = total_cents else {
        return CheckResult::skipped("tax_total", "keine Summe gelesen");
    };
    if tax.is_empty() {
        return CheckResult::skipped("tax_total", "keine MwSt-Tabelle gelesen");
    }
    let sum: i64 = tax.iter().map(|t| t.gross_cents).sum();
    let mut c = CheckResult::new(
        "tax_total",
        if sum == total {
            Outcome::Passed
        } else {
            Outcome::Failed
        },
    );
    c.expected_cents = Some(total);
    c.actual_cents = Some(sum);
    if sum != total {
        c.message = format!("MwSt-Brutto weicht um {} ab", fmt_cents(sum - total));
    }
    c
}

/// Erlaubte Abweichung von Menge × Einzelpreis in Cent: Kassen runden
/// kaufmännisch, Gewichtsware kann auf ganze Cent abweichen.
pub fn line_math_tolerance_cents(qty: f64) -> i64 {
    if qty.fract().abs() < 1e-9 {
        0
    } else {
        1
    }
}

/// Menge × Einzelpreis = Betrag, für jede Position mit beiden Angaben.
pub fn check_line_math(items: &[Item]) -> CheckResult {
    let mut bad = vec![];
    let mut checked = 0;
    for (i, it) in items.iter().enumerate() {
        if let (Some(q), Some(p)) = (it.qty, it.unit_price_cents) {
            checked += 1;
            let expect = (q * p as f64).round() as i64;
            if (expect - it.amount_cents.abs()).abs() > line_math_tolerance_cents(q) {
                bad.push(i);
            }
        }
    }
    if checked == 0 {
        return CheckResult::skipped("line_math", "keine Position mit Menge und Einzelpreis");
    }
    let mut c = CheckResult::new(
        "line_math",
        if bad.is_empty() {
            Outcome::Passed
        } else {
            Outcome::Failed
        },
    );
    if !bad.is_empty() {
        c.message = format!("{} Position(en): Menge × Preis ≠ Betrag", bad.len());
    }
    c.items = bad;
    c
}

/// Zahlung: Gegeben − Rückgeld = Summe; Kartenbetrag = Summe (− Gutschein).
pub fn check_payment(total_cents: Option<i64>, payment: Option<&Payment>) -> CheckResult {
    let (Some(total), Some(p)) = (total_cents, payment) else {
        return CheckResult::skipped("payment", "keine Zahlungsangaben");
    };
    // Trinkgeld wird über der gedruckten Summe bezahlt (Karte = Summe +
    // Trinkgeld); es ist keine Position.
    let due = total - p.voucher_cents.unwrap_or(0) + p.tip_cents.unwrap_or(0);
    let mut parts = vec![];
    let mut ok = true;
    if let Some(given) = p.given_cents {
        let paid = given - p.change_cents.unwrap_or(0);
        let card = p.card_cents.unwrap_or(0);
        if paid + card != due {
            ok = false;
            parts.push(format!(
                "Gegeben − Rückgeld = {} statt {}",
                fmt_cents(paid),
                fmt_cents(due - card)
            ));
        }
    } else if let Some(card) = p.card_cents {
        if card != due {
            ok = false;
            parts.push(format!(
                "Karte {} statt {}",
                fmt_cents(card),
                fmt_cents(due)
            ));
        }
    } else {
        return CheckResult::skipped("payment", "kein Zahlbetrag gelesen");
    }
    let mut c = CheckResult::new(
        "payment",
        if ok { Outcome::Passed } else { Outcome::Failed },
    );
    c.expected_cents = Some(due);
    c.message = parts.join("; ");
    c
}

/// Betragsspalte (Konzept 3.7): Jeder Betrag der Positionszone gehört zu
/// genau einer Position. `amount_line_ids` sind die Zeilen- oder Wort-IDs
/// aller Beträge in der Betragsspalte der Positionszone.
pub fn check_amount_column(items: &[Item], amount_line_ids: &[String]) -> CheckResult {
    if amount_line_ids.is_empty() {
        return CheckResult::skipped("amount_column", "Betragsspalte nicht bestimmt");
    }
    let mut uses: BTreeMap<&str, usize> =
        amount_line_ids.iter().map(|id| (id.as_str(), 0)).collect();
    for it in items {
        for id in &it.source_line_ids {
            if let Some(n) = uses.get_mut(id.as_str()) {
                *n += 1;
            }
        }
    }
    let missing: Vec<String> = uses
        .iter()
        .filter(|(_, n)| **n == 0)
        .map(|(id, _)| id.to_string())
        .collect();
    let double: Vec<String> = uses
        .iter()
        .filter(|(_, n)| **n > 1)
        .map(|(id, _)| id.to_string())
        .collect();
    let ok = missing.is_empty() && double.is_empty();
    let mut c = CheckResult::new(
        "amount_column",
        if ok { Outcome::Passed } else { Outcome::Failed },
    );
    let mut msg = vec![];
    if !missing.is_empty() {
        msg.push(format!(
            "{} Betrag/Beträge ohne Position (fehlt?)",
            missing.len()
        ));
    }
    if !double.is_empty() {
        msg.push(format!(
            "{} Betrag/Beträge doppelt vergeben (doppelt?)",
            double.len()
        ));
    }
    c.message = msg.join("; ");
    c.line_ids = missing.into_iter().chain(double).collect();
    c
}

/// Gedruckte Artikelanzahl gegen die Positionen prüfen (Konzept 3.7).
/// Gezählt werden Artikel (Menge als Stückzahl, wenn ganzzahlig).
pub fn check_item_count(items: &[Item], printed: Option<u32>) -> CheckResult {
    let Some(printed) = printed else {
        return CheckResult::skipped("item_count", "keine Artikelanzahl gedruckt");
    };
    let n: f64 = items
        .iter()
        .filter(|i| i.item_type == ItemType::Article)
        .map(|i| match i.qty {
            Some(q) if q.fract().abs() < 1e-9 && q > 0.0 => q,
            _ => 1.0,
        })
        .sum();
    let ok = (n - printed as f64).abs() < 1e-9;
    let mut c = CheckResult::new(
        "item_count",
        if ok { Outcome::Passed } else { Outcome::Failed },
    );
    c.message = format!("{n} gezählt, {printed} gedruckt");
    c
}

/// Plausibilität: Datum nicht in der Zukunft, Beträge im sinnvollen
/// Bereich, Rabatt nicht größer als der Artikel direkt davor.
/// `today` als `JJJJ-MM-TT`; ISO-Daten lassen sich als Text vergleichen.
pub fn check_plausibility(items: &[Item], date: Option<&str>, today: Option<&str>) -> CheckResult {
    let mut problems = vec![];
    let mut bad = vec![];
    if let (Some(d), Some(t)) = (date, today) {
        if d > t {
            problems.push("Datum in der Zukunft".to_string());
        }
    }
    for (i, it) in items.iter().enumerate() {
        let a = it.amount_cents.abs();
        if a == 0 || a > 500_000 {
            bad.push(i);
            continue;
        }
        let negative_type = matches!(
            it.item_type,
            ItemType::Discount | ItemType::Coupon | ItemType::DepositReturn | ItemType::Storno
        );
        if negative_type && it.amount_cents > 0 {
            bad.push(i);
            continue;
        }
        if matches!(it.item_type, ItemType::Discount) && i > 0 {
            let prev = &items[i - 1];
            if prev.item_type == ItemType::Article && a > prev.amount_cents {
                bad.push(i);
            }
        }
    }
    if !bad.is_empty() {
        problems.push(format!("{} Position(en) unplausibel", bad.len()));
    }
    let mut c = CheckResult::new(
        "plausibility",
        if problems.is_empty() {
            Outcome::Passed
        } else {
            Outcome::Failed
        },
    );
    c.message = problems.join("; ");
    c.items = bad;
    c
}

/// Typische Ziffernverwechslungen der OCR (Konzept 3.8).
pub const DIGIT_CONFUSIONS: &[(char, char)] =
    &[('6', '8'), ('3', '8'), ('5', '6'), ('0', '8'), ('1', '7')];

/// Sucht genau eine Ziffernverwechslung in einem Positionsbetrag, die die
/// Differenz zur Summe schließt. Gibt `(Index, neuer Betrag)` nur zurück,
/// wenn es **genau eine** solche Reparatur gibt; sonst `None`.
pub fn unique_digit_repair(items: &[Item], total_cents: i64) -> Option<(usize, i64)> {
    let sum: i64 = items.iter().map(|i| i.amount_cents).sum();
    let diff = total_cents - sum;
    if diff == 0 {
        return None;
    }
    let mut found = vec![];
    for (i, it) in items.iter().enumerate() {
        let neg = it.amount_cents < 0;
        let digits: Vec<char> = it.amount_cents.abs().to_string().chars().collect();
        for (pos, d) in digits.iter().enumerate() {
            for &(a, b) in DIGIT_CONFUSIONS {
                let repl = if *d == a {
                    b
                } else if *d == b {
                    a
                } else {
                    continue;
                };
                let mut nd = digits.clone();
                nd[pos] = repl;
                let s: String = nd.into_iter().collect();
                let Ok(mut v) = s.parse::<i64>() else {
                    continue;
                };
                if neg {
                    v = -v;
                }
                if v - it.amount_cents == diff {
                    found.push((i, v));
                }
            }
        }
    }
    found.sort();
    found.dedup();
    if found.len() == 1 {
        Some(found[0])
    } else {
        None
    }
}

/// Eingaben für [`run_all`].
#[derive(Debug, Default)]
pub struct CheckInput<'a> {
    pub items: &'a [Item],
    pub total_cents: Option<i64>,
    pub tax: &'a [TaxLine],
    pub payment: Option<&'a Payment>,
    pub amount_line_ids: &'a [String],
    pub printed_item_count: Option<u32>,
    pub date: Option<&'a str>,
    pub today: Option<&'a str>,
}

/// Alle Prüfregeln in fester Reihenfolge.
pub fn run_all(input: &CheckInput) -> Vec<CheckResult> {
    let mut out = vec![check_sum(input.items, input.total_cents)];
    out.extend(check_tax_per_rate(input.items, input.tax));
    out.push(check_tax_total(input.tax, input.total_cents));
    out.push(check_tax_arithmetic(input.tax));
    out.push(check_line_math(input.items));
    out.push(check_payment(input.total_cents, input.payment));
    out.push(check_amount_column(input.items, input.amount_line_ids));
    out.push(check_item_count(input.items, input.printed_item_count));
    out.push(check_plausibility(input.items, input.date, input.today));
    out
}

/// „Grün“ nur, wenn die Summenprüfung bestanden ist und keine Prüfung
/// gescheitert ist. Ein Beleg mit gescheiterter Prüfung gilt nie als fertig.
pub fn all_green(checks: &[CheckResult]) -> bool {
    checks.iter().any(|c| c.name == "sum" && c.passed()) && !checks.iter().any(|c| c.failed())
}

/// Cent als `12,34` bzw. `-1,29`.
pub fn fmt_cents(c: i64) -> String {
    let sign = if c < 0 { "-" } else { "" };
    format!("{sign}{},{:02}", c.abs() / 100, c.abs() % 100)
}

fn fmt_rate(permille: i64) -> String {
    if permille % 10 == 0 {
        format!("{} %", permille / 10)
    } else {
        format!("{},{} %", permille / 10, permille % 10)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn item(t: ItemType, amount: i64, code: Option<&str>) -> Item {
        Item {
            item_type: t,
            name: "x".into(),
            qty: None,
            unit: None,
            unit_price_cents: None,
            amount_cents: amount,
            tax_code: code.map(String::from),
            source_line_ids: vec![],
            confidence: None,
        }
    }

    #[test]
    fn summe() {
        let items = vec![
            item(ItemType::Article, 129, None),
            item(ItemType::Article, 129, None),
        ];
        assert!(check_sum(&items, Some(258)).passed());
        let c = check_sum(&items, Some(387));
        assert!(c.failed());
        assert_eq!(c.message, "Differenz -1,29");
        assert_eq!(check_sum(&items, None).outcome, Outcome::Skipped);
        assert!(check_sum(&[], Some(100)).failed());
    }

    #[test]
    fn mwst_je_satz_zeigt_gruppe() {
        let items = vec![
            item(ItemType::Article, 100, Some("A")),
            item(ItemType::Article, 200, Some("B")),
        ];
        let tax = vec![
            TaxLine {
                code: Some("A".into()),
                rate_permille: 190,
                net_cents: None,
                tax_cents: None,
                gross_cents: 100,
            },
            TaxLine {
                code: Some("B".into()),
                rate_permille: 70,
                net_cents: None,
                tax_cents: None,
                gross_cents: 250,
            },
        ];
        let r = check_tax_per_rate(&items, &tax);
        assert!(r[0].passed());
        assert!(r[1].failed());
        assert!(r[1].message.contains("7 %"), "{}", r[1].message);
    }

    #[test]
    fn mwst_rechnerisch() {
        let ok = TaxLine {
            code: None,
            rate_permille: 190,
            net_cents: Some(1000),
            tax_cents: Some(190),
            gross_cents: 1190,
        };
        let bad = TaxLine {
            code: None,
            rate_permille: 70,
            net_cents: Some(1000),
            tax_cents: Some(90),
            gross_cents: 1090,
        };
        assert!(check_tax_arithmetic(std::slice::from_ref(&ok)).passed());
        assert!(check_tax_arithmetic(&[ok, bad]).failed());
    }

    #[test]
    fn mwst_summe() {
        let t = TaxLine {
            code: None,
            rate_permille: 190,
            net_cents: None,
            tax_cents: None,
            gross_cents: 700,
        };
        assert!(check_tax_total(std::slice::from_ref(&t), Some(700)).passed());
        assert!(check_tax_total(&[t], Some(892)).failed());
        assert_eq!(check_tax_total(&[], Some(1)).outcome, Outcome::Skipped);
    }

    #[test]
    fn zeilenrechnung() {
        let mut a = item(ItemType::Article, 258, None);
        a.qty = Some(2.0);
        a.unit_price_cents = Some(129);
        let mut w = item(ItemType::Article, 136, None);
        w.qty = Some(0.456);
        w.unit_price_cents = Some(299); // 136,344 → 136
        assert!(check_line_math(&[a.clone(), w]).passed());
        a.amount_cents = 259;
        assert!(check_line_math(&[a]).failed());
    }

    #[test]
    fn zahlung() {
        let bar = Payment {
            given_cents: Some(5000),
            change_cents: Some(2653),
            ..Default::default()
        };
        assert!(check_payment(Some(2347), Some(&bar)).passed());
        assert!(check_payment(Some(2348), Some(&bar)).failed());
        let karte = Payment {
            card_cents: Some(2347),
            ..Default::default()
        };
        assert!(check_payment(Some(2347), Some(&karte)).passed());
        assert_eq!(check_payment(Some(1), None).outcome, Outcome::Skipped);
        // Trinkgeld: Karte = Summe + Trinkgeld.
        let mit_trinkgeld = Payment {
            card_cents: Some(4680),
            tip_cents: Some(400),
            ..Default::default()
        };
        assert!(check_payment(Some(4280), Some(&mit_trinkgeld)).passed());
        // Gegenprobe: ohne Trinkgeld passt die Karte nicht zur Summe.
        let ohne = Payment {
            card_cents: Some(4680),
            ..Default::default()
        };
        assert!(check_payment(Some(4280), Some(&ohne)).failed());
    }

    #[test]
    fn betragsspalte_fehlt_und_doppelt() {
        let mut a = item(ItemType::Article, 129, None);
        a.source_line_ids = vec!["l1".into()];
        let mut b = item(ItemType::Article, 129, None);
        b.source_line_ids = vec!["l1".into()];
        let ids = vec!["l1".to_string(), "l2".to_string()];
        let c = check_amount_column(&[a.clone(), b], &ids);
        assert!(c.failed());
        assert!(c.message.contains("ohne Position"));
        assert!(c.message.contains("doppelt"));
        let mut b2 = item(ItemType::Article, 129, None);
        b2.source_line_ids = vec!["l2".into()];
        assert!(check_amount_column(&[a, b2], &ids).passed());
    }

    #[test]
    fn artikelanzahl() {
        let mut a = item(ItemType::Article, 258, None);
        a.qty = Some(2.0);
        let b = item(ItemType::Article, 100, None);
        let r = item(ItemType::Discount, -10, None);
        assert!(check_item_count(&[a, b, r], Some(3)).passed());
    }

    #[test]
    fn plausibel() {
        let a = item(ItemType::Article, 100, None);
        let r = item(ItemType::Discount, -150, None);
        assert!(check_plausibility(&[a.clone(), r], None, None).failed());
        assert!(check_plausibility(
            std::slice::from_ref(&a),
            Some("2026-12-11"),
            Some("2026-12-10")
        )
        .failed());
        assert!(check_plausibility(&[a], Some("2026-12-10"), Some("2026-12-10")).passed());
    }

    #[test]
    fn reparatur_nur_eindeutig() {
        // 1,63 statt 1,83 gelesen (6↔8), Summe 3,12.
        let items = vec![
            item(ItemType::Article, 163, None),
            item(ItemType::Article, 129, None),
        ];
        assert_eq!(unique_digit_repair(&items, 312), Some((0, 183)));
        // Mehrdeutig: zwei gleiche Beträge, beide könnten es sein.
        let items = vec![
            item(ItemType::Article, 163, None),
            item(ItemType::Article, 163, None),
        ];
        assert_eq!(unique_digit_repair(&items, 346), None);
    }

    #[test]
    fn gruen() {
        let items = vec![item(ItemType::Article, 100, None)];
        let input = CheckInput {
            items: &items,
            total_cents: Some(100),
            ..Default::default()
        };
        assert!(all_green(&run_all(&input)));
        let input = CheckInput {
            items: &items,
            total_cents: None,
            ..Default::default()
        };
        assert!(!all_green(&run_all(&input)));
    }
}
