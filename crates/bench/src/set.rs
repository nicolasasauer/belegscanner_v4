//! Ein Testset laden: ein Ordner je Fall mit `ocr.json`, `truth.json` und
//! optional Bildern (`seite-1.jpg`, …; siehe `docs/FORMATE.md`).

use std::fs;
use std::path::{Path, PathBuf};

use receipt_core::ocr::OcrDocument;
use receipt_core::receipt::{ReceiptResult, Truth};

#[derive(Debug, Clone)]
pub struct Case {
    pub id: String,
    pub dir: PathBuf,
    pub ocr: OcrDocument,
    pub truth: Option<Truth>,
}

pub fn read_json<T: serde::de::DeserializeOwned>(path: &Path) -> Result<T, String> {
    let s = fs::read_to_string(path).map_err(|e| format!("{}: {e}", path.display()))?;
    serde_json::from_str(&s).map_err(|e| format!("{}: {e}", path.display()))
}

pub fn write_json<T: serde::Serialize>(path: &Path, v: &T) -> Result<(), String> {
    if let Some(dir) = path.parent() {
        fs::create_dir_all(dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    }
    let mut s = serde_json::to_string_pretty(v).map_err(|e| e.to_string())?;
    s.push('\n');
    fs::write(path, s).map_err(|e| format!("{}: {e}", path.display()))
}

/// Alle Fälle eines Sets, sortiert nach ID. Ein Ordner ohne `ocr.json` wird
/// übersprungen; ein kaputtes JSON ist ein Fehler.
pub fn load_set(dir: &Path) -> Result<Vec<Case>, String> {
    let mut cases = vec![];
    let entries = fs::read_dir(dir).map_err(|e| format!("{}: {e}", dir.display()))?;
    let mut dirs: Vec<PathBuf> = entries
        .filter_map(|e| e.ok())
        .map(|e| e.path())
        .filter(|p| p.is_dir())
        .collect();
    dirs.sort();
    for d in dirs {
        let ocr_path = d.join("ocr.json");
        if !ocr_path.exists() {
            continue;
        }
        let id = d.file_name().unwrap().to_string_lossy().to_string();
        let ocr: OcrDocument = read_json(&ocr_path)?;
        if ocr.receipt_id != id {
            return Err(format!(
                "{}: receipt_id „{}“ passt nicht zum Ordner „{id}“",
                ocr_path.display(),
                ocr.receipt_id
            ));
        }
        let truth_path = d.join("truth.json");
        let truth: Option<Truth> = if truth_path.exists() {
            let t: Truth = read_json(&truth_path)?;
            if t.receipt_id != id {
                return Err(format!(
                    "{}: receipt_id „{}“ passt nicht zum Ordner „{id}“",
                    truth_path.display(),
                    t.receipt_id
                ));
            }
            Some(t)
        } else {
            None
        };
        cases.push(Case {
            id,
            dir: d,
            ocr,
            truth,
        });
    }
    Ok(cases)
}

/// Ergebnis einer Engine für einen Fall laden (`<dir>/<id>.json`).
pub fn load_result(dir: &Path, id: &str) -> Result<Option<ReceiptResult>, String> {
    let p = dir.join(format!("{id}.json"));
    if !p.exists() {
        return Ok(None);
    }
    read_json(&p).map(Some)
}

/// Pfad von `from_dir` zu `to` (beide absolut oder beide relativ zum
/// Arbeitsordner), für Bildverweise im HTML-Bericht.
pub fn relative_path(from_dir: &Path, to: &Path) -> String {
    let abs = |p: &Path| -> PathBuf {
        let p = if p.is_absolute() {
            p.to_path_buf()
        } else {
            std::env::current_dir().unwrap_or_default().join(p)
        };
        let mut out = PathBuf::new();
        for c in p.components() {
            match c {
                std::path::Component::ParentDir => {
                    out.pop();
                }
                std::path::Component::CurDir => {}
                c => out.push(c),
            }
        }
        out
    };
    let a = abs(from_dir);
    let b = abs(to);
    let ac: Vec<_> = a.components().collect();
    let bc: Vec<_> = b.components().collect();
    let common = ac.iter().zip(&bc).take_while(|(x, y)| x == y).count();
    let mut parts: Vec<String> = vec!["..".into(); ac.len() - common];
    parts.extend(
        bc[common..]
            .iter()
            .map(|c| c.as_os_str().to_string_lossy().to_string()),
    );
    parts.join("/")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn relativ() {
        assert_eq!(
            relative_path(
                Path::new("/a/b/bericht"),
                Path::new("/a/set/K1/seite-1.png")
            ),
            "../../set/K1/seite-1.png"
        );
        assert_eq!(
            relative_path(Path::new("/a"), Path::new("/a/x.png")),
            "x.png"
        );
    }
}
