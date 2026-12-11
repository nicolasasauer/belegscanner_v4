//! Messlauf für das KI-Set, Ende zu Ende mit künstlichen Testbons als
//! Stellvertreter (die KI-Bilder selbst liegen nur im privaten Repo).

use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

fn wurzel() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../..")
}

fn kopiere_ocr(fall: &str, ziel: &Path, id: &str, aendern: impl Fn(String) -> String) {
    let quelle = wurzel()
        .join("testbons/kuenstlich")
        .join(fall)
        .join("ocr.json");
    let dir = ziel.join(id);
    fs::create_dir_all(&dir).unwrap();
    fs::write(
        dir.join("ocr.json"),
        aendern(fs::read_to_string(quelle).unwrap()),
    )
    .unwrap();
}

#[test]
fn ki_messlauf_ende_zu_ende() {
    let tmp = std::env::temp_dir().join(format!("ki_set_{}", std::process::id()));
    let _ = fs::remove_dir_all(&tmp);
    let faelle = tmp.join("faelle");
    // a/b-Paar: derselbe Bon flach und fotografiert.
    kopiere_ocr("K001-flach", &faelle, "K21", |s| s);
    kopiere_ocr("K001-foto", &faelle, "K22", |s| s);
    // Widerspruch: die gedruckte Summe passt nicht zu den Positionen.
    kopiere_ocr("K001-flach", &faelle, "K01", |s| {
        s.replacen("\"9,95\"", "\"9,99\"", 1)
    });
    // K02 hat keine OCR (nicht gelesen).
    let manifest = tmp.join("erwartet.json");
    fs::write(
        &manifest,
        r#"{"schema_version": 1, "set": "ki-generiert", "aufnahmen": [
          {"id": "K21", "dateien": ["K21-frisch-a.jpg"], "bon": "frisch", "erwartet": "ok",
           "haendler": "Frischmarkt", "datum": "2026-11-03", "summe_cents": 995,
           "mwst": [{"satz_permille": 190, "brutto_cents": 348}, {"satz_permille": 70, "brutto_cents": 647}]},
          {"id": "K22", "dateien": ["K22-frisch-b.jpg"], "bon": "frisch", "erwartet": "ok", "summe_cents": 995},
          {"id": "K01", "dateien": ["K01-widerspruch.jpg"], "bon": "w", "erwartet": "widerspruch",
           "summe_cents": 999, "positionen_summe_cents": 995},
          {"id": "K02", "dateien": ["K02.jpg"], "bon": "k2", "erwartet": "ok"}
        ]}"#,
    )
    .unwrap();
    let out = tmp.join("bericht");
    let status = Command::new(env!("CARGO_BIN_EXE_bench"))
        .args(["ki", "--manifest"])
        .arg(&manifest)
        .arg("--faelle")
        .arg(&faelle)
        .arg("--out")
        .arg(&out)
        .arg("--pruefe-falsch-gruen")
        .arg("--zeilen")
        .status()
        .unwrap();
    assert!(status.success(), "kein falsch-grün erwartet");
    let b: serde_json::Value =
        serde_json::from_str(&fs::read_to_string(out.join("bericht.json")).unwrap()).unwrap();
    let z = &b["zusammenfassung"];
    assert_eq!(z["aufnahmen"], 4);
    assert_eq!(z["gelesen"], 3);
    assert_eq!(z["summen_treffer"], 2);
    assert_eq!(z["mwst_treffer"], 1);
    assert_eq!(z["widerspruch_faelle"], 1);
    assert_eq!(
        z["widerspruch_erkannt"], 1,
        "Widerspruch darf nicht grün sein"
    );
    assert_eq!(z["falsch_gruen"], 0);
    assert_eq!(z["paare"], 1);
    let md = fs::read_to_string(out.join("bericht.md")).unwrap();
    assert!(md.contains("nicht Teil des echten Sets"));
    assert!(md.contains("| K02 |") && md.contains("nicht gelesen"));
    // Zeilendiagnose nur für auffällige Aufnahmen; K21 ist korrekt.
    assert!(md.contains("### Zeilendiagnose"));
    assert!(!md.contains("<summary>K21</summary>"));
    let _ = fs::remove_dir_all(&tmp);
}

#[test]
fn gegenprobe_falsches_set_wird_abgewiesen() {
    let tmp = std::env::temp_dir().join(format!("ki_set_falsch_{}", std::process::id()));
    fs::create_dir_all(&tmp).unwrap();
    let manifest = tmp.join("erwartet.json");
    fs::write(
        &manifest,
        r#"{"schema_version": 1, "set": "echt", "aufnahmen": []}"#,
    )
    .unwrap();
    let out = Command::new(env!("CARGO_BIN_EXE_bench"))
        .args(["ki", "--manifest"])
        .arg(&manifest)
        .arg("--faelle")
        .arg(&tmp)
        .arg("--out")
        .arg(tmp.join("o"))
        .output()
        .unwrap();
    assert!(!out.status.success());
    assert!(String::from_utf8_lossy(&out.stderr).contains("ki-generiert"));
    let _ = fs::remove_dir_all(&tmp);
}
