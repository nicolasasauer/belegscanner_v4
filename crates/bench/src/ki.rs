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
    /// Tatsächlich bezahlt, wenn abweichend von der Summe (Trinkgeld).
    #[serde(default)]
    pub bezahlt_cents: Option<i64>,
    #[serde(default)]
    pub trinkgeld_cents: Option<i64>,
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
    /// Bezahlt und Trinkgeld, wenn im Manifest angegeben.
    pub zahlung_ok: Option<bool>,
    /// Gefundene Soll-Positionen / Soll (Betrag exakt und Name ähnlich), nur
    /// wenn Positionen angegeben sind.
    pub positionen_ok: Option<(usize, usize)>,
    /// Wie `positionen_ok`, nur nach Betrag (Multimenge), ohne Namen.
    pub betraege_ok: Option<(usize, usize)>,
    pub positionen_ist: usize,
    /// Alles, was angegeben ist, stimmt (nur bei `ok`).
    pub korrekt: bool,
    /// Grün, aber eine **Zahl** ist falsch: Summe, MwSt, Positionsbeträge
    /// oder Anzahl der Positionen. Das ist der gefährliche Fall.
    pub falsch_gruen: bool,
    /// Ein Name aus dem Soll steht im Ist bei einem anderen Betrag
    /// (Namen gegen Beträge verschoben). Gilt als falsch, auch wenn alle
    /// Beträge als Multimenge stimmen.
    pub zuordnung_falsch: bool,
    /// Grün, Zahlen richtig, aber Namen, Händler oder Datum weichen ab
    /// (dafür gibt es keine Prüfregel; zur Analyse, nicht gefährlich).
    pub gruen_text_abweichend: bool,
    /// Nicht zugeordnete Positionen (Soll ohne Ist, Ist ohne Soll), nach
    /// Betrag und Name, zur Analyse.
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub soll_ohne_ist: Vec<PositionSoll>,
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub ist_ohne_soll: Vec<PositionSoll>,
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
    pub gruen_text_abweichend: usize,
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

/// Soll-Positionen ↔ Ist: Betrag exakt und, wenn `mit_namen`, Name ähnlich
/// ≥ 0,8 (als Multimenge, gierig nach Ähnlichkeit). Liefert die Treffer und
/// je Seite, was übrig bleibt.
fn zuordnung(
    soll: &[PositionSoll],
    r: &ReceiptResult,
    mit_namen: bool,
) -> (usize, Vec<usize>, Vec<usize>) {
    let mut frei: Vec<bool> = vec![true; r.items.len()];
    let mut treffer = 0;
    let mut soll_rest = vec![];
    for (k, s) in soll.iter().enumerate() {
        let beste = r
            .items
            .iter()
            .enumerate()
            .filter(|(i, it)| frei[*i] && it.amount_cents == s.betrag_cents)
            .map(|(i, it)| (i, name_similarity(&s.name, &it.name)))
            .filter(|(_, sim)| !mit_namen || *sim >= 0.8)
            .max_by(|a, b| a.1.total_cmp(&b.1));
        if let Some((i, _)) = beste {
            frei[i] = false;
            treffer += 1;
        } else {
            soll_rest.push(k);
        }
    }
    let ist_rest = (0..r.items.len()).filter(|i| frei[*i]).collect();
    (treffer, soll_rest, ist_rest)
}

fn positionen_treffer(soll: &[PositionSoll], r: &ReceiptResult) -> usize {
    zuordnung(soll, r, true).0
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
    let zahlung_ok = (a.bezahlt_cents.is_some() || a.trinkgeld_cents.is_some()).then(|| {
        let p = r.and_then(|r| r.payment.as_ref());
        let bezahlt = p.and_then(|p| {
            p.card_cents
                .or_else(|| p.given_cents.map(|g| g - p.change_cents.unwrap_or(0)))
        });
        a.bezahlt_cents.is_none_or(|b| bezahlt == Some(b))
            && a.trinkgeld_cents
                .is_none_or(|t| p.and_then(|p| p.tip_cents) == Some(t))
    });
    let positionen_ist = r.map_or(0, |r| r.items.len());
    let betraege_ok = a
        .positionen
        .as_ref()
        .map(|p| (r.map_or(0, |r| zuordnung(p, r, false).0), p.len()));
    let alle_pos = positionen_ok.is_none_or(|(t, n)| t == n && positionen_ist == n);
    let alle_betraege = betraege_ok.is_none_or(|(t, n)| t == n && positionen_ist == n);
    let zuordnung_falsch = match (a.positionen.as_ref(), r) {
        (Some(p), Some(r)) => {
            let (_, s, i) = zuordnung(p, r, true);
            s.iter().any(|&k| {
                i.iter().any(|&j| {
                    r.items[j].amount_cents != p[k].betrag_cents
                        && name_similarity(&p[k].name, &r.items[j].name) >= 0.8
                })
            })
        }
        _ => false,
    };
    let korrekt = a.erwartet == Erwartet::Ok
        && r.is_some()
        && [summe_ok, mwst_ok, haendler_ok, datum_ok, zahlung_ok]
            .iter()
            .all(|x| x.unwrap_or(true))
        && alle_pos;
    let zahlen_korrekt = r.is_some()
        && [summe_ok, mwst_ok, zahlung_ok]
            .iter()
            .all(|x| x.unwrap_or(true))
        && alle_betraege
        && !zuordnung_falsch;
    let (erkannt, falsch_gruen) = match a.erwartet {
        Erwartet::Ok => (None, gruen && !zahlen_korrekt),
        Erwartet::Widerspruch | Erwartet::ZweiBons => (Some(r.is_some() && !gruen), gruen),
    };
    let gruen_text_abweichend = a.erwartet == Erwartet::Ok && gruen && zahlen_korrekt && !korrekt;
    let (soll_ohne_ist, ist_ohne_soll) = match (a.positionen.as_ref(), r) {
        (Some(p), Some(r)) if !korrekt => {
            let (_, s, i) = zuordnung(p, r, true);
            (
                s.into_iter().map(|k| p[k].clone()).collect(),
                i.into_iter()
                    .map(|k| PositionSoll {
                        name: r.items[k].name.clone(),
                        betrag_cents: r.items[k].amount_cents,
                        menge: r.items[k].qty,
                        typ: Some(r.items[k].item_type.as_str().to_string()),
                    })
                    .collect(),
            )
        }
        _ => (vec![], vec![]),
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
        zahlung_ok,
        positionen_ok,
        betraege_ok,
        positionen_ist,
        korrekt,
        falsch_gruen,
        zuordnung_falsch,
        gruen_text_abweichend,
        soll_ohne_ist,
        ist_ohne_soll,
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
        z.gruen_text_abweichend += usize::from(b.gruen_text_abweichend);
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
        (
            "**Falsch-grün** (grün, aber eine Zahl oder Name↔Betrag falsch; muss 0 sein)",
            z.falsch_gruen.to_string(),
        ),
        (
            "Grün, Zahlen richtig, Text abweichend (Namen/Händler/Datum)",
            z.gruen_text_abweichend.to_string(),
        ),
    ] {
        s.push_str(&format!("| {k} | {v} |\n"));
    }
    s.push_str("\n| Aufnahme | Bon | erwartet | grün | Summe | Summe ✓ | MwSt | Händler | Datum | Positionen | Beträge | Urteil |\n|---|---|---|---|---|---|---|---|---|---|---|---|\n");
    for a in &b.aufnahmen {
        let urteil = if !a.gelesen {
            "nicht gelesen"
        } else if a.falsch_gruen {
            "**falsch-grün**"
        } else if a.gruen_text_abweichend {
            "grün, Text abweichend"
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
            "| {} | {} | {:?} | {} | {} | {} | {} | {} | {} | {} | {} | {} |\n",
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
            a.betraege_ok
                .map(|(t, n)| format!("{t}/{n}"))
                .unwrap_or_else(|| "–".into()),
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
    let mit_abweichung: Vec<&Bewertung> = b
        .aufnahmen
        .iter()
        .filter(|a| !a.soll_ohne_ist.is_empty() || !a.ist_ohne_soll.is_empty())
        .collect();
    if !mit_abweichung.is_empty() {
        s.push_str(
            "\n### Positionen ohne Zuordnung\n\nZuordnung: Betrag exakt und Name ähnlich ≥ 0,8. \
             Steht derselbe Betrag links und rechts, weicht nur der Name ab.\n",
        );
        let zeile = |p: &PositionSoll| {
            format!(
                "{} `{}`{}",
                fmt_cents(p.betrag_cents),
                p.name.replace('`', "'"),
                p.typ
                    .as_deref()
                    .filter(|t| *t != "article")
                    .map(|t| format!(" ({t})"))
                    .unwrap_or_default()
            )
        };
        for a in mit_abweichung {
            s.push_str(&format!(
                "\n**{}**{}\n- Soll ohne Ist: {}\n- Ist ohne Soll: {}\n",
                a.id,
                if a.falsch_gruen && a.zuordnung_falsch {
                    " (falsch-grün, Namen gegen Beträge verschoben)"
                } else if a.falsch_gruen {
                    " (falsch-grün)"
                } else if a.gruen_text_abweichend {
                    " (grün, Text abweichend)"
                } else {
                    ""
                },
                if a.soll_ohne_ist.is_empty() {
                    "–".into()
                } else {
                    a.soll_ohne_ist
                        .iter()
                        .map(zeile)
                        .collect::<Vec<_>>()
                        .join(" · ")
                },
                if a.ist_ohne_soll.is_empty() {
                    "–".into()
                } else {
                    a.ist_ohne_soll
                        .iter()
                        .map(zeile)
                        .collect::<Vec<_>>()
                        .join(" · ")
                },
            ));
        }
    }
    s
}

/// Zeilendiagnose (`bench ki --zeilen`): je nicht korrekter, falsch-grüner
/// oder nicht erkannter Aufnahme die Bonzeilen der Engine mit Zone, Typ,
/// Betrag und Begründung (aus `debug.zeilen`). Nur für das KI-Set gedacht
/// (künstliche Bilder); für echte Belege nicht verwenden, weil der Text im
/// Bericht landet.
pub fn zeilen_diagnose(b: &KiBericht, ergebnisse: &BTreeMap<String, ReceiptResult>) -> String {
    let mut s = String::from("\n### Zeilendiagnose\n");
    for a in &b.aufnahmen {
        // Auch erkannte Widerspruchsfälle, wenn Positionen ohne Zuordnung
        // bleiben (K37–K40: Pfand ohne Namen).
        let auffaellig = a.falsch_gruen
            || (a.erwartet == Erwartet::Ok && !a.korrekt)
            || a.erkannt == Some(false)
            || !a.soll_ohne_ist.is_empty()
            || !a.ist_ohne_soll.is_empty();
        let Some(zeilen) = ergebnisse
            .get(&a.id)
            .and_then(|r| r.debug.as_ref())
            .and_then(|d| d.get("zeilen"))
            .and_then(|z| z.as_array())
        else {
            continue;
        };
        if !auffaellig {
            continue;
        }
        s.push_str(&format!(
            "\n<details><summary>{}</summary>\n\n| S. | Zone | Typ | Betrag | Text | Grund |\n|---|---|---|---|---|---|\n",
            a.id
        ));
        for z in zeilen {
            let feld = |k: &str| {
                z.get(k)
                    .and_then(|v| v.as_str())
                    .unwrap_or("")
                    .replace('|', "/")
            };
            s.push_str(&format!(
                "| {} | {} | {} | {} | `{}` | {} |\n",
                z.get("page").and_then(|v| v.as_u64()).unwrap_or(0),
                feld("zone"),
                feld("typ"),
                z.get("betrag")
                    .and_then(|v| v.as_i64())
                    .map(fmt_cents)
                    .unwrap_or_default(),
                feld("text").replace('`', "'"),
                feld("grund"),
            ));
        }
        s.push_str("\n</details>\n");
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
            bezahlt_cents: None,
            trinkgeld_cents: None,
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
    fn gruen_mit_anderen_namen_ist_kein_falsch_gruen() {
        // Beträge stimmen, die Namen sind anders geschrieben (Abkürzung,
        // OCR-Fehler im Namen): keine Prüfregel kann das sehen. Es zählt als
        // „Text abweichend“, nicht als gefährliches Falsch-grün.
        let mut erg = r(238, &[119, 119], Status::Ok);
        for it in &mut erg.items {
            it.name = "H-VOLLM. 3,5% 1L".into();
        }
        let b = bewerte(&a("K08", "n", Erwartet::Ok), Some(&erg));
        assert_eq!(b.positionen_ok, Some((0, 2)));
        assert_eq!(b.betraege_ok, Some((2, 2)));
        assert!(!b.korrekt && !b.falsch_gruen && b.gruen_text_abweichend);
        assert_eq!(b.soll_ohne_ist.len(), 2);
        assert_eq!(b.ist_ohne_soll[0].name, "H-VOLLM. 3,5% 1L");
        let m = Manifest {
            schema_version: 1,
            set: "ki-generiert".into(),
            aufnahmen: vec![a("K08", "n", Erwartet::Ok)],
        };
        let mut e = BTreeMap::new();
        e.insert("K08".to_string(), erg);
        let md = markdown(&bericht(&m, &e, "pipeline", "0.1.0"));
        assert!(md.contains("grün, Text abweichend"));
        assert!(md.contains("Positionen ohne Zuordnung"));
        assert!(md.contains("`H-VOLLM. 3,5% 1L`"));
    }

    #[test]
    fn gegenprobe_falscher_betrag_bei_gleicher_summe_bleibt_falsch_gruen() {
        // Zwei Beträge vertauscht verteilt (1,00 + 1,38 statt 1,19 + 1,19):
        // Summe stimmt, Beträge nicht – gefährlich.
        let b = bewerte(
            &a("K13", "n", Erwartet::Ok),
            Some(&r(238, &[100, 138], Status::Ok)),
        );
        assert_eq!(b.betraege_ok, Some((0, 2)));
        assert!(b.falsch_gruen && !b.gruen_text_abweichend);
        // Zusätzliche Position (Ist 3 statt 2) ist ebenfalls falsch-grün.
        let b = bewerte(
            &a("K13", "n", Erwartet::Ok),
            Some(&r(238, &[119, 119, 0], Status::Ok)),
        );
        assert!(b.falsch_gruen);
        // Falscher Händler bei richtigen Zahlen: nur Text.
        let mut erg = r(238, &[119, 119], Status::Ok);
        erg.store.name = Some("Ganz anders".into());
        let b = bewerte(&a("K03", "n", Erwartet::Ok), Some(&erg));
        assert!(!b.falsch_gruen && b.gruen_text_abweichend);
    }

    #[test]
    fn verschobene_namen_sind_falsch_gruen() {
        // KI-Set K08: gleiche Beträge, gleiche Namen, aber jeder Betrag beim
        // falschen Namen. Als Multimenge stimmen die Beträge, die Zuordnung nicht.
        let mut auf = a("K08", "n", Erwartet::Ok);
        auf.summe_cents = Some(334);
        auf.mwst.clear();
        auf.positionen = Some(vec![
            PositionSoll {
                name: "HAFERDRINK".into(),
                betrag_cents: 115,
                menge: None,
                typ: None,
            },
            PositionSoll {
                name: "TOFU NATUR".into(),
                betrag_cents: 219,
                menge: None,
                typ: None,
            },
        ]);
        let mut erg = r(334, &[115, 219], Status::Ok);
        erg.tax.clear();
        erg.items[0].name = "TOFU NATUR".into();
        erg.items[1].name = "".into();
        let b = bewerte(&auf, Some(&erg));
        assert_eq!(b.betraege_ok, Some((2, 2)));
        assert!(b.zuordnung_falsch && b.falsch_gruen && !b.gruen_text_abweichend);
        // Gegenprobe: richtige Zuordnung, nur ein Name anders geschrieben.
        erg.items[0].name = "HAFERDRINK NAT.".into();
        erg.items[1].name = "TOFU NATUR".into();
        let b = bewerte(&auf, Some(&erg));
        assert!(!b.zuordnung_falsch && !b.falsch_gruen && b.gruen_text_abweichend);
    }

    #[test]
    fn trinkgeld_und_bezahlt_werden_geprueft() {
        let mut auf = a("K48", "n", Erwartet::Ok);
        auf.bezahlt_cents = Some(338);
        auf.trinkgeld_cents = Some(100);
        let mut erg = r(238, &[119, 119], Status::NeedsReview);
        erg.payment = Some(receipt_core::receipt::Payment {
            card_cents: Some(338),
            tip_cents: Some(100),
            ..Default::default()
        });
        let b = bewerte(&auf, Some(&erg));
        assert_eq!(b.zahlung_ok, Some(true));
        assert!(b.korrekt);
        // Gegenprobe: Trinkgeld nicht erkannt → nicht korrekt.
        erg.payment.as_mut().unwrap().tip_cents = None;
        let b = bewerte(&auf, Some(&erg));
        assert_eq!(b.zahlung_ok, Some(false));
        assert!(!b.korrekt);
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
