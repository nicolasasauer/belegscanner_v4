//! Bonzeilen aus OCR-Zeilen bilden.
//!
//! Portiert aus auto-kosten-tracker (`ocr_layout.dart`, `rowsFromBoxes`):
//! Was auf gleicher Höhe liegt, ist eine Bonzeile, von links nach rechts
//! gelesen. ML Kit liefert zweispaltige Bons oft als getrennte Blöcke (erst
//! alle Namen, dann alle Preise); so stehen „SUMME“ und „71,77“ wieder
//! zusammen. Ein Rahmen gehört zur Zeile, wenn seine Mitte innerhalb der
//! Höhe der Zeile liegt (mit 20 % Spielraum seiner eigenen Höhe).

use serde::Serialize;

use crate::ocr::{BBox, OcrDocument};

/// Ein Teil einer Bonzeile (eine ML-Kit-Zeile).
#[derive(Debug, Clone, Serialize)]
pub struct RowPart {
    pub id: String,
    pub text: String,
    pub bbox: BBox,
}

/// Eine Bonzeile.
#[derive(Debug, Clone, Serialize)]
pub struct Row {
    pub page: u32,
    pub parts: Vec<RowPart>,
}

impl Row {
    pub fn text(&self) -> String {
        self.parts
            .iter()
            .map(|p| p.text.trim())
            .filter(|t| !t.is_empty())
            .collect::<Vec<_>>()
            .join(" ")
    }
    pub fn line_ids(&self) -> Vec<String> {
        self.parts.iter().map(|p| p.id.clone()).collect()
    }
    pub fn bbox(&self) -> BBox {
        self.parts
            .iter()
            .map(|p| p.bbox)
            .reduce(|a, b| a.union(&b))
            .unwrap_or_default()
    }
}

/// Bildet die Bonzeilen je Seite, Seiten nacheinander.
pub fn rows_from_document(doc: &OcrDocument) -> Vec<Row> {
    let mut out = vec![];
    for page in &doc.pages {
        let mut parts: Vec<RowPart> = page
            .blocks
            .iter()
            .flat_map(|b| b.lines.iter())
            .map(|l| RowPart {
                id: l.id.clone(),
                text: l.text.clone(),
                bbox: l.bbox,
            })
            .collect();
        parts.sort_by(|a, b| a.bbox.center_y().total_cmp(&b.bbox.center_y()));
        let mut rows: Vec<Vec<RowPart>> = vec![];
        for p in parts {
            match rows.last_mut() {
                Some(row) if same_row(row, &p) => row.push(p),
                _ => rows.push(vec![p]),
            }
        }
        for mut r in rows {
            r.sort_by(|a, b| a.bbox.left.total_cmp(&b.bbox.left));
            let row = Row {
                page: page.index,
                parts: r,
            };
            if !row.text().is_empty() {
                out.push(row);
            }
        }
    }
    out
}

fn same_row(row: &[RowPart], b: &RowPart) -> bool {
    let top = row.iter().map(|r| r.bbox.top).fold(f64::INFINITY, f64::min);
    let bottom = row
        .iter()
        .map(|r| r.bbox.bottom)
        .fold(f64::NEG_INFINITY, f64::max);
    let slack = b.bbox.height() * 0.2;
    let cy = b.bbox.center_y();
    cy >= top - slack && cy <= bottom + slack
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::ocr::*;

    fn line(id: &str, text: &str, l: f64, t: f64, r: f64, b: f64) -> OcrLine {
        OcrLine {
            id: id.into(),
            text: text.into(),
            bbox: BBox::new(l, t, r, b),
            corners: None,
            confidence: None,
            angle: None,
            words: vec![],
        }
    }

    #[test]
    fn zwei_spalten_werden_eine_zeile() {
        let doc = OcrDocument {
            schema_version: 1,
            receipt_id: "t".into(),
            source: OcrSource::default(),
            pages: vec![OcrPage {
                index: 0,
                width: 600,
                height: 400,
                image: None,
                blocks: vec![
                    OcrBlock {
                        id: "b0".into(),
                        bbox: BBox::new(10.0, 10.0, 200.0, 60.0),
                        lines: vec![
                            line("a", "MILCH", 10.0, 10.0, 100.0, 30.0),
                            line("b", "MILCH", 10.0, 40.0, 100.0, 60.0),
                        ],
                    },
                    OcrBlock {
                        id: "b1".into(),
                        bbox: BBox::new(400.0, 11.0, 500.0, 62.0),
                        lines: vec![
                            line("c", "1,19", 400.0, 11.0, 500.0, 31.0),
                            line("d", "1,19", 400.0, 42.0, 500.0, 62.0),
                        ],
                    },
                ],
            }],
        };
        let rows = rows_from_document(&doc);
        assert_eq!(rows.len(), 2, "gleiche Zeilen bleiben getrennt");
        assert_eq!(rows[0].text(), "MILCH 1,19");
        assert_eq!(rows[0].line_ids(), vec!["a", "c"]);
        assert_eq!(rows[1].line_ids(), vec!["b", "d"]);
    }
}
