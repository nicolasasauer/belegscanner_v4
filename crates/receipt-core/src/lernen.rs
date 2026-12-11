//! Lernen aus Korrekturen (Konzept 3.9): Artikel-Wörterbuch und
//! Händler-Vorlage.
//!
//! Alles ist lokal und reine Datenstruktur ([`Wissen`], als JSON
//! speicherbar). Die App lernt aus jeder bestätigten Korrektur
//! ([`Wissen::lerne`]) und wendet das Wissen bei der Erkennung an
//! ([`erkenne_mit_wissen`]). `bench measure --lernen` simuliert das auf den
//! Testbons, damit der Nutzen messbar ist.
//!
//! - **Wörterbuch** je Kette: OCR-Rohname → bereinigter Name. Unbekannte
//!   Namen werden nur umbenannt, wenn genau ein bekannter Name passt: gleich
//!   nach Normalisierung, ähnlich ≥ 0,85, oder eine einzelne typische
//!   OCR-Verwechslung („FIS“ ↔ „EIS“). Umbenannte Positionen bleiben
//!   mindestens „prüfen“.
//! - **Vorlage** je Kette: Zeilen, die der Nutzer als „kein Artikel“
//!   markiert hat, und die Richtung der Mengenzeilen. Sie gibt Ausgangswerte
//!   vor, keine harten Regeln, und wirkt erst ab [`VORLAGE_AB`] bestätigten
//!   Bons.

use serde::{Deserialize, Serialize};

use crate::checks::{self, CheckInput};
use crate::engine::{Engine, EngineContext};
use crate::ocr::OcrDocument;
use crate::receipt::{Confidence, Item, ReceiptResult, Status};
use crate::text;

/// Ab so vielen bestätigten Bons einer Kette wirkt ihre Vorlage.
pub const VORLAGE_AB: u32 = 3;

/// Mindestähnlichkeit für ein unscharfes Wörterbuch-Treffer.
pub const AEHNLICH_AB: f64 = 0.85;

/// Typische Buchstaben-Verwechslungen der OCR (ergänzt die Ziffern in
/// [`checks::DIGIT_CONFUSIONS`]).
pub const BUCHSTABEN_VERWECHSLUNGEN: &[(char, char)] = &[
    ('e', 'f'),
    ('i', 'l'),
    ('i', '1'),
    ('l', '1'),
    ('o', '0'),
    ('u', 'v'),
    ('c', 'e'),
    ('s', '5'),
    ('b', '8'),
];

/// Ein Eintrag des Artikel-Wörterbuchs.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct WortEintrag {
    pub kette: String,
    /// Normalisierter Rohname (wie ihn die Erkennung liefert).
    pub roh: String,
    /// Bereinigter Name (wie der Nutzer ihn bestätigt hat).
    pub name: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub kategorie: Option<String>,
    pub treffer: u32,
}

/// Händler-Vorlage einer Kette.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
pub struct Vorlage {
    pub kette: String,
    /// Zahl der bestätigten Bons.
    pub bestaetigt: u32,
    /// Normalisierte Zeilentexte, die kein Artikel sind.
    #[serde(default)]
    pub kein_artikel: Vec<String>,
    /// Stimmen für Mengenzeilen über (+) oder unter (−) dem Artikel.
    #[serde(default)]
    pub menge_oben: i32,
}

impl Vorlage {
    pub fn aktiv(&self) -> bool {
        self.bestaetigt >= VORLAGE_AB
    }
}

/// Gelerntes Wissen: Wörterbuch und Vorlagen.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
pub struct Wissen {
    #[serde(default)]
    pub woerterbuch: Vec<WortEintrag>,
    #[serde(default)]
    pub vorlagen: Vec<Vorlage>,
}

/// Eine Änderung durch das Wörterbuch (für die Anzeige und Diagnose).
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Umbenennung {
    pub position: usize,
    pub alt: String,
    pub neu: String,
    /// `gleich`, `aehnlich` oder `verwechslung`.
    pub art: String,
}

/// Schlüssel einer Kette aus dem Marktnamen: die ersten zwei Wörter,
/// normalisiert („FRISCHMARKT LINDENHOF“ → „frischmarkt lindenhof“).
pub fn kette(markt: &str) -> String {
    text::normalize_name(markt)
        .split_whitespace()
        .take(2)
        .collect::<Vec<_>>()
        .join(" ")
}

/// Unterscheiden sich `a` und `b` in genau einem Zeichen, und ist das eine
/// typische OCR-Verwechslung?
fn eine_verwechslung(a: &str, b: &str) -> bool {
    let a: Vec<char> = a.chars().collect();
    let b: Vec<char> = b.chars().collect();
    if a.len() != b.len() {
        return false;
    }
    let diff: Vec<(char, char)> = a
        .iter()
        .zip(&b)
        .filter(|(x, y)| x != y)
        .map(|(x, y)| (*x, *y))
        .collect();
    if diff.len() != 1 {
        return false;
    }
    let (x, y) = diff[0];
    BUCHSTABEN_VERWECHSLUNGEN
        .iter()
        .chain(checks::DIGIT_CONFUSIONS)
        .any(|&(p, q)| (x == p && y == q) || (x == q && y == p))
}

/// Ziffernfolgen eines Namens („MILCH 1,5% 1L“ → [„1“, „5“, „1“]).
/// Unscharfe Treffer dürfen sie nie ändern: „1,5 %“ und „3,5 %“ sind
/// verschiedene Produkte, keine Lesefehler.
fn zahlen(s: &str) -> Vec<String> {
    s.split(|c: char| !c.is_ascii_digit())
        .filter(|t| !t.is_empty())
        .map(str::to_string)
        .collect()
}

impl Wissen {
    pub fn vorlage(&self, kette: &str) -> Option<&Vorlage> {
        self.vorlagen.iter().find(|v| v.kette == kette)
    }

    fn vorlage_mut(&mut self, kette: &str) -> &mut Vorlage {
        if let Some(i) = self.vorlagen.iter().position(|v| v.kette == kette) {
            return &mut self.vorlagen[i];
        }
        self.vorlagen.push(Vorlage {
            kette: kette.to_string(),
            ..Default::default()
        });
        self.vorlagen.last_mut().unwrap()
    }

    /// Bereinigter Name für `roh` in der Kette, mit Art des Treffers.
    pub fn nachschlagen(&self, kette: &str, roh: &str) -> Option<(String, &'static str)> {
        let roh = text::normalize_name(roh);
        if roh.is_empty() {
            return None;
        }
        let eintraege: Vec<&WortEintrag> = self
            .woerterbuch
            .iter()
            .filter(|e| e.kette == kette)
            .collect();
        if let Some(e) = eintraege
            .iter()
            .filter(|e| e.roh == roh)
            .max_by_key(|e| e.treffer)
        {
            return Some((e.name.clone(), "gleich"));
        }
        // Bekannte bereinigte Namen dieser Kette, je einmal.
        let roh_zahlen = zahlen(&roh);
        let mut namen: Vec<&str> = eintraege
            .iter()
            .map(|e| e.name.as_str())
            .filter(|n| zahlen(&text::normalize_name(n)) == roh_zahlen)
            .collect();
        namen.sort();
        namen.dedup();
        let verwechslung: Vec<&str> = namen
            .iter()
            .copied()
            .filter(|n| eine_verwechslung(&text::normalize_name(n), &roh))
            .collect();
        if verwechslung.len() == 1 {
            return Some((verwechslung[0].to_string(), "verwechslung"));
        }
        let mut aehnlich: Vec<(f64, &str)> = namen
            .iter()
            .map(|n| (text::name_similarity(n, &roh), *n))
            .filter(|(s, _)| *s >= AEHNLICH_AB)
            .collect();
        aehnlich.sort_by(|a, b| b.0.total_cmp(&a.0));
        match aehnlich.as_slice() {
            [(_, n)] => Some((n.to_string(), "aehnlich")),
            [(a, n), (b, _), ..] if a - b >= 0.1 => Some((n.to_string(), "aehnlich")),
            _ => None,
        }
    }

    /// Wendet das Wörterbuch auf ein Ergebnis an. Umbenannte Positionen sind
    /// höchstens „prüfen“; eine Position, die nur wegen eines unsicheren
    /// Namens unsicher war, wird durch einen eindeutigen Treffer „prüfen“.
    pub fn wende_an(&self, ergebnis: &mut ReceiptResult) -> Vec<Umbenennung> {
        let Some(markt) = ergebnis.store.name.clone().or(ergebnis.store.chain.clone()) else {
            return vec![];
        };
        let k = kette(&markt);
        let in_gescheiterter: Vec<usize> = ergebnis
            .checks
            .iter()
            .filter(|c| c.failed())
            .flat_map(|c| c.items.iter().copied())
            .collect();
        let mut out = vec![];
        for (i, it) in ergebnis.items.iter_mut().enumerate() {
            let Some((neu, art)) = self.nachschlagen(&k, &it.name) else {
                continue;
            };
            if neu != it.name {
                out.push(Umbenennung {
                    position: i,
                    alt: it.name.clone(),
                    neu: neu.clone(),
                    art: art.to_string(),
                });
                it.name = neu;
                if !in_gescheiterter.contains(&i) {
                    it.confidence = Some(Confidence::Pruefen);
                }
            }
        }
        ergebnis.status = status(ergebnis);
        out
    }

    /// Lernt aus einem bestätigten Beleg: `erkannt` ist, was die Erkennung
    /// lieferte, `bestaetigt`, was der Nutzer gespeichert hat. Paare über die
    /// Quellzeilen (Identität der Position). Positionen ohne Gegenstück in
    /// `bestaetigt` waren „kein Artikel“.
    pub fn lerne(&mut self, markt: &str, erkannt: &[Item], bestaetigt: &[Item]) {
        let k = kette(markt);
        if k.is_empty() {
            return;
        }
        for b in bestaetigt {
            let quelle = erkannt.iter().find(|e| {
                e.source_line_ids
                    .iter()
                    .any(|id| b.source_line_ids.contains(id))
            });
            let roh = quelle.map_or(b.name.as_str(), |e| e.name.as_str());
            self.merke(&k, roh, &b.name);
            if quelle.is_some_and(|e| e.name != b.name) {
                // Auch den bestätigten Namen selbst kennen.
                self.merke(&k, &b.name, &b.name);
            }
        }
        let kein: Vec<String> = erkannt
            .iter()
            .filter(|e| {
                !bestaetigt.iter().any(|b| {
                    b.source_line_ids
                        .iter()
                        .any(|id| e.source_line_ids.contains(id))
                })
            })
            .map(|e| text::normalize_name(&e.name))
            .filter(|n| !n.is_empty())
            .collect();
        let v = self.vorlage_mut(&k);
        v.bestaetigt += 1;
        for n in kein {
            if !v.kein_artikel.contains(&n) {
                v.kein_artikel.push(n);
            }
        }
    }

    /// Lernt die Richtung der Mengenzeilen aus einem bestätigten Beleg
    /// (+1: über dem Artikel, −1: darunter).
    pub fn lerne_mengenrichtung(&mut self, markt: &str, stimme: i32) {
        let k = kette(markt);
        if !k.is_empty() {
            self.vorlage_mut(&k).menge_oben += stimme.signum();
        }
    }

    fn merke(&mut self, kette: &str, roh: &str, name: &str) {
        let roh = text::normalize_name(roh);
        if roh.is_empty() || name.trim().is_empty() {
            return;
        }
        if let Some(e) = self
            .woerterbuch
            .iter_mut()
            .find(|e| e.kette == kette && e.roh == roh && e.name == name)
        {
            e.treffer += 1;
        } else {
            self.woerterbuch.push(WortEintrag {
                kette: kette.to_string(),
                roh,
                name: name.to_string(),
                kategorie: None,
                treffer: 1,
            });
        }
    }
}

/// Status nach den Regeln der Pipeline: grün nur, wenn alle Prüfungen grün
/// sind und keine Position unsicher ist.
pub fn status(r: &ReceiptResult) -> Status {
    if r.items.is_empty() && r.total_cents.is_none() {
        Status::Failed
    } else if checks::all_green(&r.checks)
        && !r
            .items
            .iter()
            .any(|i| i.confidence == Some(Confidence::Unsicher))
    {
        Status::Ok
    } else {
        Status::NeedsReview
    }
}

/// Prüft ein (vom Nutzer geändertes) Ergebnis neu: alle Prüfregeln, Status.
/// Die Betragsspalte vergleicht mit den Quellzeilen der Positionen selbst,
/// weil nach einer Korrektur nur noch sie maßgeblich sind.
pub fn pruefe_neu(r: &mut ReceiptResult, today: Option<&str>) {
    let ids: Vec<String> = r
        .items
        .iter()
        .filter_map(|i| i.source_line_ids.last().cloned())
        .collect();
    r.checks = checks::run_all(&CheckInput {
        items: &r.items,
        total_cents: r.total_cents,
        tax: &r.tax,
        payment: r.payment.as_ref(),
        amount_line_ids: &ids,
        printed_item_count: None,
        date: r.date.as_deref(),
        today,
    });
    r.status = status(r);
}

/// Erkennung mit Wissen: erst ohne Vorlage erkennen (um die Kette zu
/// finden), dann mit der Vorlage der Kette, wenn sie aktiv ist, zuletzt das
/// Wörterbuch anwenden. Die Umbenennungen stehen in `debug.woerterbuch`.
pub fn erkenne_mit_wissen(
    engine: &dyn Engine,
    ocr: &OcrDocument,
    ctx: &EngineContext,
    wissen: &Wissen,
) -> ReceiptResult {
    let mut r = engine.recognize(ocr, ctx);
    let k = r.store.name.as_deref().map(kette).unwrap_or_default();
    if let Some(v) = wissen.vorlage(&k).filter(|v| v.aktiv()) {
        let mit = EngineContext {
            vorlage: Some(v.clone()),
            ..ctx.clone()
        };
        r = engine.recognize(ocr, &mit);
    }
    let umbenannt = wissen.wende_an(&mut r);
    if !umbenannt.is_empty() {
        if let Some(serde_json::Value::Object(d)) = r.debug.as_mut() {
            d.insert(
                "woerterbuch".into(),
                serde_json::to_value(&umbenannt).unwrap_or_default(),
            );
        } else {
            r.debug = Some(serde_json::json!({ "woerterbuch": umbenannt }));
        }
    }
    r
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::receipt::ItemType;

    fn it(name: &str, ids: &[&str]) -> Item {
        Item {
            item_type: ItemType::Article,
            name: name.into(),
            qty: None,
            unit: None,
            unit_price_cents: None,
            amount_cents: 100,
            tax_code: None,
            source_line_ids: ids.iter().map(|s| s.to_string()).collect(),
            confidence: Some(Confidence::Unsicher),
        }
    }

    #[test]
    fn kette_aus_marktnamen() {
        assert_eq!(kette("FRISCHMARKT LINDENHOF"), "frischmarkt lindenhof");
        assert_eq!(kette("Drogerie Am Platz 12"), "drogerie am");
    }

    #[test]
    fn verwechslung_eis_fis() {
        let mut w = Wissen::default();
        w.lerne("FRISCHMARKT", &[it("EIS", &["L1"])], &[it("EIS", &["L1"])]);
        assert_eq!(
            w.nachschlagen("frischmarkt", "FIS"),
            Some(("EIS".into(), "verwechslung"))
        );
        // Gegenprobe: eine andere Kette kennt EIS nicht.
        assert_eq!(w.nachschlagen("drogerie", "FIS"), None);
        // Gegenprobe: zwei Zeichen anders ist keine einzelne Verwechslung.
        assert_eq!(w.nachschlagen("frischmarkt", "FIX"), None);
    }

    #[test]
    fn korrektur_wird_gelernt() {
        let mut w = Wissen::default();
        w.lerne(
            "FRISCHMARKT",
            &[it("BALEA SH.VOL", &["L1"]), it("PAYBACK PUNKTE", &["L2"])],
            &[it("Balea Shampoo Volumen", &["L1"])],
        );
        assert_eq!(
            w.nachschlagen("frischmarkt", "balea sh.vol"),
            Some(("Balea Shampoo Volumen".into(), "gleich"))
        );
        let v = w.vorlage("frischmarkt").unwrap();
        assert_eq!(v.bestaetigt, 1);
        assert_eq!(v.kein_artikel, vec!["payback punkte"]);
        assert!(!v.aktiv());
    }

    #[test]
    fn mehrdeutig_wird_nicht_umbenannt() {
        let mut w = Wissen::default();
        w.lerne(
            "M",
            &[it("EIS", &["a"]), it("FIS", &["b"])],
            &[it("EIS", &["a"]), it("FIS", &["b"])],
        );
        // „FIS“ ist selbst bekannt: gleich gewinnt, nichts wird geraten.
        assert_eq!(w.nachschlagen("m", "FIS"), Some(("FIS".into(), "gleich")));
        // „EIF“ ist eine Verwechslung von „EIS“? nein (s↔f fehlt) – und von „FIS“ nicht: kein Treffer.
        assert_eq!(w.nachschlagen("m", "EIF"), None);
    }

    #[test]
    fn zahlen_im_namen_werden_nie_unscharf_geaendert() {
        let mut w = Wissen::default();
        w.lerne(
            "M",
            &[it("MILCH 3,5% 1L", &["a"])],
            &[it("MILCH 3,5% 1L", &["a"])],
        );
        // Gegenprobe: 1,5 % ist ein anderes Produkt, auch wenn es sehr ähnlich aussieht.
        assert_eq!(w.nachschlagen("m", "MILCH 1,5% 1L"), None);
        // Ein Lesefehler im Wort, Zahlen gleich: wird erkannt.
        assert_eq!(
            w.nachschlagen("m", "MILCF 3,5% 1L"),
            Some(("MILCH 3,5% 1L".into(), "aehnlich"))
        );
    }

    #[test]
    fn wissen_ist_json() {
        let mut w = Wissen::default();
        w.lerne("M", &[it("A", &["1"])], &[it("A", &["1"])]);
        let j = serde_json::to_string(&w).unwrap();
        assert_eq!(serde_json::from_str::<Wissen>(&j).unwrap(), w);
    }
}
