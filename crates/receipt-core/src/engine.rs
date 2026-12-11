//! Engine-Schnittstelle.
//!
//! Eine Engine macht aus einer OCR-Aufzeichnung ein [`ReceiptResult`].
//! Lokale Engines implementieren [`Engine`] und laufen in `bench run`
//! direkt. Cloud- oder VLM-Engines (ab M5) laufen außerhalb, etwa im
//! Cloudflare Worker, und liefern Ergebnis-JSON nach
//! `schemas/result.schema.json`; `bench score` bewertet jedes
//! Ergebnisverzeichnis gleich, egal woher es kommt.
//!
//! Für die stärkere Stufe aus Konzept 3.10 („KI als Zeilen-Beschrifter“)
//! legt [`LabeledItem`] das Ausgabeformat fest und [`items_from_labels`]
//! prüft das Grounding: Jede Position braucht Quellzeilen, jede Zeilen-ID
//! darf höchstens einmal vorkommen, der Betrag muss in den Zeilen stehen.

use std::collections::HashSet;

use serde::{Deserialize, Serialize};

use crate::ocr::OcrDocument;
use crate::receipt::{Item, ItemType, ReceiptResult, Unit};
use crate::text;

/// Laufzeitangaben für eine Engine.
#[derive(Debug, Clone, Default)]
pub struct EngineContext {
    /// Heutiges Datum `JJJJ-MM-TT` (für die Plausibilitätsprüfung).
    pub today: Option<String>,
    /// Händler-Vorlage der Kette (aus [`crate::lernen`]), wenn aktiv.
    pub vorlage: Option<crate::lernen::Vorlage>,
}

/// Eine Erkennungs-Engine.
pub trait Engine: Send + Sync {
    /// Kurzname, z. B. `baseline-akt`.
    fn id(&self) -> &'static str;
    fn version(&self) -> &'static str;
    fn recognize(&self, ocr: &OcrDocument, ctx: &EngineContext) -> ReceiptResult;
}

/// Alle eingebauten Engines.
pub fn builtin_engines() -> Vec<Box<dyn Engine>> {
    vec![
        Box::new(crate::engines::baseline_akt::BaselineAkt),
        Box::new(crate::pipeline::Pipeline),
    ]
}

/// Engine über ihren Kurznamen.
pub fn engine_by_id(id: &str) -> Option<Box<dyn Engine>> {
    builtin_engines().into_iter().find(|e| e.id() == id)
}

/// Eine Position, wie ein Zeilen-Beschrifter (VLM) sie liefern muss.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct LabeledItem {
    #[serde(rename = "type")]
    pub item_type: ItemType,
    pub line_ids: Vec<String>,
    pub name: String,
    #[serde(default)]
    pub qty: Option<f64>,
    #[serde(default)]
    pub unit: Option<Unit>,
    #[serde(default)]
    pub unit_price_cents: Option<i64>,
    pub amount_cents: i64,
    #[serde(default)]
    pub tax_code: Option<String>,
}

/// Verstoß gegen die Grounding-Regeln.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum GroundingError {
    NoLines(usize),
    UnknownLine(usize, String),
    LineReused(usize, String),
    AmountNotInLines(usize, i64),
}

/// Prüft die Ausgabe eines Zeilen-Beschrifters gegen die OCR und macht
/// Positionen daraus. Schlägt bei jedem Verstoß fehl, statt still zu
/// reparieren.
pub fn items_from_labels(
    ocr: &OcrDocument,
    labels: &[LabeledItem],
) -> Result<Vec<Item>, Vec<GroundingError>> {
    let mut used = HashSet::new();
    let mut errors = vec![];
    let mut items = vec![];
    for (i, l) in labels.iter().enumerate() {
        if l.line_ids.is_empty() {
            errors.push(GroundingError::NoLines(i));
            continue;
        }
        let mut texts = vec![];
        for id in &l.line_ids {
            match ocr.line(id) {
                None => errors.push(GroundingError::UnknownLine(i, id.clone())),
                Some((_, line)) => texts.push(text::normalize_numbers(&line.text)),
            }
            if !used.insert(id.clone()) {
                errors.push(GroundingError::LineReused(i, id.clone()));
            }
        }
        let found = texts
            .iter()
            .flat_map(|t| text::all_amounts(t))
            .any(|a| a.abs() == l.amount_cents.abs());
        if !found {
            errors.push(GroundingError::AmountNotInLines(i, l.amount_cents));
        }
        items.push(Item {
            item_type: l.item_type,
            name: l.name.clone(),
            qty: l.qty,
            unit: l.unit,
            unit_price_cents: l.unit_price_cents,
            amount_cents: l.amount_cents,
            tax_code: l.tax_code.clone(),
            source_line_ids: l.line_ids.clone(),
            confidence: None,
        });
    }
    if errors.is_empty() {
        Ok(items)
    } else {
        Err(errors)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::ocr::*;

    fn doc() -> OcrDocument {
        let l = |id: &str, t: &str| OcrLine {
            id: id.into(),
            text: t.into(),
            bbox: BBox::default(),
            corners: None,
            confidence: None,
            angle: None,
            words: vec![],
        };
        OcrDocument {
            schema_version: 1,
            receipt_id: "t".into(),
            source: OcrSource::default(),
            pages: vec![OcrPage {
                index: 0,
                width: 1,
                height: 1,
                image: None,
                blocks: vec![OcrBlock {
                    id: "b".into(),
                    bbox: BBox::default(),
                    lines: vec![l("L1", "MILCH 1,19 A"), l("L2", "MILCH 1,19 A")],
                }],
            }],
        }
    }

    fn label(ids: &[&str], amount: i64) -> LabeledItem {
        LabeledItem {
            item_type: ItemType::Article,
            line_ids: ids.iter().map(|s| s.to_string()).collect(),
            name: "MILCH".into(),
            qty: None,
            unit: None,
            unit_price_cents: None,
            amount_cents: amount,
            tax_code: None,
        }
    }

    #[test]
    fn grounding() {
        let d = doc();
        assert_eq!(
            items_from_labels(&d, &[label(&["L1"], 119), label(&["L2"], 119)])
                .unwrap()
                .len(),
            2
        );
        let e = items_from_labels(&d, &[label(&["L1"], 238)]).unwrap_err();
        assert_eq!(e, vec![GroundingError::AmountNotInLines(0, 238)]);
        let e = items_from_labels(&d, &[label(&["L1"], 119), label(&["L1"], 119)]).unwrap_err();
        assert!(e.contains(&GroundingError::LineReused(1, "L1".into())));
        let e = items_from_labels(&d, &[label(&["X"], 119)]).unwrap_err();
        assert!(e.contains(&GroundingError::UnknownLine(0, "X".into())));
    }

    #[test]
    fn engines_gefunden() {
        assert!(engine_by_id("baseline-akt").is_some());
        assert!(engine_by_id("gibt-es-nicht").is_none());
    }
}
