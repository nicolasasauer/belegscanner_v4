//! Bekannte Handelsketten im Kopf eines Bons erkennen, auch wenn die OCR
//! das Logo verstümmelt („LŽDL“, „SPARO“, „REWEW“) oder über dem Namen eine
//! Statusleiste steht (eBon-Screenshot).
//!
//! Abgleich je Wort: gleich, oder bei Namen ab 4 Buchstaben ein
//! abweichender Buchstabe (Levenshtein ≤ 1). Kurze Namen („dm“, „JET“)
//! nur exakt. Wörter, die auf Bons auch sonst vorkommen („Total“, „Real“,
//! „Star“, „Hit“), stehen bewusst nicht in der Liste.

/// (Schlüssel in Kleinbuchstaben, Anzeigename). Längere zuerst, damit
/// „eurospar“ vor „spar“ geprüft wird.
const KETTEN: &[(&str, &str)] = &[
    ("totalenergies", "TotalEnergies"),
    ("mediamarkt", "MediaMarkt"),
    ("marktkauf", "Marktkauf"),
    ("kaufland", "Kaufland"),
    ("rossmann", "Rossmann"),
    ("alnatura", "Alnatura"),
    ("eurospar", "EUROSPAR"),
    ("hornbach", "Hornbach"),
    ("bauhaus", "Bauhaus"),
    ("hagebau", "hagebau"),
    ("mueller", "Müller"),
    ("globus", "Globus"),
    ("famila", "famila"),
    ("saturn", "Saturn"),
    ("budni", "Budni"),
    ("edeka", "EDEKA"),
    ("netto", "Netto"),
    ("penny", "Penny"),
    ("norma", "Norma"),
    ("tegut", "tegut"),
    ("denns", "denn's"),
    ("shell", "Shell"),
    ("lidl", "Lidl"),
    ("aldi", "Aldi"),
    ("rewe", "REWE"),
    ("spar", "SPAR"),
    ("aral", "Aral"),
    ("esso", "Esso"),
    ("ikea", "IKEA"),
    ("toom", "toom"),
    ("obi", "OBI"),
    ("jet", "JET"),
    ("dm", "dm"),
];

fn woerter(zeile: &str) -> Vec<String> {
    zeile
        .to_lowercase()
        .replace('ä', "ae")
        .replace('ö', "oe")
        .replace('ü', "ue")
        .replace('\'', "")
        .split(|c: char| !c.is_alphabetic())
        .filter(|w| !w.is_empty())
        .map(str::to_string)
        .collect()
}

fn levenshtein(a: &[char], b: &[char]) -> usize {
    let mut prev: Vec<usize> = (0..=b.len()).collect();
    let mut cur = vec![0; b.len() + 1];
    for i in 1..=a.len() {
        cur[0] = i;
        for j in 1..=b.len() {
            let kosten = usize::from(a[i - 1] != b[j - 1]);
            cur[j] = (prev[j] + 1).min(cur[j - 1] + 1).min(prev[j - 1] + kosten);
        }
        std::mem::swap(&mut prev, &mut cur);
    }
    prev[b.len()]
}

/// Zeichen, die die OCR oft untereinander verwechselt (i/l und Verwandte).
const I_L: &str = "ilžíìîïĺľłj|1!";

fn passt(wort: &str, schluessel: &str) -> bool {
    if wort == schluessel {
        return true;
    }
    let (w, s): (Vec<char>, Vec<char>) = (wort.chars().collect(), schluessel.chars().collect());
    if s.len() >= 5 {
        return w.len() >= 5 && levenshtein(&w, &s) <= 1;
    }
    if s.len() < 4 {
        return false;
    }
    // Vier Buchstaben: ein angehängter Buchstabe („SPARO“, „REWEW“) oder
    // genau eine i/l-Verwechslung („LŽDL“, „LIDI“).
    if w.len() == s.len() + 1 && w.starts_with(s.as_slice()) {
        return true;
    }
    w.len() == s.len() && {
        let diff: Vec<(char, char)> = w
            .iter()
            .zip(&s)
            .filter(|(a, b)| a != b)
            .map(|(a, b)| (*a, *b))
            .collect();
        diff.len() == 1 && I_L.contains(diff[0].0) && I_L.contains(diff[0].1)
    }
}

/// Erste bekannte Kette in den Kopfzeilen (in Lesereihenfolge).
pub fn erkenne_kette<'a>(zeilen: impl IntoIterator<Item = &'a str>) -> Option<&'static str> {
    for z in zeilen {
        let w = woerter(z);
        for (schluessel, name) in KETTEN {
            if w.iter().any(|x| passt(x, schluessel)) {
                return Some(name);
            }
        }
    }
    None
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn verstuemmelte_logos_und_statusleiste() {
        assert_eq!(
            erkenne_kette(["LŽDL", "Lidi Dienstleistung GmbH"]),
            Some("Lidl")
        );
        assert_eq!(erkenne_kette(["SPARO", "EUROSPAR Innsbruck"]), Some("SPAR"));
        assert_eq!(erkenne_kette(["EUROSPAR Innsbruck"]), Some("EUROSPAR"));
        assert_eq!(
            erkenne_kette([
                "12:06 Qi72 %",
                "t Mein eBon",
                "REWEW",
                "Dein digitaler Kassenbon"
            ]),
            Some("REWE")
        );
        assert_eq!(erkenne_kette(["dm-drogerie markt"]), Some("dm"));
        assert_eq!(erkenne_kette(["Müller Drogerie"]), Some("Müller"));
    }

    #[test]
    fn gegenproben_keine_kette() {
        // Künstliche Märkte, Wörter mit ähnlichen Buchstaben, kurze Namen
        // nur exakt.
        assert_eq!(
            erkenne_kette(["FRISCHMARKT LINDENHOF", "Lindenallee 12"]),
            None
        );
        assert_eq!(erkenne_kette(["Bäckerei Korn", "Sparkasse"]), None);
        assert_eq!(erkenne_kette(["Gasthaus Zum Goldenen Hirschen"]), None);
        assert_eq!(erkenne_kette(["DMX Shop"]), None);
        assert_eq!(erkenne_kette(["Spaß Markt"]), None);
    }
}
