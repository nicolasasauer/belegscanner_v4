//! Stufen 3.1 und 3.3: Bonzeilen über die Grundlinie mit Schräglage und
//! Überlappung mehrseitiger Bons.
//!
//! - Jede ML-Kit-Zeile wird mit ihrem Winkel entzerrt: Zwei Teile liegen auf
//!   derselben Bonzeile, wenn der rechte Teil auf der verlängerten Grundlinie
//!   des linken liegt (kein fester Y-Korridor).
//! - Zwei Teile, die sich waagerecht überlappen, kommen nie in dieselbe
//!   Zeile. Gleich aussehende Zeilen werden nie verschmolzen.
//! - Lange Bons haben mehrere Fotos. Die gleiche Folge von Zeilen am Ende von
//!   Seite n und am Anfang von Seite n+1 wird nur einmal gezählt.

use serde::Serialize;

use crate::ocr::{BBox, OcrDocument};
use crate::text;

/// Ein Teil einer Bonzeile (eine ML-Kit-Zeile).
#[derive(Debug, Clone, Serialize)]
pub struct Teil {
    pub id: String,
    /// Text mit normalisierten Zahlen („1, 99“ → „1,99“).
    pub text: String,
    pub bbox: BBox,
    /// Steigung der Grundlinie (tan Winkel).
    #[serde(skip)]
    steigung: f64,
    /// Höhe der Schrift ohne den Anteil der Schräglage.
    #[serde(skip)]
    hoehe: f64,
}

impl Teil {
    fn cx(&self) -> f64 {
        self.bbox.center_x()
    }
    fn cy(&self) -> f64 {
        self.bbox.center_y()
    }
    /// Senkrechter Abstand zur Grundlinie von `o`, entlang der Schräglage.
    fn abstand(&self, o: &Teil) -> f64 {
        let k = (self.steigung + o.steigung) / 2.0;
        ((self.cy() - o.cy()) - (self.cx() - o.cx()) * k).abs()
    }
    fn ueberlappt_waagerecht(&self, o: &Teil) -> bool {
        let rand = 0.25 * self.hoehe.min(o.hoehe);
        self.bbox.left < o.bbox.right - rand && o.bbox.left < self.bbox.right - rand
    }
}

/// Eine Bonzeile.
#[derive(Debug, Clone, Serialize)]
pub struct Zeile {
    pub page: u32,
    pub teile: Vec<Teil>,
}

impl Zeile {
    /// Text der Zeile, Teile von links nach rechts.
    pub fn text(&self) -> String {
        self.teile
            .iter()
            .map(|p| p.text.trim())
            .filter(|t| !t.is_empty())
            .collect::<Vec<_>>()
            .join(" ")
    }
    pub fn line_ids(&self) -> Vec<String> {
        self.teile.iter().map(|p| p.id.clone()).collect()
    }
    pub fn bbox(&self) -> BBox {
        self.teile
            .iter()
            .map(|p| p.bbox)
            .reduce(|a, b| a.union(&b))
            .unwrap_or_default()
    }
    pub fn letzter_teil(&self) -> Option<&Teil> {
        self.teile.last()
    }
    /// Schlüssel für den Vergleich zweier Zeilen (Überlappung).
    fn vergleich(&self) -> String {
        self.text()
            .to_lowercase()
            .chars()
            .filter(|c| !c.is_whitespace())
            .collect()
    }
}

/// Ergebnis der Zeilenbildung.
#[derive(Debug, Clone, Serialize)]
pub struct Zeilen {
    pub zeilen: Vec<Zeile>,
    /// Je Seite ab der zweiten: Zahl der Zeilen, die mit dem Ende der
    /// Vorseite übereinstimmen und deshalb weggelassen wurden.
    pub ueberlappung: Vec<usize>,
}

fn median(mut v: Vec<f64>) -> Option<f64> {
    if v.is_empty() {
        return None;
    }
    v.sort_by(|a, b| a.total_cmp(b));
    Some(v[v.len() / 2])
}

/// Bildet die Bonzeilen aller Seiten und entfernt Überlappungen.
pub fn bilden(doc: &OcrDocument) -> Zeilen {
    let mut seiten: Vec<Vec<Zeile>> = vec![];
    for page in &doc.pages {
        let linien: Vec<_> = page.blocks.iter().flat_map(|b| b.lines.iter()).collect();
        let global = median(linien.iter().filter_map(|l| l.angle).collect())
            .unwrap_or(0.0)
            .to_radians()
            .tan();
        let mut teile: Vec<Teil> = linien
            .iter()
            .filter(|l| !l.text.trim().is_empty())
            .map(|l| {
                let k = l.angle.map(|a| a.to_radians().tan()).unwrap_or(global);
                let h = l.bbox.height();
                Teil {
                    id: l.id.clone(),
                    text: text::normalize_numbers(&l.text),
                    bbox: l.bbox,
                    steigung: k,
                    hoehe: (h - k.abs() * l.bbox.width()).max(0.45 * h),
                }
            })
            .collect();
        // Nach der entzerrten Höhe sortieren.
        teile.sort_by(|a, b| (a.cy() - a.cx() * global).total_cmp(&(b.cy() - b.cx() * global)));
        let mut zeilen: Vec<Vec<Teil>> = vec![];
        for t in teile {
            let mut beste: Option<(usize, f64)> = None;
            // Nur die letzten Zeilen kommen in Frage (sortiert nach Höhe).
            for (i, z) in zeilen.iter().enumerate().rev().take(6) {
                if z.iter().any(|o| o.ueberlappt_waagerecht(&t)) {
                    continue;
                }
                let d = z
                    .iter()
                    .map(|o| t.abstand(o) / (0.5 * t.hoehe.min(o.hoehe)))
                    .fold(f64::INFINITY, f64::min);
                if d <= 1.0 && beste.is_none_or(|(_, bd)| d < bd) {
                    beste = Some((i, d));
                }
            }
            match beste {
                Some((i, _)) => zeilen[i].push(t),
                None => zeilen.push(vec![t]),
            }
        }
        let mut out: Vec<Zeile> = zeilen
            .into_iter()
            .map(|mut z| {
                z.sort_by(|a, b| a.bbox.left.total_cmp(&b.bbox.left));
                Zeile {
                    page: page.index,
                    teile: z,
                }
            })
            .collect();
        let hoehe = |z: &Zeile| {
            let t = &z.teile[0];
            t.cy() - t.cx() * global
        };
        out.sort_by(|a, b| hoehe(a).total_cmp(&hoehe(b)));
        seiten.push(out);
    }

    let mut zeilen: Vec<Zeile> = vec![];
    let mut ueberlappung = vec![];
    // Ganze Vorseite (vor dem Weglassen), damit auch eine kurze Seite zählt.
    let mut vorseite: Vec<Zeile> = vec![];
    for (n, seite) in seiten.into_iter().enumerate() {
        let k = if n == 0 {
            0
        } else {
            gleiche_folge(&vorseite, &seite)
        };
        if n > 0 {
            ueberlappung.push(k);
        }
        zeilen.extend(seite.iter().skip(k).cloned());
        vorseite = seite;
    }
    Zeilen {
        zeilen,
        ueberlappung,
    }
}

/// Längste Folge (mindestens 2 Zeilen), die am Ende von `vorher` und am
/// Anfang von `neu` gleich ist.
fn gleiche_folge(vorher: &[Zeile], neu: &[Zeile]) -> usize {
    let max = vorher.len().min(neu.len()).min(10);
    for k in (2..=max).rev() {
        let ende = &vorher[vorher.len() - k..];
        let gleich = ende.iter().zip(neu.iter()).all(|(a, b)| {
            let (a, b) = (a.vergleich(), b.vergleich());
            a == b || text::name_similarity(&a, &b) >= 0.9
        });
        if gleich {
            return k;
        }
    }
    0
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::ocr::*;

    fn linie(id: &str, t: &str, l: f64, top: f64, r: f64, b: f64, winkel: f64) -> OcrLine {
        OcrLine {
            id: id.into(),
            text: t.into(),
            bbox: BBox::new(l, top, r, b),
            corners: None,
            confidence: None,
            angle: Some(winkel),
            words: vec![],
        }
    }

    fn doc(seiten: Vec<Vec<OcrLine>>) -> OcrDocument {
        OcrDocument {
            schema_version: 1,
            receipt_id: "t".into(),
            source: OcrSource::default(),
            pages: seiten
                .into_iter()
                .enumerate()
                .map(|(i, lines)| OcrPage {
                    index: i as u32,
                    width: 700,
                    height: 1000,
                    image: None,
                    blocks: vec![OcrBlock {
                        id: format!("p{i}b0"),
                        bbox: BBox::default(),
                        lines,
                    }],
                })
                .collect(),
        }
    }

    #[test]
    fn schraeglage_ordnet_preise_der_richtigen_zeile_zu() {
        // −2,17°: rechts liegt alles ~17 px höher (wie K001-foto).
        let d = doc(vec![vec![
            linie("a", "MILCH 3,5% 1L", 92.0, 310.0, 262.0, 335.0, -2.17),
            linie("b", "MILCH 3,5% 1L", 93.0, 338.0, 263.0, 363.0, -2.17),
            linie("c", "1,19 B", 562.0, 295.0, 642.0, 317.0, -2.17),
            linie("d", "1,19 B", 564.0, 323.0, 643.0, 345.0, -2.17),
        ]]);
        let z = bilden(&d).zeilen;
        assert_eq!(z.len(), 2, "gleiche Zeilen bleiben getrennt");
        assert_eq!(z[0].line_ids(), vec!["a", "c"]);
        assert_eq!(z[1].line_ids(), vec!["b", "d"]);
    }

    #[test]
    fn gegenprobe_ohne_winkel_waere_falsch() {
        // Dieselben Boxen wie oben, aber ohne Winkel: Namen und Preise finden
        // nicht mehr richtig zusammen.
        let d = doc(vec![vec![
            linie("a", "MILCH 3,5% 1L", 92.0, 310.0, 262.0, 335.0, 0.0),
            linie("b", "MILCH 3,5% 1L", 93.0, 338.0, 263.0, 363.0, 0.0),
            linie("c", "1,19 B", 562.0, 295.0, 642.0, 317.0, 0.0),
            linie("d", "1,19 B", 564.0, 323.0, 643.0, 345.0, 0.0),
        ]]);
        let z = bilden(&d).zeilen;
        let paare: Vec<Vec<String>> = z.iter().map(|z| z.line_ids()).collect();
        assert_ne!(paare, vec![vec!["a", "c"], vec!["b", "d"]]);
    }

    #[test]
    fn ueberlappung_zweier_seiten_zaehlt_einmal() {
        let s =
            |p: &str, y: f64, t: &str| linie(&format!("{p}{y}"), t, 50.0, y, 300.0, y + 20.0, 0.0);
        let d = doc(vec![
            vec![
                s("a", 0.0, "KOPF"),
                s("a", 30.0, "BROT 2,49"),
                s("a", 60.0, "MILCH 1,19"),
                s("a", 90.0, "MILCH 1,19"),
            ],
            vec![
                s("b", 0.0, "MILCH 1,19"),
                s("b", 30.0, "MILCH 1,19"),
                s("b", 60.0, "EIER 2,99"),
            ],
        ]);
        let z = bilden(&d);
        assert_eq!(z.ueberlappung, vec![2]);
        let texte: Vec<String> = z.zeilen.iter().map(|z| z.text()).collect();
        assert_eq!(
            texte,
            vec!["KOPF", "BROT 2,49", "MILCH 1,19", "MILCH 1,19", "EIER 2,99"]
        );
    }

    #[test]
    fn gegenprobe_eine_gleiche_zeile_ist_keine_ueberlappung() {
        // Nur eine Zeile gleich: das kann ein zweimal gekaufter Artikel sein.
        let s =
            |p: &str, y: f64, t: &str| linie(&format!("{p}{y}"), t, 50.0, y, 300.0, y + 20.0, 0.0);
        let d = doc(vec![
            vec![s("a", 0.0, "BROT 2,49"), s("a", 30.0, "MILCH 1,19")],
            vec![s("b", 0.0, "MILCH 1,19"), s("b", 30.0, "EIER 2,99")],
        ]);
        let z = bilden(&d);
        assert_eq!(z.ueberlappung, vec![0]);
        assert_eq!(z.zeilen.len(), 4);
    }
}
