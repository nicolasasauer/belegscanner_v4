//! Von der App aufrufbare Funktionen (flutter_rust_bridge).

use flutter_rust_bridge::frb;
use receipt_core::checks::{self, CheckInput};
use receipt_core::engine::{engine_by_id, EngineContext};
use receipt_core::ocr::OcrDocument;
use receipt_core::receipt::{ReceiptResult, Status, Store, RESULT_SCHEMA_VERSION};

/// Kurzname des Platzhalter-Laufs aus M1 (keine Erkennung, nur Prüfungen).
pub const PLATZHALTER: &str = "platzhalter";

/// Version des Kerns (gleich der Workspace-Version).
#[frb(sync)]
pub fn kern_version() -> String {
    env!("CARGO_PKG_VERSION").to_string()
}

/// Kurznamen aller Engines, die [`erkenne`] kennt.
#[frb(sync)]
pub fn engines() -> Vec<String> {
    let mut v: Vec<String> = receipt_core::engine::builtin_engines()
        .iter()
        .map(|e| e.id().to_string())
        .collect();
    v.push(PLATZHALTER.to_string());
    v
}

/// Erkennt einen Beleg.
///
/// - `ocr_json`: OCR-Aufzeichnung nach `schemas/ocr.schema.json`
/// - `engine`: Kurzname, z. B. `baseline-akt` oder `platzhalter`
/// - `heute`: heutiges Datum `JJJJ-MM-TT` für die Plausibilitätsprüfung
///
/// Liefert das Ergebnis nach `schemas/result.schema.json`, immer mit den
/// Prüfungen. Fehler (ungültiges JSON, unbekannte Engine) kommen als Text
/// zurück, nie als Absturz.
pub fn erkenne(ocr_json: String, engine: String, heute: Option<String>) -> Result<String, String> {
    let ocr: OcrDocument =
        serde_json::from_str(&ocr_json).map_err(|e| format!("OCR-JSON ungültig: {e}"))?;
    let ctx = EngineContext { today: heute };
    let ergebnis = if engine == PLATZHALTER {
        platzhalter(&ocr, &ctx)
    } else {
        let e = engine_by_id(&engine).ok_or_else(|| format!("unbekannte Engine: {engine}"))?;
        e.recognize(&ocr, &ctx)
    };
    serde_json::to_string(&ergebnis).map_err(|e| format!("Ergebnis nicht serialisierbar: {e}"))
}

/// Platzhalter-Lauf (M1): erkennt nichts, lässt aber alle Prüfregeln
/// laufen. Der Beleg landet damit ehrlich in „Braucht Blick“, bis die
/// Pipeline (M2) da ist.
fn platzhalter(ocr: &OcrDocument, ctx: &EngineContext) -> ReceiptResult {
    let checks = checks::run_all(&CheckInput {
        today: ctx.today.as_deref(),
        ..Default::default()
    });
    ReceiptResult {
        schema_version: RESULT_SCHEMA_VERSION,
        receipt_id: ocr.receipt_id.clone(),
        engine: PLATZHALTER.to_string(),
        engine_version: kern_version(),
        store: Store::default(),
        date: None,
        time: None,
        currency: None,
        total_cents: None,
        tax: vec![],
        payment: None,
        items: vec![],
        checks,
        status: Status::NeedsReview,
        runtime_ms: None,
        cost_micro_eur: Some(0),
        debug: None,
    }
}

#[frb(init)]
pub fn init_app() {
    flutter_rust_bridge::setup_default_user_utils();
}

#[cfg(test)]
mod tests {
    use super::*;

    const LEER: &str = r#"{"schema_version":1,"receipt_id":"t","source":{"engine":"test"},
        "pages":[{"index":0,"width":100,"height":200,"blocks":[]}]}"#;

    #[test]
    fn platzhalter_liefert_pruefungen_und_braucht_blick() {
        let out = erkenne(LEER.into(), PLATZHALTER.into(), Some("2026-12-10".into())).unwrap();
        let r: ReceiptResult = serde_json::from_str(&out).unwrap();
        assert_eq!(r.engine, PLATZHALTER);
        assert_eq!(r.status, Status::NeedsReview);
        assert!(r.items.is_empty());
        assert!(r.checks.iter().any(|c| c.name == "sum"));
        // Gegenprobe: ein Beleg ohne Summe ist nie grün.
        assert!(!checks::all_green(&r.checks));
    }

    #[test]
    fn baseline_ueber_die_bruecke() {
        let ocr = include_str!("../../../testbons/kuenstlich/K001-flach/ocr.json");
        let out = erkenne(ocr.into(), "baseline-akt".into(), None).unwrap();
        let r: ReceiptResult = serde_json::from_str(&out).unwrap();
        assert_eq!(r.engine, "baseline-akt");
        assert!(!r.items.is_empty());
    }

    #[test]
    fn fehler_kommen_als_text() {
        assert!(erkenne("kein json".into(), PLATZHALTER.into(), None)
            .unwrap_err()
            .contains("OCR-JSON"));
        assert!(erkenne(LEER.into(), "gibt-es-nicht".into(), None)
            .unwrap_err()
            .contains("unbekannte Engine"));
        assert!(engines().contains(&"baseline-akt".to_string()));
    }
}
