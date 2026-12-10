//! `receipt-bridge`: die schmale Schnittstelle der App zum Rust-Kern.
//!
//! Konzept 12: „OCR-Zeilen rein, Ergebnis mit Prüfungen raus“. Über die
//! Brücke gehen nur JSON-Texte in den Formaten aus `schemas/`
//! (`ocr.schema.json` rein, `result.schema.json` raus). So bleibt die
//! Schnittstelle stabil, auch wenn der Kern wächst, und `bench` misst
//! genau dasselbe Format, das die App speichert.
//!
//! Die Dart-Seite erzeugt `flutter_rust_bridge_codegen` aus [`api`]
//! (Ausgabe in `app/lib/kern/rust/`).

pub mod api;
mod frb_generated;
