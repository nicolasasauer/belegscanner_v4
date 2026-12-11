//! `receipt-core`: Kern des Belegscanners.
//!
//! - [`ocr`]: aufgezeichnete OCR (ML Kit) mit Wörtern, Zeilen und Boxen
//! - [`receipt`]: Beleg-Ergebnis einer Engine und Soll-Ergebnis (`truth.json`)
//! - [`checks`]: Prüfregeln aus Konzept 3.8 als reine Funktionen
//! - [`engine`]: Engine-Schnittstelle, Grounding für Zeilen-Beschrifter
//! - [`engines`]: eingebaute Engines (Grundmessung `baseline-akt`)
//! - [`stufe`]: stärkere Stufe (KI als Zeilen-Beschrifter): Protokoll, Prüfung, Wahl
//! - [`rows`], [`text`]: Bonzeilen aus Koordinaten, Zahlen-Normalisierung
//!
//! Lizenz: MIT OR Apache-2.0.

pub mod checks;
pub mod engine;
pub mod engines;
pub mod ketten;
pub mod lernen;
pub mod ocr;
pub mod pipeline;
pub mod receipt;
pub mod rows;
pub mod stufe;
pub mod text;
