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

/// Stärkere Stufe (Konzept 3.10): Braucht dieses Ergebnis sie? Nur wenn es
/// nicht grün ist.
pub fn stufe_noetig(result_json: String) -> Result<bool, String> {
    let r: ReceiptResult =
        serde_json::from_str(&result_json).map_err(|e| format!("Ergebnis-JSON ungültig: {e}"))?;
    Ok(receipt_core::stufe::braucht_stufe(&r))
}

/// Anfrage an einen Zeilen-Beschrifter (`schemas/stufe-anfrage.schema.json`)
/// aus OCR und lokalem Ergebnis.
pub fn stufe_anfrage(ocr_json: String, result_json: String) -> Result<String, String> {
    let ocr: OcrDocument =
        serde_json::from_str(&ocr_json).map_err(|e| format!("OCR-JSON ungültig: {e}"))?;
    let r: ReceiptResult =
        serde_json::from_str(&result_json).map_err(|e| format!("Ergebnis-JSON ungültig: {e}"))?;
    serde_json::to_string(&receipt_core::stufe::baue_anfrage(&ocr, &r))
        .map_err(|e| format!("Anfrage nicht serialisierbar: {e}"))
}

/// Prüft die Antwort eines Zeilen-Beschrifters (Grounding, alle
/// Prüfregeln) und liefert das gewählte Ergebnis: das mit mehr bestandenen
/// Prüfungen, bei Gleichstand oder Verstößen das lokale. Wahl und Verstöße
/// stehen in `debug.stufe`. Nur kaputtes JSON ist ein Fehler.
pub fn stufe_anwenden(
    ocr_json: String,
    anfrage_json: String,
    antwort_json: String,
    result_json: String,
    heute: Option<String>,
) -> Result<String, String> {
    use receipt_core::stufe::{mit_antwort, Anfrage, Antwort};
    let ocr: OcrDocument =
        serde_json::from_str(&ocr_json).map_err(|e| format!("OCR-JSON ungültig: {e}"))?;
    let anfrage: Anfrage =
        serde_json::from_str(&anfrage_json).map_err(|e| format!("Anfrage ungültig: {e}"))?;
    let antwort: Antwort =
        serde_json::from_str(&antwort_json).map_err(|e| format!("Antwort ungültig: {e}"))?;
    let lokal: ReceiptResult =
        serde_json::from_str(&result_json).map_err(|e| format!("Ergebnis-JSON ungültig: {e}"))?;
    let (r, _) = mit_antwort(&ocr, &anfrage, &antwort, &lokal, heute.as_deref());
    serde_json::to_string(&r).map_err(|e| format!("Ergebnis nicht serialisierbar: {e}"))
}

/// Antwort der Attrappe (ohne Netz, ohne Modell): beschriftet so, wie das
/// lokale Ergebnis die Zeilen verstanden hat.
pub fn stufe_attrappe(anfrage_json: String, result_json: String) -> Result<String, String> {
    use receipt_core::stufe::{attrappe, Anfrage};
    let anfrage: Anfrage =
        serde_json::from_str(&anfrage_json).map_err(|e| format!("Anfrage ungültig: {e}"))?;
    let r: ReceiptResult =
        serde_json::from_str(&result_json).map_err(|e| format!("Ergebnis-JSON ungültig: {e}"))?;
    serde_json::to_string(&attrappe(&anfrage, &r))
        .map_err(|e| format!("Antwort nicht serialisierbar: {e}"))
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
    fn stufe_ueber_die_bruecke() {
        let ocr = include_str!("../../../testbons/kuenstlich/K001-flach/ocr.json");
        let gut = erkenne(ocr.into(), "pipeline".into(), None).unwrap();
        assert!(!stufe_noetig(gut.clone()).unwrap());
        // Lokal fehlt eine Position: die Stufe wird gebraucht.
        let mut schwach: ReceiptResult = serde_json::from_str(&gut).unwrap();
        schwach.items.remove(0);
        let schwach = pruefe(serde_json::to_string(&schwach).unwrap(), None).unwrap();
        assert!(stufe_noetig(schwach.clone()).unwrap());
        // Antwort der Attrappe des vollständigen Ergebnisses: die Stufe gilt.
        let anfrage = stufe_anfrage(ocr.into(), schwach.clone()).unwrap();
        let antwort = stufe_attrappe(anfrage.clone(), gut).unwrap();
        let r: ReceiptResult = serde_json::from_str(
            &stufe_anwenden(ocr.into(), anfrage.clone(), antwort, schwach.clone(), None).unwrap(),
        )
        .unwrap();
        assert_eq!(r.status, Status::Ok);
        assert_eq!(r.debug.unwrap()["stufe"]["wahl"], "stufe");
        // Gegenprobe: kaputte Antwort ist ein Fehler, eine erfundene bleibt lokal.
        assert!(stufe_anwenden(
            ocr.into(),
            anfrage.clone(),
            "{".into(),
            schwach.clone(),
            None
        )
        .is_err());
        let erfunden = r#"{"schema_version":1,"modell":"x","positionen":[{"type":"article","line_ids":["Z1"],"name":"X","amount_cents":4711}]}"#;
        let r: ReceiptResult = serde_json::from_str(
            &stufe_anwenden(ocr.into(), anfrage, erfunden.into(), schwach, None).unwrap(),
        )
        .unwrap();
        assert_eq!(r.debug.unwrap()["stufe"]["wahl"], "lokal");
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
