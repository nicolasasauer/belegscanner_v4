//! Stärkere Stufe (Konzept 3.10, M5): KI als Zeilen-Beschrifter.
//!
//! Der Kern legt nur das **Protokoll** fest und prüft die Antwort; wer
//! antwortet (Cloudflare Worker, Heimserver, Attrappe), ist austauschbar.
//!
//! 1. [`baue_anfrage`]: nummerierte Bonzeilen (`Z1`, `Z2`, …) aus der lokalen
//!    Erkennung, mit Zone als Hinweis und Bildstelle, dazu die Ausschnitte
//!    der Positionszone je Seite. Jede Bonzeile kennt ihre OCR-Zeilen-IDs.
//! 2. Der Beschrifter liefert eine [`Antwort`]: je Position Typ, Zeilen,
//!    Name, Menge, Preise. Jede Zeile darf höchstens einmal vorkommen, der
//!    Betrag muss in den genannten Zeilen stehen (Grounding,
//!    [`crate::engine::items_from_labels`]).
//! 3. [`uebernimm`] prüft das Grounding, rechnet alle Prüfregeln neu und
//!    [`waehle`] nimmt das Ergebnis mit mehr bestandenen Prüfungen (bei
//!    Gleichstand das lokale). Ein Verstoß verwirft die ganze Antwort, statt
//!    still zu reparieren.
//!
//! [`braucht_stufe`] ist der Auslöser: nur wenn die lokale Erkennung nicht
//! grün ist. Ob überhaupt gefragt wird, entscheidet die App (Freigabe).

use std::collections::HashMap;

use serde::{Deserialize, Serialize};

use crate::checks;
use crate::engine::{items_from_labels, GroundingError, LabeledItem};
use crate::lernen::pruefe_neu;
use crate::ocr::{BBox, OcrDocument};
use crate::receipt::{ReceiptResult, Status};

/// Version des Protokolls (`schemas/stufe-anfrage.schema.json`,
/// `schemas/stufe-antwort.schema.json`).
pub const STUFE_SCHEMA_VERSION: u32 = 1;

/// Eine nummerierte Bonzeile in der Anfrage.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct AnfrageZeile {
    /// `Z1`, `Z2`, … in Lesereihenfolge.
    pub id: String,
    pub seite: u32,
    /// Text der Bonzeile (alle OCR-Zeilen der Bonzeile, links nach rechts).
    pub text: String,
    /// Zone nach der lokalen Erkennung (`kopf`, `positionen`, `summe`,
    /// `nachher`), nur als Hinweis.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub zone: Option<String>,
    pub bbox: BBox,
    /// OCR-Zeilen-IDs dieser Bonzeile (Identität der Positionen).
    pub ocr_ids: Vec<String>,
}

/// Bildausschnitt, den der Beschrifter sehen soll.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Ausschnitt {
    pub seite: u32,
    pub bbox: BBox,
}

/// Anfrage an einen Zeilen-Beschrifter.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Anfrage {
    pub schema_version: u32,
    pub receipt_id: String,
    pub zeilen: Vec<AnfrageZeile>,
    /// Positionszone je Seite (Bildausschnitte); leer: ganze Seiten.
    #[serde(default)]
    pub ausschnitte: Vec<Ausschnitt>,
    /// Bonsumme der lokalen Erkennung als Hinweis (Cent).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub summe_cents: Option<i64>,
}

/// Antwort eines Zeilen-Beschrifters; `line_ids` der Positionen sind die
/// `Z…`-IDs der Anfrage.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Antwort {
    pub schema_version: u32,
    /// Wer geantwortet hat, z. B. `attrappe` oder `gemini-…` (für den
    /// Engine-Vergleich).
    pub modell: String,
    pub positionen: Vec<LabeledItem>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub kosten_mikro_eur: Option<i64>,
}

/// Warum eine Antwort verworfen wurde.
#[derive(Debug, Clone, PartialEq, Eq, Serialize)]
#[serde(tag = "art", rename_all = "snake_case")]
pub enum Verstoss {
    FalscheVersion { version: u32 },
    UnbekannteZeile { position: usize, zeile: String },
    KeineZeile { position: usize },
    ZeileDoppelt { position: usize, zeile: String },
    BetragNichtInZeilen { position: usize, betrag_cents: i64 },
}

/// Welches Ergebnis gilt.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Wahl {
    Lokal,
    Stufe,
}

/// Auslöser: nur wenn die lokale Erkennung nicht grün ist.
pub fn braucht_stufe(lokal: &ReceiptResult) -> bool {
    lokal.status != Status::Ok
}

#[derive(Deserialize)]
struct DebugZeile {
    page: u32,
    line_ids: Vec<String>,
    text: String,
    zone: String,
    typ: String,
}

/// Zonen, deren Zeilen in die Anfrage gehen. Kopf (Anschrift) und alles nach
/// der Summe (Zahlung, Kartendaten, TSE, Kundennummern) bleiben auf dem
/// Gerät: Datensparsamkeit, der Beschrifter braucht sie nicht.
pub const ZONEN_IN_ANFRAGE: [&str; 2] = ["positionen", "summe"];

/// Baut die Anfrage aus OCR und lokaler Erkennung. Bonzeilen kommen aus
/// `debug.zeilen` der Pipeline, nur aus [`ZONEN_IN_ANFRAGE`], ohne Rauschen;
/// ohne diese Angaben ist jede OCR-Zeile eine Bonzeile.
pub fn baue_anfrage(ocr: &OcrDocument, lokal: &ReceiptResult) -> Anfrage {
    let debug: Option<Vec<DebugZeile>> = lokal
        .debug
        .as_ref()
        .and_then(|d| d.get("zeilen"))
        .and_then(|z| serde_json::from_value(z.clone()).ok());
    let roh: Vec<(u32, Vec<String>, String, Option<String>)> = match debug {
        Some(z) => z
            .into_iter()
            .filter(|z| {
                z.typ != "RAUSCHEN"
                    && !z.line_ids.is_empty()
                    && ZONEN_IN_ANFRAGE.contains(&z.zone.as_str())
            })
            .map(|z| (z.page, z.line_ids, z.text, Some(z.zone)))
            .collect(),
        None => ocr
            .lines()
            .map(|(p, l)| (p, vec![l.id.clone()], l.text.clone(), None))
            .collect(),
    };
    let mut zeilen = vec![];
    let mut zone_je_seite: HashMap<u32, BBox> = HashMap::new();
    for (seite, ids, text, zone) in roh {
        let Some(bbox) = ids
            .iter()
            .filter_map(|id| ocr.bbox_of(id).map(|(_, b)| b))
            .reduce(|a, b| a.union(&b))
        else {
            continue;
        };
        if zone.as_deref() == Some("positionen") {
            zone_je_seite
                .entry(seite)
                .and_modify(|b| *b = b.union(&bbox))
                .or_insert(bbox);
        }
        zeilen.push(AnfrageZeile {
            id: format!("Z{}", zeilen.len() + 1),
            seite,
            text,
            zone,
            bbox,
            ocr_ids: ids,
        });
    }
    let mut ausschnitte: Vec<Ausschnitt> = zone_je_seite
        .into_iter()
        .map(|(seite, bbox)| Ausschnitt { seite, bbox })
        .collect();
    ausschnitte.sort_by_key(|a| a.seite);
    Anfrage {
        schema_version: STUFE_SCHEMA_VERSION,
        receipt_id: lokal.receipt_id.clone(),
        zeilen,
        ausschnitte,
        summe_cents: lokal.total_cents,
    }
}

/// Prüft die Antwort und macht ein Ergebnis daraus: Kopfdaten, Summe,
/// MwSt und Zahlung bleiben aus der lokalen Erkennung, die Positionen kommen
/// vom Beschrifter, alle Prüfregeln laufen neu.
pub fn uebernimm(
    ocr: &OcrDocument,
    anfrage: &Anfrage,
    antwort: &Antwort,
    lokal: &ReceiptResult,
    heute: Option<&str>,
) -> Result<ReceiptResult, Vec<Verstoss>> {
    if antwort.schema_version != STUFE_SCHEMA_VERSION {
        return Err(vec![Verstoss::FalscheVersion {
            version: antwort.schema_version,
        }]);
    }
    let zeilen: HashMap<&str, &AnfrageZeile> =
        anfrage.zeilen.iter().map(|z| (z.id.as_str(), z)).collect();
    let mut verstoesse = vec![];
    let mut gesehen = std::collections::HashSet::new();
    let mut uebersetzt = vec![];
    for (i, p) in antwort.positionen.iter().enumerate() {
        if p.line_ids.is_empty() {
            verstoesse.push(Verstoss::KeineZeile { position: i });
        }
        let mut ids = vec![];
        for z in &p.line_ids {
            if !gesehen.insert(z.clone()) {
                verstoesse.push(Verstoss::ZeileDoppelt {
                    position: i,
                    zeile: z.clone(),
                });
            }
            match zeilen.get(z.as_str()) {
                Some(az) => ids.extend(az.ocr_ids.iter().cloned()),
                None => verstoesse.push(Verstoss::UnbekannteZeile {
                    position: i,
                    zeile: z.clone(),
                }),
            }
        }
        uebersetzt.push(LabeledItem {
            line_ids: ids,
            ..p.clone()
        });
    }
    if !verstoesse.is_empty() {
        return Err(verstoesse);
    }
    let items = items_from_labels(ocr, &uebersetzt).map_err(|e| {
        e.into_iter()
            .filter_map(|g| match g {
                GroundingError::AmountNotInLines(position, betrag_cents) => {
                    Some(Verstoss::BetragNichtInZeilen {
                        position,
                        betrag_cents,
                    })
                }
                GroundingError::NoLines(position) => Some(Verstoss::KeineZeile { position }),
                // Doppelte oder unbekannte Zeilen sind oben schon geprüft.
                _ => None,
            })
            .collect::<Vec<_>>()
    })?;
    let mut r = lokal.clone();
    r.engine = format!("{}+stufe", lokal.engine);
    r.items = items;
    r.cost_micro_eur =
        Some(lokal.cost_micro_eur.unwrap_or(0) + antwort.kosten_mikro_eur.unwrap_or(0));
    r.debug = Some(serde_json::json!({ "stufe": { "modell": antwort.modell } }));
    pruefe_neu(&mut r, heute);
    Ok(r)
}

/// Anzahl bestandener Prüfungen.
fn bestanden(r: &ReceiptResult) -> usize {
    r.checks.iter().filter(|c| c.passed()).count()
}

/// Es gilt das Ergebnis mit mehr bestandenen Prüfungen; bei Gleichstand das
/// lokale. Eine Stufe mit gescheiterter Prüfung gewinnt nie gegen eine
/// lokale ohne.
pub fn waehle(lokal: &ReceiptResult, stufe: &ReceiptResult) -> Wahl {
    let lokal_rot = lokal.checks.iter().any(|c| c.failed());
    let stufe_rot = stufe.checks.iter().any(|c| c.failed());
    if stufe_rot && !lokal_rot {
        return Wahl::Lokal;
    }
    if bestanden(stufe) > bestanden(lokal) || (lokal_rot && !stufe_rot) {
        Wahl::Stufe
    } else {
        Wahl::Lokal
    }
}

/// Ganzer Ablauf ohne Netz: Antwort prüfen, wählen, Begründung in
/// `debug.stufe`. Bei Verstößen gilt das lokale Ergebnis.
pub fn mit_antwort(
    ocr: &OcrDocument,
    anfrage: &Anfrage,
    antwort: &Antwort,
    lokal: &ReceiptResult,
    heute: Option<&str>,
) -> (ReceiptResult, Wahl) {
    let notiz = |r: &mut ReceiptResult, wahl: Wahl, verstoesse: &[Verstoss]| {
        let eintrag = serde_json::json!({
            "modell": antwort.modell,
            "wahl": wahl,
            "verstoesse": verstoesse,
        });
        match r.debug.as_mut() {
            Some(serde_json::Value::Object(d)) => {
                d.insert("stufe".into(), eintrag);
            }
            _ => r.debug = Some(serde_json::json!({ "stufe": eintrag })),
        }
    };
    match uebernimm(ocr, anfrage, antwort, lokal, heute) {
        Err(v) => {
            let mut r = lokal.clone();
            notiz(&mut r, Wahl::Lokal, &v);
            (r, Wahl::Lokal)
        }
        Ok(mut s) => match waehle(lokal, &s) {
            Wahl::Stufe => {
                notiz(&mut s, Wahl::Stufe, &[]);
                (s, Wahl::Stufe)
            }
            Wahl::Lokal => {
                let mut r = lokal.clone();
                notiz(&mut r, Wahl::Lokal, &[]);
                (r, Wahl::Lokal)
            }
        },
    }
}

/// Attrappe eines Beschrifters ohne Netz und ohne Modell: beschriftet die
/// Zeilen so, wie die lokale Erkennung sie verstanden hat. Sie dient der
/// Schnittstelle (App, Tests, bench), nicht der Genauigkeit: Ein Ergebnis
/// wird durch sie nie besser als das lokale.
pub fn attrappe(anfrage: &Anfrage, lokal: &ReceiptResult) -> Antwort {
    let zu_z: HashMap<&str, &str> = anfrage
        .zeilen
        .iter()
        .flat_map(|z| z.ocr_ids.iter().map(move |o| (o.as_str(), z.id.as_str())))
        .collect();
    let positionen = lokal
        .items
        .iter()
        .map(|it| {
            let mut ids: Vec<String> = vec![];
            for o in &it.source_line_ids {
                if let Some(z) = zu_z.get(o.as_str()) {
                    if !ids.iter().any(|x| x == z) {
                        ids.push((*z).to_string());
                    }
                }
            }
            LabeledItem {
                item_type: it.item_type,
                line_ids: ids,
                name: it.name.clone(),
                qty: it.qty,
                unit: it.unit,
                unit_price_cents: it.unit_price_cents,
                amount_cents: it.amount_cents,
                tax_code: it.tax_code.clone(),
            }
        })
        .collect();
    Antwort {
        schema_version: STUFE_SCHEMA_VERSION,
        modell: "attrappe".into(),
        positionen,
        kosten_mikro_eur: Some(0),
    }
}

/// Grün nach allen Prüfungen (für Berichte).
pub fn gruen(r: &ReceiptResult) -> bool {
    checks::all_green(&r.checks)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::engine::{Engine, EngineContext};
    use crate::pipeline::Pipeline;
    use crate::receipt::ItemType;

    fn fall(name: &str) -> OcrDocument {
        let pfad = format!(
            "{}/../../testbons/kuenstlich/{name}/ocr.json",
            env!("CARGO_MANIFEST_DIR")
        );
        serde_json::from_str(&std::fs::read_to_string(pfad).unwrap()).unwrap()
    }

    fn lokal(name: &str) -> (OcrDocument, ReceiptResult) {
        let ocr = fall(name);
        let r = Pipeline.recognize(&ocr, &EngineContext::default());
        (ocr, r)
    }

    #[test]
    fn anfrage_nummeriert_bonzeilen_mit_ocr_ids_und_ausschnitt() {
        let (ocr, r) = lokal("K001-flach");
        let a = baue_anfrage(&ocr, &r);
        assert!(!a.zeilen.is_empty());
        for (i, z) in a.zeilen.iter().enumerate() {
            assert_eq!(z.id, format!("Z{}", i + 1));
            assert!(!z.ocr_ids.is_empty());
        }
        assert_eq!(a.ausschnitte.len(), 1);
        assert_eq!(a.summe_cents, r.total_cents);
        // Datensparsamkeit: nur Positionen und Summe, kein Kopf, keine Zahlung.
        assert!(a
            .zeilen
            .iter()
            .all(|z| ZONEN_IN_ANFRAGE.contains(&z.zone.as_deref().unwrap())));
        let texte: String = a.zeilen.iter().map(|z| z.text.to_lowercase()).collect();
        assert!(!texte.contains("frischmarkt"), "Kopf in der Anfrage");
        // Jede Quellzeile der lokalen Positionen steht in genau einer Bonzeile.
        for it in &r.items {
            for id in &it.source_line_ids {
                let n = a.zeilen.iter().filter(|z| z.ocr_ids.contains(id)).count();
                assert_eq!(n, 1, "{id}");
            }
        }
    }

    #[test]
    fn attrappe_rundweg_ergibt_dasselbe() {
        let (ocr, r) = lokal("K001-flach");
        let a = baue_anfrage(&ocr, &r);
        let s = uebernimm(&ocr, &a, &attrappe(&a, &r), &r, None).unwrap();
        assert_eq!(s.items.len(), r.items.len());
        assert_eq!(
            s.items.iter().map(|i| i.amount_cents).collect::<Vec<_>>(),
            r.items.iter().map(|i| i.amount_cents).collect::<Vec<_>>()
        );
        assert_eq!(s.status, Status::Ok);
        // Gleichstand: das lokale Ergebnis gilt.
        assert_eq!(waehle(&r, &s), Wahl::Lokal);
    }

    #[test]
    fn gegenproben_grounding() {
        let (ocr, r) = lokal("K001-flach");
        let a = baue_anfrage(&ocr, &r);
        let gut = attrappe(&a, &r);

        // Gleiche Zeile zweimal: verworfen.
        let mut doppelt = gut.clone();
        doppelt.positionen.push(doppelt.positionen[0].clone());
        assert!(uebernimm(&ocr, &a, &doppelt, &r, None)
            .unwrap_err()
            .iter()
            .any(|v| matches!(v, Verstoss::ZeileDoppelt { .. })));

        // Erfundener Betrag: verworfen.
        let mut erfunden = gut.clone();
        erfunden.positionen[0].amount_cents = 4711;
        assert!(uebernimm(&ocr, &a, &erfunden, &r, None)
            .unwrap_err()
            .contains(&Verstoss::BetragNichtInZeilen {
                position: 0,
                betrag_cents: 4711
            }));

        // Unbekannte Zeile, keine Zeile, falsche Version.
        let mut fremd = gut.clone();
        fremd.positionen[0].line_ids = vec!["Z999".into()];
        assert!(matches!(
            uebernimm(&ocr, &a, &fremd, &r, None).unwrap_err()[0],
            Verstoss::UnbekannteZeile { .. }
        ));
        let mut leer = gut.clone();
        leer.positionen[0].line_ids.clear();
        assert!(uebernimm(&ocr, &a, &leer, &r, None)
            .unwrap_err()
            .contains(&Verstoss::KeineZeile { position: 0 }));
        let mut alt = gut;
        alt.schema_version = 99;
        assert_eq!(
            uebernimm(&ocr, &a, &alt, &r, None).unwrap_err(),
            vec![Verstoss::FalscheVersion { version: 99 }]
        );
    }

    #[test]
    fn stufe_gewinnt_nur_mit_mehr_bestandenen_pruefungen() {
        let (ocr, r) = lokal("K001-flach");
        let a = baue_anfrage(&ocr, &r);
        // Lokal fehlt eine Position: Summe scheitert.
        let mut schwach = r.clone();
        schwach.items.remove(0);
        pruefe_neu(&mut schwach, None);
        assert!(braucht_stufe(&schwach));
        assert!(!braucht_stufe(&r));
        // Der Beschrifter findet alle Positionen (hier: die Attrappe des
        // vollständigen Ergebnisses).
        let antwort = attrappe(&a, &r);
        let (ergebnis, wahl) = mit_antwort(&ocr, &a, &antwort, &schwach, None);
        assert_eq!(wahl, Wahl::Stufe);
        assert_eq!(ergebnis.status, Status::Ok);
        assert_eq!(ergebnis.items.len(), r.items.len());
        assert_eq!(ergebnis.debug.as_ref().unwrap()["stufe"]["wahl"], "stufe");

        // Gegenprobe: eine schlechtere Antwort ersetzt das bessere lokale
        // Ergebnis nie.
        let a2 = baue_anfrage(&ocr, &schwach);
        let schlecht = attrappe(&a2, &schwach);
        let (ergebnis, wahl) = mit_antwort(&ocr, &a2, &schlecht, &r, None);
        assert_eq!(wahl, Wahl::Lokal);
        assert_eq!(ergebnis.items, r.items);

        // Verworfene Antwort: lokal gilt, Verstöße stehen in debug.stufe.
        let mut kaputt = antwort.clone();
        kaputt.positionen[0].amount_cents = 4711;
        let (ergebnis, wahl) = mit_antwort(&ocr, &a, &kaputt, &schwach, None);
        assert_eq!(wahl, Wahl::Lokal);
        assert_eq!(ergebnis.items, schwach.items);
        assert!(!ergebnis.debug.as_ref().unwrap()["stufe"]["verstoesse"]
            .as_array()
            .unwrap()
            .is_empty());
    }

    #[test]
    fn gleiche_zeilen_bleiben_einzeln() {
        // Zwei gleiche Bonzeilen sind zwei Positionen; eine Antwort, die sie
        // zu „2 ×“ zusammenfasst, nennt eine Zeile doppelt oder den Betrag
        // falsch und wird verworfen.
        let (ocr, r) = lokal("K001-flach");
        let a = baue_anfrage(&ocr, &r);
        let mut antwort = attrappe(&a, &r);
        let p0 = antwort.positionen[0].clone();
        let gleich = antwort
            .positionen
            .iter()
            .skip(1)
            .position(|p| p.name == p0.name && p.amount_cents == p0.amount_cents);
        let k = gleich.expect("K001 hat zwei gleiche Bonzeilen");
        {
            let zweite = antwort.positionen.remove(k + 1);
            let mut zusammen = p0.clone();
            zusammen.line_ids.extend(zweite.line_ids);
            zusammen.qty = Some(2.0);
            zusammen.amount_cents *= 2;
            zusammen.item_type = ItemType::Article;
            antwort.positionen[0] = zusammen;
            assert!(uebernimm(&ocr, &a, &antwort, &r, None).is_err());
        }
    }
}
