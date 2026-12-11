//! Messlauf für das KI-Set (`ki-generiert/` im privaten Repo).
//!
//! KI-generierte Bonbilder sind **nicht** Teil des echten Sets. Sie haben
//! keine `truth.json`, sondern eine Erwartung je Aufnahme
//! (`ki-generiert/erwartet.json`, Schema `schemas/ki-erwartet.schema.json`,
//! Doku `docs/KI-SET.md`). Gemessen wird deshalb anders und immer getrennt:
//!
//! - **ok**: Summe, MwSt, Händler, Datum und (falls angegeben) Positionen
//!   sollen stimmen. Grün ist nur richtig, wenn alles stimmt.
//! - **widerspruch** (Summe/MwSt ≠ Positionen) und **zwei_bons**: Der Bon darf
//!   **nie grün** sein. Erkannt = nicht grün.
//! - **a/b-Konsistenz**: Aufnahmen desselben Bons sollen dasselbe Ergebnis
//!   liefern (Summe und Positionsbeträge als Multimenge).
//! - **falsch-grün**: grün, aber falsch oder widersprüchlich. Muss 0 sein.

use std::collections::BTreeMap;
use std::path::Path;

use receipt_core::checks::fmt_cents;
use receipt_core::receipt::{ReceiptResult, Status};
use receipt_core::text::name_similarity;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Deserialize, Serialize)]
pub struct Manifest {
    pub schema_version: u32,
    pub set: String,
    pub aufnahmen: Vec<Aufnahme>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Deserialize, Serialize)]
#[serde(rename_all = "snake_case")]
pub enum Erwartet {
    Ok,
    Widerspruch,
    ZweiBons,
}

#[derive(Debug, Clone, Deserialize, Serialize, Default)]
pub struct MwstSoll {
    pub satz_permille: i64,
    pub brutto_cents: i64,
}

#[derive(Debug, Clone, Deserialize, Serialize)]
pub struct PositionSoll {
    pub name: String,
    pub betrag_cents: i64,
    #[serde(default)]
    pub menge: Option<f64>,
    #[serde(default)]
    pub typ: Option<String>,
}

#[derive(Debug, Clone, Deserialize, Serialize)]
pub struct Aufnahme {
    pub id: String,
    pub dateien: Vec<String>,
    pub bon: String,
    pub erwartet: Erwartet,
    #[serde(default)]
    pub haendler: Option<String>,
    #[serde(default)]
    pub datum: Option<String>,
    #[serde(default)]
    pub summe_cents: Option<i64>,
    #[serde(default)]
    pub positionen_summe_cents: Option<i64>,
    #[serde(default)]
    pub mwst: Vec<MwstSoll>,
    #[serde(default)]
    pub positionen: Option<Vec<PositionSoll>>,
    #[serde(default)]
    pub bons: Vec<serde_json::Value>,
    #[serde(default)]
    pub flags: Vec<String>,
    #[serde(default)]
    pub notiz: Option<String>,
}

/// Bewertung einer Aufnahme.
#[derive(Debug, Clone, Serialize)]
pub struct Bewertung {
    pub id: String,
    pub bon: String,
    pub erwartet: Erwartet,
    pub flags: Vec<String>,
    /// Engine hat ein Ergebnis geliefert (OCR vorhanden).
    pub gelesen: bool,
    pub gruen: bool,
    pub summe_ist: Option<i64>,
    pub summe_ok: Option<bool>,
    pub mwst_ok: Option<bool>,
    pub haendler_ok: Option<bool>,
    pub datum_ok: Option<bool>,
    /// Gefundene Soll-Positionen / Soll, nur wenn Positionen angegeben sind.
    pub positionen_ok: Option<(usize, usize)>,
    pub positionen_ist: usize,
    /// Alles, was angegeben ist, stimmt (nur bei `ok`).
    pub korrekt: bool,
    pub falsch_gruen: bool,
    /// Bei widerspruch/zwei_bons: nicht grün gemeldet.
    pub erkannt: Option<bool>,
}

/// Konsistenz eines Bons über mehrere Aufnahmen.
#[derive(Debug, Clone, Serialize)]
pub struct Konsistenz {
    pub bon: String,
    pub aufnahmen: Vec<String>,
    pub gleiche_summe: bool,
    pub gleiche_positionen: bool,
}

#[derive(Debug, Clone, Serialize, Default)]
pub struct Zusammenfassung {
    pub aufnahmen: usize,
    pub gelesen: usize,
    pub ok_faelle: usize,
    pub ok_korrekt: usize,
    pub summen_treffer: usize,
    pub summen_bewertet: usize,
    pub mwst_treffer: usize,
    pub mwst_bewertet: usize,
    pub widerspruch_faelle: usize,
    pub widerspruch_erkannt: usize,
    pub zwei_bons_faelle: usize,
    pub zwei_bons_erkannt: usize,
    pub falsch_gruen: usize,
    pub paare: usize,
    pub paare_konsistent: usize,
}

#[derive(Debug, Clone, Serialize)]
pub struct KiBericht {
    pub engine: String,
    pub engine_version: String,
    pub hinweis: String,
    pub zusammenfassung: Zusammenfassung,
    pub aufnahmen: Vec<Bewertung>,
    pub konsistenz: Vec<Konsistenz>,
}

fn haendler_passt(soll: &str, ist: Option<&str>) -> bool {
    let Some(ist) = ist else { return false };
    let s = soll.to_lowercase();
    let i = ist.to_lowercase();
    i.contains(&s) || s.contains(&i) || name_similarity(&s, &i) >= 0.8
}

/// Soll-Positionen ↔ Ist: Betrag exakt, Name ähnlich ≥ 0,8 (als Multimenge,
/// gierig nach Ähnlichkeit).
fn positionen_treffer(soll: &[PositionSoll], r: &ReceiptResult) -> usize {
    let mut frei: Vec<bool> = vec![true; r.items.len()];
    let mut treffer = 0;
    for s in soll {
        let beste = r
            .items
            .iter()
            .enumerate()
            .filter(|(i, it)| frei[*i] && it.amount_cents == s.betrag_cents)
            .map(|(i, it)| (i, name_similarity(&s.name, &it.name)))
            .filter(|(_, sim)| *sim >= 0.8)
            .max_by(|a, b| a.1.total_cmp(&b.1));
        if let Some((i, _)) = beste {
            frei[i] = false;
            treffer += 1;
        }
    }
    treffer
}

/// Bewertet eine Aufnahme. `r = None`: keine OCR, nichts gelesen.
pub fn bewerte(a: &Aufnahme, r: Option<&ReceiptResult>) -> Bewertung {
    let gruen = r.is_some_and(|r| r.status == Status::Ok);
    let summe_ist = r.and_then(|r| r.total_cents);
    let summe_ok = a.summe_cents.map(|s| summe_ist == Some(s));
    let mwst_ok = (!a.mwst.is_empty()).then(|| {
        let ist: BTreeMap<i64, i64> = r
            .map(|r| {
                r.tax
                    .iter()
                    .map(|t| (t.rate_permille, t.gross_cents))
                    .collect()
            })
            .unwrap_or_default();
        a.mwst.len() == ist.len()
            && a.mwst
                .iter()
                .all(|m| ist.get(&m.satz_permille) == Some(&m.brutto_cents))
    });
    let haendler_ok = a
        .haendler
        .as_deref()
        .map(|h| haendler_passt(h, r.and_then(|r| r.store.name.as_deref())));
    let datum_ok = a
        .datum
        .as_ref()
        .map(|d| r.and_then(|r| r.date.as_ref()) == Some(d));
    let positionen_ok = a
        .positionen
        .as_ref()
        .map(|p| (r.map_or(0, |r| positionen_treffer(p, r)), p.len()));
    let positionen_ist = r.map_or(0, |r| r.items.len());
    let alle_pos = positionen_ok.is_none_or(|(t, n)| t == n && positionen_ist == n);
    let korrekt = a.erwartet == Erwartet::Ok
        && r.is_some()
        && [summe_ok, mwst_ok, haendler_ok, datum_ok]
            .iter()
            .all(|x| x.unwrap_or(true))
        && alle_pos;
    let (erkannt, falsch_gruen) = match a.erwartet {
        Erwartet::Ok => (None, gruen && !korrekt),
        Erwartet::Widerspruch | Erwartet::ZweiBons => (Some(r.is_some() && !gruen), gruen),
    };
    Bewertung {
        id: a.id.clone(),
        bon: a.bon.clone(),
        erwartet: a.erwartet,
        flags: a.flags.clone(),
        gelesen: r.is_some(),
        gruen,
        summe_ist,
        summe_ok,
        mwst_ok,
        haendler_ok,
        datum_ok,
        positionen_ok,
        positionen_ist,
        korrekt,
        falsch_gruen,
        erkannt,
    }
}

/// Konsistenz je Bon mit mindestens zwei Aufnahmen.
pub fn konsistenz(m: &Manifest, ergebnisse: &BTreeMap<String, ReceiptResult>) -> Vec<Konsistenz> {
    let mut je_bon: BTreeMap<&str, Vec<&Aufnahme>> = BTreeMap::new();
    for a in &m.aufnahmen {
        je_bon.entry(a.bon.as_str()).or_default().push(a);
    }
    je_bon
        .into_iter()
        .filter(|(_, v)| v.len() >= 2)
        .map(|(bon, v)| {
            let rs: Vec<Option<&ReceiptResult>> = v.iter().map(|a| ergebnisse.get(&a.id)).collect();
            let summen: Vec<Option<i64>> =
                rs.iter().map(|r| r.and_then(|r| r.total_cents)).collect();
            let betraege: Vec<Option<Vec<i64>>> = rs
                .iter()
                .map(|r| {
                    r.map(|r| {
                        let mut b: Vec<i64> = r.items.iter().map(|i| i.amount_cents).collect();
                        b.sort();
                        b
                    })
                })
                .collect();
            Konsistenz {
                bon: bon.to_string(),
                aufnahmen: v.iter().map(|a| a.id.clone()).collect(),
                gleiche_summe: summen.iter().all(|s| s.is_some() && *s == summen[0]),
                gleiche_positionen: betraege.iter().all(|b| b.is_some() && *b == betraege[0]),
            }
        })
        .collect()
}

pub fn bericht(
    m: &Manifest,
    ergebnisse: &BTreeMap<String, ReceiptResult>,
    engine: &str,
    version: &str,
) -> KiBericht {
    let aufnahmen: Vec<Bewertung> = m
        .aufnahmen
        .iter()
        .map(|a| bewerte(a, ergebnisse.get(&a.id)))
        .collect();
    let konsistenz = konsistenz(m, ergebnisse);
    let mut z = Zusammenfassung {
        aufnahmen: aufnahmen.len(),
        ..Default::default()
    };
    for b in &aufnahmen {
        z.gelesen += usize::from(b.gelesen);
        z.falsch_gruen += usize::from(b.falsch_gruen);
        match b.erwartet {
            Erwartet::Ok => {
                z.ok_faelle += 1;
                z.ok_korrekt += usize::from(b.korrekt);
                if let Some(s) = b.summe_ok {
                    z.summen_bewertet += 1;
                    z.summen_treffer += usize::from(s);
                }
                if let Some(s) = b.mwst_ok {
                    z.mwst_bewertet += 1;
                    z.mwst_treffer += usize::from(s);
                }
            }
            Erwartet::Widerspruch => {
                z.widerspruch_faelle += 1;
                z.widerspruch_erkannt += usize::from(b.erkannt == Some(true));
            }
            Erwartet::ZweiBons => {
                z.zwei_bons_faelle += 1;
                z.zwei_bons_erkannt += usize::from(b.erkannt == Some(true));
            }
        }
    }
    z.paare = konsistenz.len();
    z.paare_konsistent = konsistenz
        .iter()
        .filter(|k| k.gleiche_summe && k.gleiche_positionen)
        .count();
    KiBericht {
        engine: engine.to_string(),
        engine_version: version.to_string(),
        hinweis: "KI-generierte Bilder – nicht Teil des echten Sets, nie mit ihm verrechnen."
            .into(),
        zusammenfassung: z,
        aufnahmen,
        konsistenz,
    }
}

fn quote(a: usize, n: usize) -> String {
    if n == 0 {
        "–".into()
    } else {
        format!("{a}/{n} ({:.1} %)", 100.0 * a as f64 / n as f64)
    }
}

fn ja(x: Option<bool>) -> &'static str {
    match x {
        Some(true) => "✓",
        Some(false) => "✗",
        None => "–",
    }
}

/// Bericht als Markdown (für die Zusammenfassung des CI-Laufs).
pub fn markdown(b: &KiBericht) -> String {
    let z = &b.zusammenfassung;
    let mut s = format!(
        "## KI-Set: {} {}\n\n_{}_\n\n| Kennzahl | Wert |\n|---|---|\n",
        b.engine, b.engine_version, b.hinweis
    );
    for (k, v) in [
        ("Aufnahmen gelesen", quote(z.gelesen, z.aufnahmen)),
        ("ok-Fälle korrekt", quote(z.ok_korrekt, z.ok_faelle)),
        (
            "Summen-Treffer (ok)",
            quote(z.summen_treffer, z.summen_bewertet),
        ),
        ("MwSt-Treffer (ok)", quote(z.mwst_treffer, z.mwst_bewertet)),
        (
            "Widerspruch erkannt (nicht grün)",
            quote(z.widerspruch_erkannt, z.widerspruch_faelle),
        ),
        (
            "Zwei Bons erkannt (nicht grün)",
            quote(z.zwei_bons_erkannt, z.zwei_bons_faelle),
        ),
        (
            "Bons konsistent über Aufnahmen",
            quote(z.paare_konsistent, z.paare),
        ),
        ("**Falsch-grün** (muss 0 sein)", z.falsch_gruen.to_string()),
    ] {
        s.push_str(&format!("| {k} | {v} |\n"));
    }
    s.push_str("\n| Aufnahme | Bon | erwartet | grün | Summe | Summe ✓ | MwSt | Händler | Datum | Positionen | Urteil |\n|---|---|---|---|---|---|---|---|---|---|---|\n");
    for a in &b.aufnahmen {
        let urteil = if !a.gelesen {
            "nicht gelesen"
        } else if a.falsch_gruen {
            "**falsch-grün**"
        } else if a.erwartet == Erwartet::Ok {
            if a.korrekt {
                "korrekt"
            } else {
                "Fehler (markiert)"
            }
        } else if a.erkannt == Some(true) {
            "erkannt"
        } else {
            "nicht erkannt"
        };
        s.push_str(&format!(
            "| {} | {} | {:?} | {} | {} | {} | {} | {} | {} | {} | {} |\n",
            a.id,
            a.bon,
            a.erwartet,
            if a.gruen { "ja" } else { "nein" },
            a.summe_ist.map(fmt_cents).unwrap_or_else(|| "–".into()),
            ja(a.summe_ok),
            ja(a.mwst_ok),
            ja(a.haendler_ok),
            ja(a.datum_ok),
            a.positionen_ok
                .map(|(t, n)| format!("{t}/{n} (Ist {})", a.positionen_ist))
                .unwrap_or_else(|| a.positionen_ist.to_string()),
            urteil
        ));
    }
    if !b.konsistenz.is_empty() {
        s.push_str(
            "\n| Bon | Aufnahmen | gleiche Summe | gleiche Positionen |\n|---|---|---|---|\n",
        );
        for k in &b.konsistenz {
            s.push_str(&format!(
                "| {} | {} | {} | {} |\n",
                k.bon,
                k.aufnahmen.join(", "),
                if k.gleiche_summe { "✓" } else { "✗" },
                if k.gleiche_positionen { "✓" } else { "✗" }
            ));
        }
    }
    s
}

/// Lädt das Manifest und prüft, dass Dateien und IDs eindeutig sind.
pub fn lade_manifest(pfad: &Path) -> Result<Manifest, String> {
    let m: Manifest = crate::set::read_json(pfad)?;
    if m.set != "ki-generiert" {
        return Err(format!("{}: set muss „ki-generiert“ sein", pfad.display()));
    }
    let mut ids = std::collections::HashSet::new();
    let mut dateien = std::collections::HashSet::new();
    for a in &m.aufnahmen {
        if !ids.insert(&a.id) {
            return Err(format!("Aufnahme „{}“ doppelt", a.id));
        }
        for d in &a.dateien {
            if !dateien.insert(d) {
                return Err(format!("Datei „{d}“ in mehreren Aufnahmen"));
            }
        }
    }
    Ok(m)
}

#[cfg(test)]
mod tests {
    use super::*;
    use receipt_core::receipt::{Item, ItemType, Store, TaxLine};

    fn r(total: i64, betraege: &[i64], status: Status) -> ReceiptResult {
        ReceiptResult {
            schema_version: 1,
            receipt_id: "x".into(),
            engine: "e".into(),
            engine_version: "1".into(),
            store: Store {
                name: Some("NETTO Marken-Discount".into()),
                chain: None,
            },
            date: Some("2026-11-03".into()),
            time: None,
            currency: None,
            total_cents: Some(total),
            tax: vec![TaxLine {
                code: None,
                rate_permille: 70,
                net_cents: None,
                tax_cents: None,
                gross_cents: total,
            }],
            payment: None,
            items: betraege
                .iter()
                .map(|&b| Item {
                    item_type: ItemType::Article,
                    name: "MILCH".into(),
                    qty: None,
                    unit: None,
                    unit_price_cents: None,
                    amount_cents: b,
                    tax_code: None,
                    source_line_ids: vec!["L".into()],
                    confidence: None,
                })
                .collect(),
            checks: vec![],
            status,
            runtime_ms: None,
            cost_micro_eur: None,
            debug: None,
        }
    }

    fn a(id: &str, bon: &str, e: Erwartet) -> Aufnahme {
        Aufnahme {
            id: id.into(),
            dateien: vec![format!("{id}.jpg")],
            bon: bon.into(),
            erwartet: e,
            haendler: Some("Netto".into()),
            datum: Some("2026-11-03".into()),
            summe_cents: Some(238),
            positionen_summe_cents: None,
            mwst: vec![MwstSoll {
                satz_permille: 70,
                brutto_cents: 238,
            }],
            positionen: Some(vec![
                PositionSoll {
                    name: "MILCH".into(),
                    betrag_cents: 119,
                    menge: None,
                    typ: None,
                },
                PositionSoll {
                    name: "MILCH".into(),
                    betrag_cents: 119,
                    menge: None,
                    typ: None,
                },
            ]),
            bons: vec![],
            flags: vec![],
            notiz: None,
        }
    }

    #[test]
    fn ok_fall_korrekt_und_gruen() {
        let b = bewerte(
            &a("K21", "n", Erwartet::Ok),
            Some(&r(238, &[119, 119], Status::Ok)),
        );
        assert!(b.korrekt && b.gruen && !b.falsch_gruen);
        assert_eq!(b.positionen_ok, Some((2, 2)));
    }

    #[test]
    fn gegenprobe_verschluckter_artikel_gruen_ist_falsch_gruen() {
        let b = bewerte(
            &a("K21", "n", Erwartet::Ok),
            Some(&r(238, &[119], Status::Ok)),
        );
        assert!(!b.korrekt);
        assert!(b.falsch_gruen);
    }

    #[test]
    fn widerspruch_darf_nie_gruen_sein() {
        let gut = bewerte(
            &a("K01", "w", Erwartet::Widerspruch),
            Some(&r(238, &[119], Status::NeedsReview)),
        );
        assert_eq!(gut.erkannt, Some(true));
        assert!(!gut.falsch_gruen);
        let schlecht = bewerte(
            &a("K01", "w", Erwartet::Widerspruch),
            Some(&r(238, &[119, 119], Status::Ok)),
        );
        assert_eq!(schlecht.erkannt, Some(false));
        assert!(schlecht.falsch_gruen);
        // Nicht gelesen zählt nicht als erkannt.
        assert_eq!(
            bewerte(&a("K01", "w", Erwartet::Widerspruch), None).erkannt,
            Some(false)
        );
    }

    #[test]
    fn konsistenz_ueber_aufnahmen() {
        let m = Manifest {
            schema_version: 1,
            set: "ki-generiert".into(),
            aufnahmen: vec![
                a("K21", "n", Erwartet::Ok),
                a("K22", "n", Erwartet::Ok),
                a("K30", "x", Erwartet::Ok),
            ],
        };
        let mut e = BTreeMap::new();
        e.insert("K21".to_string(), r(238, &[119, 119], Status::Ok));
        e.insert("K22".to_string(), r(238, &[119, 119], Status::Ok));
        let k = konsistenz(&m, &e);
        assert_eq!(k.len(), 1, "nur Bons mit mehreren Aufnahmen");
        assert!(k[0].gleiche_summe && k[0].gleiche_positionen);
        // Gegenprobe: eine Aufnahme verschluckt eine Position.
        e.insert("K22".to_string(), r(238, &[119], Status::NeedsReview));
        let k = konsistenz(&m, &e);
        assert!(k[0].gleiche_summe && !k[0].gleiche_positionen);
        let b = bericht(&m, &e, "pipeline", "0.1.0");
        assert_eq!(b.zusammenfassung.paare, 1);
        assert_eq!(b.zusammenfassung.paare_konsistent, 0);
        assert!(markdown(&b).contains("Falsch-grün"));
    }
}
