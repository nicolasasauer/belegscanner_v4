//! Von der App aufrufbare Funktionen (flutter_rust_bridge).

use flutter_rust_bridge::frb;
use receipt_core::checks::{self, CheckInput};
use receipt_core::engine::{engine_by_id, EngineContext};
use receipt_core::lernen::{erkenne_mit_wissen as erkenne_mit_wissen_kern, pruefe_neu, Wissen};
use receipt_core::ocr::OcrDocument;
use receipt_core::receipt::{Item, ReceiptResult, Status, Store, Truth, RESULT_SCHEMA_VERSION};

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
    let ctx = EngineContext {
        today: heute,
        ..Default::default()
    };
    let ergebnis = if engine == PLATZHALTER {
        platzhalter(&ocr, &ctx)
    } else {
        let e = engine_by_id(&engine).ok_or_else(|| format!("unbekannte Engine: {engine}"))?;
        e.recognize(&ocr, &ctx)
    };
    serde_json::to_string(&ergebnis).map_err(|e| format!("Ergebnis nicht serialisierbar: {e}"))
}

/// Erkennt einen Beleg mit gelerntem Wissen (Wörterbuch, Händler-Vorlage),
/// siehe `receipt_core::lernen`. `wissen_json` ist das gespeicherte Wissen
/// der App (leer: `{}`).
pub fn erkenne_mit_wissen(
    ocr_json: String,
    engine: String,
    heute: Option<String>,
    wissen_json: String,
) -> Result<String, String> {
    let ocr: OcrDocument =
        serde_json::from_str(&ocr_json).map_err(|e| format!("OCR-JSON ungültig: {e}"))?;
    let wissen: Wissen =
        serde_json::from_str(&wissen_json).map_err(|e| format!("Wissen-JSON ungültig: {e}"))?;
    let e = engine_by_id(&engine).ok_or_else(|| format!("unbekannte Engine: {engine}"))?;
    let ctx = EngineContext {
        today: heute,
        ..Default::default()
    };
    let r = erkenne_mit_wissen_kern(e.as_ref(), &ocr, &ctx, &wissen);
    serde_json::to_string(&r).map_err(|e| format!("Ergebnis nicht serialisierbar: {e}"))
}

/// Prüft ein vom Nutzer korrigiertes Ergebnis neu (alle Prüfregeln, Status).
/// So rechnen Abgleich und Markierungen nach jeder Änderung mit denselben
/// Regeln wie die Erkennung.
pub fn pruefe(result_json: String, heute: Option<String>) -> Result<String, String> {
    let mut r: ReceiptResult =
        serde_json::from_str(&result_json).map_err(|e| format!("Ergebnis-JSON ungültig: {e}"))?;
    pruefe_neu(&mut r, heute.as_deref());
    serde_json::to_string(&r).map_err(|e| format!("Ergebnis nicht serialisierbar: {e}"))
}

/// Lernt aus einem bestätigten Beleg und liefert das neue Wissen.
/// `erkannt_json` und `bestaetigt_json` sind Listen von Positionen (Format
/// wie `items` im Ergebnis).
pub fn lerne(
    wissen_json: String,
    markt: String,
    erkannt_json: String,
    bestaetigt_json: String,
) -> Result<String, String> {
    let mut wissen: Wissen =
        serde_json::from_str(&wissen_json).map_err(|e| format!("Wissen-JSON ungültig: {e}"))?;
    let erkannt: Vec<Item> =
        serde_json::from_str(&erkannt_json).map_err(|e| format!("Positionen ungültig: {e}"))?;
    let bestaetigt: Vec<Item> =
        serde_json::from_str(&bestaetigt_json).map_err(|e| format!("Positionen ungültig: {e}"))?;
    wissen.lerne(&markt, &erkannt, &bestaetigt);
    serde_json::to_string(&wissen).map_err(|e| format!("Wissen nicht serialisierbar: {e}"))
}

/// Soll (`schemas/truth.schema.json`) aus einem Ergebnis, z. B. dem vom
/// Nutzer bestätigten Stand, für den Feedback-Export („Erkennung melden“).
/// Mit der OCR (`ocr_json`) bekommt jede Position ihre Bildstelle.
pub fn soll_aus_ergebnis(
    result_json: String,
    ocr_json: Option<String>,
    hinweis: Option<String>,
) -> Result<String, String> {
    let r: ReceiptResult =
        serde_json::from_str(&result_json).map_err(|e| format!("Ergebnis-JSON ungültig: {e}"))?;
    let ocr: Option<OcrDocument> = ocr_json
        .map(|o| serde_json::from_str(&o).map_err(|e| format!("OCR-JSON ungültig: {e}")))
        .transpose()?;
    let soll = Truth::aus_ergebnis(&r, ocr.as_ref(), hinweis);
    serde_json::to_string_pretty(&soll).map_err(|e| format!("Soll nicht serialisierbar: {e}"))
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
    fn soll_aus_ergebnis_ueber_die_bruecke() {
        let ocr = include_str!("../../../testbons/kuenstlich/K001-flach/ocr.json");
        let ergebnis = erkenne(ocr.into(), "pipeline".into(), None).unwrap();
        let r: ReceiptResult = serde_json::from_str(&ergebnis).unwrap();
        let soll: Truth = serde_json::from_str(
            &soll_aus_ergebnis(
                ergebnis.clone(),
                Some(ocr.into()),
                Some("aus der App".into()),
            )
            .unwrap(),
        )
        .unwrap();
        // Jede Position einzeln, mit Bildstelle, Beträge unverändert.
        assert_eq!(soll.items.len(), r.items.len());
        assert!(soll.items.iter().all(|i| i.source.is_some()));
        assert_eq!(
            soll.items
                .iter()
                .map(|i| i.amount_cents)
                .collect::<Vec<_>>(),
            r.items.iter().map(|i| i.amount_cents).collect::<Vec<_>>()
        );
        assert_eq!(soll.total_cents, r.total_cents.unwrap());
        assert_eq!(soll.note.as_deref(), Some("aus der App"));
        assert!(!soll.holdout);
        // Ohne OCR keine Bildstelle; Gegenprobe: kaputtes JSON ist ein Fehler.
        let ohne: Truth =
            serde_json::from_str(&soll_aus_ergebnis(ergebnis, None, None).unwrap()).unwrap();
        assert!(ohne.items.iter().all(|i| i.source.is_none()));
        assert!(soll_aus_ergebnis("{".into(), None, None).is_err());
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
    fn lernen_und_neu_pruefen_ueber_die_bruecke() {
        let ocr = include_str!("../../../testbons/kuenstlich/K001-flach/ocr.json");
        let r: ReceiptResult = serde_json::from_str(
            &erkenne_mit_wissen(ocr.into(), "pipeline".into(), None, "{}".into()).unwrap(),
        )
        .unwrap();
        assert_eq!(r.status, Status::Ok);
        // Nutzer löscht eine Position: die Summe geht nicht mehr auf.
        let mut geaendert = r.clone();
        let weg = geaendert.items.remove(0);
        let neu: ReceiptResult = serde_json::from_str(
            &pruefe(serde_json::to_string(&geaendert).unwrap(), None).unwrap(),
        )
        .unwrap();
        assert_eq!(neu.status, Status::NeedsReview);
        assert!(neu.checks.iter().any(|c| c.name == "sum" && c.failed()));
        // Gelernt: die gelöschte Zeile ist bei diesem Markt kein Artikel.
        let w = lerne(
            "{}".into(),
            r.store.name.clone().unwrap(),
            serde_json::to_string(&r.items).unwrap(),
            serde_json::to_string(&geaendert.items).unwrap(),
        )
        .unwrap();
        let w: Wissen = serde_json::from_str(&w).unwrap();
        assert_eq!(
            w.vorlagen[0].kein_artikel,
            vec![receipt_core::text::normalize_name(&weg.name)]
        );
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
        assert!(pruefe("{".into(), None)
            .unwrap_err()
            .contains("Ergebnis-JSON"));
        assert!(
            erkenne_mit_wissen(LEER.into(), "pipeline".into(), None, "x".into())
                .unwrap_err()
                .contains("Wissen-JSON")
        );
    }
}
