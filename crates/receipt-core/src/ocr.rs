//! OCR-Eingabe: die aufgezeichnete Ausgabe von ML Kit Text Recognition v2
//! (Blöcke, Zeilen, Wörter mit Boxen und Konfidenz), eine Datei je Beleg.
//!
//! Format und Schema: `schemas/ocr.schema.json`, Doku in `docs/FORMATE.md`.

use serde::{Deserialize, Serialize};

/// Aktuelle Version des OCR-Formats.
pub const OCR_SCHEMA_VERSION: u32 = 1;

/// Achsenparallele Box in Bildpixeln (links, oben, rechts, unten).
#[derive(Debug, Clone, Copy, PartialEq, Serialize, Deserialize, Default)]
pub struct BBox {
    pub left: f64,
    pub top: f64,
    pub right: f64,
    pub bottom: f64,
}

impl BBox {
    pub fn new(left: f64, top: f64, right: f64, bottom: f64) -> Self {
        Self {
            left,
            top,
            right,
            bottom,
        }
    }
    pub fn width(&self) -> f64 {
        self.right - self.left
    }
    pub fn height(&self) -> f64 {
        self.bottom - self.top
    }
    pub fn center_x(&self) -> f64 {
        (self.left + self.right) / 2.0
    }
    pub fn center_y(&self) -> f64 {
        (self.top + self.bottom) / 2.0
    }
    /// Kleinste Box, die beide umschließt.
    pub fn union(&self, o: &BBox) -> BBox {
        BBox::new(
            self.left.min(o.left),
            self.top.min(o.top),
            self.right.max(o.right),
            self.bottom.max(o.bottom),
        )
    }
    pub fn contains_point(&self, x: f64, y: f64) -> bool {
        x >= self.left && x <= self.right && y >= self.top && y <= self.bottom
    }
}

/// Eckpunkt (für gedrehte Boxen, wie ML Kit `cornerPoints`).
#[derive(Debug, Clone, Copy, PartialEq, Serialize, Deserialize)]
pub struct Point {
    pub x: f64,
    pub y: f64,
}

/// Herkunft der Aufzeichnung.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize, Default)]
pub struct OcrSource {
    /// z. B. `mlkit-text-recognition-v2` oder `simuliert` (Generator).
    pub engine: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub engine_version: Option<String>,
    /// Gerät oder Emulator, z. B. `emulator-api34-x86_64`.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub device: Option<String>,
    /// Zeitpunkt der Aufzeichnung (ISO 8601).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub recorded_at: Option<String>,
}

/// Ein Wort (ML Kit `Text.Element`).
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct OcrWord {
    pub id: String,
    pub text: String,
    pub bbox: BBox,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub corners: Option<Vec<Point>>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub confidence: Option<f64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub angle: Option<f64>,
}

/// Eine Zeile, wie ML Kit sie liefert (`Text.Line`). Achtung: Das ist nicht
/// die Bonzeile. ML Kit trennt zweispaltige Bons oft in Namen- und
/// Preisblöcke; die Bonzeilen bildet erst die Engine.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct OcrLine {
    pub id: String,
    pub text: String,
    pub bbox: BBox,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub corners: Option<Vec<Point>>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub confidence: Option<f64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub angle: Option<f64>,
    #[serde(default)]
    pub words: Vec<OcrWord>,
}

/// Ein Textblock (`Text.TextBlock`).
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct OcrBlock {
    pub id: String,
    pub bbox: BBox,
    pub lines: Vec<OcrLine>,
}

/// Eine Seite (ein Foto). Lange Bons haben mehrere Seiten.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct OcrPage {
    /// 0-basiert.
    pub index: u32,
    pub width: u32,
    pub height: u32,
    /// Dateiname des Bildes relativ zum Fallordner, falls vorhanden.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub image: Option<String>,
    pub blocks: Vec<OcrBlock>,
}

/// Die ganze OCR-Aufzeichnung eines Belegs.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct OcrDocument {
    pub schema_version: u32,
    /// Fall-ID, gleich dem Ordnernamen.
    pub receipt_id: String,
    pub source: OcrSource,
    pub pages: Vec<OcrPage>,
}

impl OcrDocument {
    /// Alle Zeilen in Dateireihenfolge, mit Seitenindex.
    pub fn lines(&self) -> impl Iterator<Item = (u32, &OcrLine)> {
        self.pages.iter().flat_map(|p| {
            p.blocks
                .iter()
                .flat_map(move |b| b.lines.iter().map(move |l| (p.index, l)))
        })
    }

    /// Zeile über ihre ID suchen.
    pub fn line(&self, id: &str) -> Option<(u32, &OcrLine)> {
        self.lines().find(|(_, l)| l.id == id)
    }

    /// Box einer Zeilen- oder Wort-ID.
    pub fn bbox_of(&self, id: &str) -> Option<(u32, BBox)> {
        for (page, line) in self.lines() {
            if line.id == id {
                return Some((page, line.bbox));
            }
            if let Some(w) = line.words.iter().find(|w| w.id == id) {
                return Some((page, w.bbox));
            }
        }
        None
    }
}
