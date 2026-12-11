//! Text- und Zahlenhilfen: Normalisierung typischer OCR-Lesefehler in
//! Zahlenkontexten, Beträge, Datum und Uhrzeit.
//!
//! Die Regeln stammen aus dem Belegleser in auto-kosten-tracker
//! (`receipt_parser.dart`): Leerzeichen nach dem Dezimalkomma, O → 0,
//! Datum mit Leerzeichen hinter dem Trennzeichen.

use std::sync::OnceLock;

use regex::Regex;

fn re(cell: &'static OnceLock<Regex>, pattern: &str) -> &'static Regex {
    cell.get_or_init(|| Regex::new(pattern).expect("gültiger Ausdruck"))
}

/// Normalisiert Zahlen in einer Zeile, ohne Wörter anzufassen:
/// - „45, 03“ → „45,03“ (nur bei 2 oder 3 Ziffern danach, damit
///   „Str. 3, 56412“ getrennt bleibt)
/// - O/o zwischen oder neben Ziffern und Trennzeichen → 0
/// - „1 ,29“ → „1,29“
pub fn normalize_numbers(line: &str) -> String {
    static SPACE_AFTER: OnceLock<Regex> = OnceLock::new();
    static SPACE_BEFORE: OnceLock<Regex> = OnceLock::new();
    let mut s = line.to_string();
    // O → 0 in Zahlen. Der regex-Crate kennt kein Lookbehind, darum von Hand.
    let chars: Vec<char> = s.chars().collect();
    let mut out = String::with_capacity(s.len());
    for (i, &c) in chars.iter().enumerate() {
        let prev = if i > 0 { chars[i - 1] } else { ' ' };
        let next = chars.get(i + 1).copied().unwrap_or(' ');
        let next2 = chars.get(i + 2).copied().unwrap_or(' ');
        let is_o = c == 'O' || c == 'o';
        let numeric_ctx = (prev.is_ascii_digit() && next.is_ascii_digit())
            || (prev == ',' || prev == '.') && (next.is_ascii_digit() || !next.is_alphabetic())
            || ((next == ',' || next == '.') && next2.is_ascii_digit() && !prev.is_alphabetic());
        if is_o && numeric_ctx {
            out.push('0');
        } else {
            out.push(c);
        }
    }
    s = out;
    let space_after = re(&SPACE_AFTER, r"(\d),\s(\d{2,3})([^\d.,]|$)");
    // Zweimal, weil sich Treffer das abschließende Zeichen teilen können.
    for _ in 0..2 {
        s = space_after.replace_all(&s, "$1,$2$3").into_owned();
    }
    let space_before = re(&SPACE_BEFORE, r"(\d)\s,(\d{2})([^\d]|$)");
    s = space_before.replace_all(&s, "$1,$2$3").into_owned();
    s
}

/// Ein Betrag am Ende einer Zeile, mit optionalem Minus (vorn oder hinten,
/// „1,50-“), Währung und Steuerkennzeichen („71,77A“, „1,29 A“, „2,50 *“).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct TrailingAmount {
    pub cents: i64,
    pub tax_code: Option<String>,
    /// Byte-Position in der Zeile, an der der Betrag beginnt.
    pub start: usize,
}

/// Sucht einen Betrag mit genau zwei Nachkommastellen am Zeilenende.
pub fn trailing_amount(line: &str) -> Option<TrailingAmount> {
    static RE: OnceLock<Regex> = OnceLock::new();
    let r = re(
        &RE,
        r"(?:^|\s)(-\s?)?(?:EUR\s?|€\s?)?(\d{1,5})[.,](\d{2})(?:\s?(?:EUR|€))?(\s?-)?(?:\s?([A-D]|[1-3]|\*))?\s*$",
    );
    let caps = r.captures(line.trim_end())?;
    let euros: i64 = caps.get(2)?.as_str().parse().ok()?;
    let cents: i64 = caps.get(3)?.as_str().parse().ok()?;
    let neg = caps.get(1).is_some() || caps.get(4).is_some();
    let v = euros * 100 + cents;
    let m = caps.get(0)?;
    let start = if m.as_str().starts_with(char::is_whitespace) {
        m.start() + 1
    } else {
        m.start()
    };
    Some(TrailingAmount {
        cents: if neg { -v } else { v },
        tax_code: caps.get(5).map(|c| c.as_str().to_string()),
        start,
    })
}

/// Alle Beträge mit zwei Nachkommastellen in einer Zeile, in Cent.
pub fn all_amounts(line: &str) -> Vec<i64> {
    static RE: OnceLock<Regex> = OnceLock::new();
    let r = re(&RE, r"(-?)(\d{1,5})[.,](\d{2})(-?)(?:[^\d]|$)");
    r.captures_iter(line)
        .filter_map(|c| {
            let e: i64 = c.get(2)?.as_str().parse().ok()?;
            let ct: i64 = c.get(3)?.as_str().parse().ok()?;
            let neg = !c.get(1)?.as_str().is_empty() || !c.get(4)?.as_str().is_empty();
            let v = e * 100 + ct;
            Some(if neg { -v } else { v })
        })
        .collect()
}

/// Mengenangabe „2 x 1,29“, „2 Stk x 0,99“, „3 * 0,25“,
/// „0,456 kg x 2,99 EUR/kg“. Liefert (Menge, Einzelpreis in Cent, kg?).
pub fn quantity_detail(line: &str) -> Option<(f64, i64, bool)> {
    static RE: OnceLock<Regex> = OnceLock::new();
    let r = re(
        &RE,
        r"(?i)(\d{1,4}(?:[.,]\d{1,3})?)\s*(stk|st|kg)?\.?\s*[x×\*]\s*(?:EUR\s?|€\s?)?(\d{1,5})[.,](\d{2,3})",
    );
    let c = r.captures(line)?;
    let q: f64 = c.get(1)?.as_str().replace(',', ".").parse().ok()?;
    let kg = c
        .get(2)
        .map(|u| u.as_str().eq_ignore_ascii_case("kg"))
        .unwrap_or(false)
        || line.to_lowercase().contains("/kg");
    let e: i64 = c.get(3)?.as_str().parse().ok()?;
    let frac = c.get(4)?.as_str();
    // Drei Nachkommastellen (Zehntelcent) auf Cent runden.
    let ct: f64 = format!("0.{frac}").parse().ok()?;
    let price = e * 100 + (ct * 100.0).round() as i64;
    if q <= 0.0 {
        return None;
    }
    Some((q, price, kg))
}

/// Literzeile beim Tanken: „41,37 l * 1,759 EUR/l“ (auch mit „1“ statt „l“,
/// wie die OCR es oft liest). Liefert (Liter, Preis je Liter in Euro) und
/// den Text ohne die Literangabe. Der Literpreis hat drei Nachkommastellen,
/// deshalb in Euro und nicht in ganzen Cent.
pub fn liter_detail(line: &str) -> Option<(f64, f64, String)> {
    static RE: OnceLock<Regex> = OnceLock::new();
    let r = re(
        &RE,
        r"(?i)(\d{1,3}[.,]\d{2,3})\s*(?:l|ltr|liter|1)\s*[x×\*]\s*(?:EUR\s?|€\s?)?(\d{1,2}[.,]\d{3})\s*(?:EUR|€)?\s*(?:/\s*(?:l|1|ltr|liter))?",
    );
    let c = r.captures(line)?;
    let q: f64 = c.get(1)?.as_str().replace(',', ".").parse().ok()?;
    let p: f64 = c.get(2)?.as_str().replace(',', ".").parse().ok()?;
    let rest = r
        .replace(line, "")
        .split_whitespace()
        .collect::<Vec<_>>()
        .join(" ");
    (q > 0.0 && p > 0.0).then_some((q, p, rest))
}

/// Laufende Positionsnummer am Zeilenanfang („3. BUTTER“, „12) MILCH“)
/// entfernen. „0.5L“ oder „1,5L“ bleiben (kein Leerzeichen danach).
pub fn ohne_positionsnummer(name: &str) -> String {
    static RE: OnceLock<Regex> = OnceLock::new();
    let r = re(&RE, r"^\d{1,3}[.)]\s+");
    r.replace(name.trim(), "").to_string()
}

/// Mengenpräfix wie in der Gastronomie: „2x BIER“, „1 x SCHNITZEL“.
/// Liefert (Menge, Rest des Namens).
pub fn mengen_praefix(name: &str) -> Option<(f64, String)> {
    static RE: OnceLock<Regex> = OnceLock::new();
    let r = re(&RE, r"^(\d{1,2})\s?[xX×]\s+(\S.*)$");
    let c = r.captures(name.trim())?;
    let q: f64 = c.get(1)?.as_str().parse().ok()?;
    (q >= 1.0).then(|| (q, c.get(2).unwrap().as_str().to_string()))
}

/// Datum `TT.MM.JJJJ` / `TT.MM.JJ` (auch mit Leerzeichen nach dem Punkt).
/// Liefert `JJJJ-MM-TT`.
pub fn find_date(line: &str) -> Option<String> {
    static RE: OnceLock<Regex> = OnceLock::new();
    let r = re(
        &RE,
        r"(?:^|[^\d])(\d{1,2})[./-] ?(\d{1,2})[./-] ?(\d{4}|\d{2})(?:[^\d]|$)",
    );
    for c in r.captures_iter(line) {
        let d: u32 = c[1].parse().ok()?;
        let m: u32 = c[2].parse().ok()?;
        let mut y: u32 = c[3].parse().ok()?;
        if y < 100 {
            y += 2000;
        }
        if (1..=12).contains(&m) && (1..=31).contains(&d) && (2000..=2099).contains(&y) {
            return Some(format!("{y:04}-{m:02}-{d:02}"));
        }
    }
    None
}

/// Uhrzeit `HH:MM` (auch „08: 13“, aber nicht „Pos 1: 38,37“).
pub fn find_time(line: &str) -> Option<String> {
    static RE: OnceLock<Regex> = OnceLock::new();
    let r = re(&RE, r"(?:^|[^\d])(\d{1,2}):( ?)(\d{2})(?::\d{2})?([^\d]|$)");
    for c in r.captures_iter(line) {
        let after = c.get(4).map(|m| m.as_str()).unwrap_or("");
        if !c[2].is_empty() && (after == "," || after == ".") {
            continue;
        }
        let h: u32 = c[1].parse().ok()?;
        let m: u32 = c[3].parse().ok()?;
        if h < 24 && m < 60 {
            return Some(format!("{h:02}:{m:02}"));
        }
    }
    None
}

/// Kleinbuchstaben, Leerzeichen zusammengefasst, für Namensvergleiche.
pub fn normalize_name(s: &str) -> String {
    s.to_lowercase()
        .chars()
        .map(|c| {
            if c.is_alphanumeric() || c == '%' || c == ',' || c == '.' {
                c
            } else {
                ' '
            }
        })
        .collect::<String>()
        .split_whitespace()
        .collect::<Vec<_>>()
        .join(" ")
}

/// Ähnlichkeit zweier Namen 0…1 (normalisierte Levenshtein-Distanz).
pub fn name_similarity(a: &str, b: &str) -> f64 {
    let a: Vec<char> = normalize_name(a).chars().collect();
    let b: Vec<char> = normalize_name(b).chars().collect();
    if a.is_empty() && b.is_empty() {
        return 1.0;
    }
    let n = a.len().max(b.len());
    1.0 - levenshtein(&a, &b) as f64 / n as f64
}

fn levenshtein(a: &[char], b: &[char]) -> usize {
    let mut prev: Vec<usize> = (0..=b.len()).collect();
    let mut cur = vec![0; b.len() + 1];
    for i in 1..=a.len() {
        cur[0] = i;
        for j in 1..=b.len() {
            let cost = usize::from(a[i - 1] != b[j - 1]);
            cur[j] = (prev[j] + 1).min(cur[j - 1] + 1).min(prev[j - 1] + cost);
        }
        std::mem::swap(&mut prev, &mut cur);
    }
    prev[b.len()]
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn literzeile_positionsnummer_mengenpraefix() {
        let (q, p, rest) = liter_detail("41,37 1 * 1,759 EUR/1").unwrap();
        assert_eq!((q, p, rest.as_str()), (41.37, 1.759, ""));
        assert_eq!(liter_detail("45,50 l x 1,629 EUR/l").unwrap().0, 45.5);
        // Gegenprobe: Mengenzeilen mit Cent-Preis sind keine Literzeilen.
        assert!(liter_detail("2 x 1,29").is_none());
        assert!(liter_detail("1,076 kg x 1,19 EUR/kg").is_none());
        assert_eq!(ohne_positionsnummer("3. BUTTER 250G"), "BUTTER 250G");
        assert_eq!(ohne_positionsnummer("0.5L COLA"), "0.5L COLA");
        assert_eq!(ohne_positionsnummer("1,5L WASSER"), "1,5L WASSER");
        assert_eq!(
            mengen_praefix("2x BIER VOM FASS"),
            Some((2.0, "BIER VOM FASS".to_string()))
        );
        assert_eq!(mengen_praefix("1 x SCHNITZEL").unwrap().0, 1.0);
        assert!(mengen_praefix("X-TRA BROT").is_none());
        assert!(mengen_praefix("100X TEEBEUTEL").is_none());
    }

    #[test]
    fn normalisierung() {
        assert_eq!(normalize_numbers("SUMME 45, 03"), "SUMME 45,03");
        assert_eq!(normalize_numbers("Str. 3, 56412 Ort"), "Str. 3, 56412 Ort");
        assert_eq!(normalize_numbers("BROT 1,O9 A"), "BROT 1,09 A");
        assert_eq!(normalize_numbers("BROT O,99"), "BROT 0,99");
        assert_eq!(normalize_numbers("Obst 1 ,29"), "Obst 1,29");
        assert_eq!(normalize_numbers("BIO OBST"), "BIO OBST");
    }

    #[test]
    fn betrag_am_ende() {
        let a = trailing_amount("MILCH 3,5% 1,19 A").unwrap();
        assert_eq!((a.cents, a.tax_code.as_deref()), (119, Some("A")));
        assert_eq!(&"MILCH 3,5% 1,19 A"[..a.start], "MILCH 3,5% ");
        assert_eq!(trailing_amount("Rabatt 1,50-").unwrap().cents, -150);
        assert_eq!(trailing_amount("Leergut -0,75 B").unwrap().cents, -75);
        assert_eq!(trailing_amount("SUMME EUR 71,77").unwrap().cents, 7177);
        assert_eq!(
            trailing_amount("BROT 71,77A").unwrap().tax_code.as_deref(),
            Some("A")
        );
        assert!(trailing_amount("Milch 1,5L").is_none());
        assert!(trailing_amount("2 x").is_none());
    }

    #[test]
    fn mengen() {
        assert_eq!(quantity_detail("2 x 1,29"), Some((2.0, 129, false)));
        assert_eq!(quantity_detail("2 Stk x 0,99"), Some((2.0, 99, false)));
        assert_eq!(
            quantity_detail("0,456 kg x 2,99 EUR/kg"),
            Some((0.456, 299, true))
        );
        assert_eq!(quantity_detail("3 * 0,25"), Some((3.0, 25, false)));
        assert_eq!(quantity_detail("MILCH 1,19"), None);
    }

    #[test]
    fn datum_und_zeit() {
        assert_eq!(find_date("03.11.2026 14:12").as_deref(), Some("2026-11-03"));
        assert_eq!(find_date("17.11. 2026").as_deref(), Some("2026-11-17"));
        assert_eq!(find_date("Datum: 1.2.26").as_deref(), Some("2026-02-01"));
        assert_eq!(find_time("03.11.2026 08: 13").as_deref(), Some("08:13"));
        assert_eq!(find_time("Pos 1: 38,37"), None);
    }

    #[test]
    fn namen() {
        assert!(name_similarity("MILCH 3,5%", "Milch 3,5%") > 0.99);
        assert!(name_similarity("BUTTER", "BUTTFR") >= 0.8);
        assert!(name_similarity("BUTTER", "KÄSE") < 0.5);
        assert_eq!(all_amounts("A 19% 10,08 1,92 12,00"), vec![1008, 192, 1200]);
    }
}
