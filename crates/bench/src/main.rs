//! `bench`: die Messlatte des Belegscanners. Siehe `docs/BENCH.md`.

use std::collections::BTreeMap;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::ExitCode;

use clap::{Parser, Subcommand};

use receipt_core::engine::{builtin_engines, engine_by_id, EngineContext};
use receipt_core::receipt::{ReceiptResult, Truth};

use bench::holdout_groups;
use bench::report::{build_report, html_report, regressions, text_summary, Report};
use bench::set::{load_result, load_set, read_json, write_json, Case};

#[derive(Parser)]
#[command(
    name = "bench",
    version,
    about = "Messlatte: Engine-Ergebnisse gegen das Soll (truth.json) messen"
)]
struct Cli {
    #[command(subcommand)]
    cmd: Cmd,
}

#[derive(Subcommand)]
enum Cmd {
    /// Eingebaute Engines auflisten.
    Engines,
    /// Eine Engine auf alle Fälle eines Sets anwenden, Ergebnisse als JSON.
    Run {
        #[arg(long)]
        set: PathBuf,
        #[arg(long)]
        engine: String,
        /// Zielordner für `<fall>.json`.
        #[arg(long)]
        out: PathBuf,
        /// Heutiges Datum (JJJJ-MM-TT) für die Plausibilitätsprüfung.
        #[arg(long)]
        heute: Option<String>,
    },
    /// Ergebnisse (egal von welcher Engine) gegen das Soll bewerten.
    Score {
        #[arg(long)]
        set: PathBuf,
        /// Ordner mit `<fall>.json` einer Engine.
        #[arg(long)]
        results: PathBuf,
        #[command(flatten)]
        out: ReportArgs,
    },
    /// `run` und `score` in einem Schritt.
    Measure {
        #[arg(long)]
        set: PathBuf,
        #[arg(long)]
        engine: String,
        /// Zielordner: `ergebnisse/`, `bericht.json`, `bericht.html`.
        #[arg(long)]
        out: PathBuf,
        #[arg(long)]
        heute: Option<String>,
        /// Vorversion des Berichts (`bericht.json`) zum Vergleich.
        #[arg(long)]
        vorher: Option<PathBuf>,
        /// Mit Fehler beenden, wenn der Trainingsteil schlechter ist als `--vorher`.
        #[arg(long)]
        pruefe_regression: bool,
        /// Lernen simulieren: jeder Fall wird mit dem Wissen erkannt, das aus
        /// den Soll-Daten früherer Trainingsgruppen gelernt wurde (wie aus
        /// bestätigten Korrekturen). Nie aus derselben Gruppe, nie aus dem
        /// Holdout.
        #[arg(long)]
        lernen: bool,
        /// Antworten eines Zeilen-Beschrifters (stärkere Stufe, Konzept
        /// 3.10): `<fall>.antwort.json` (und `<fall>.anfrage.json` aus
        /// `bench anfragen`). Für Fälle, die lokal nicht grün sind, wird die
        /// Antwort geprüft und das Ergebnis mit mehr bestandenen Prüfungen
        /// genommen.
        #[arg(long)]
        antworten: Option<PathBuf>,
    },
    /// Anfragen an einen Zeilen-Beschrifter schreiben (`<fall>.anfrage.json`),
    /// für alle Fälle, die lokal nicht grün sind.
    Anfragen {
        #[arg(long)]
        set: PathBuf,
        #[arg(long, default_value = "pipeline")]
        engine: String,
        #[arg(long)]
        out: PathBuf,
        #[arg(long)]
        heute: Option<String>,
        /// Auch für grüne Fälle.
        #[arg(long)]
        alle: bool,
        /// Dazu Antworten der Attrappe (`<fall>.antwort.json`, Selbsttest
        /// des Protokolls ohne Modell).
        #[arg(long)]
        attrappe: bool,
    },
    /// KI-Set messen (ki-generiert/erwartet.json, getrennt vom echten Set;
    /// siehe docs/KI-SET.md).
    Ki {
        /// Manifest `ki-generiert/erwartet.json`.
        #[arg(long)]
        manifest: PathBuf,
        /// Ordner mit einem Unterordner je Aufnahme (`<id>/ocr.json`).
        #[arg(long)]
        faelle: PathBuf,
        #[arg(long, default_value = "pipeline")]
        engine: String,
        /// Zielordner: `ergebnisse/`, `bericht.json`, `bericht.md`.
        #[arg(long)]
        out: PathBuf,
        #[arg(long)]
        heute: Option<String>,
        /// Mit Fehler beenden, wenn eine Aufnahme falsch-grün ist.
        #[arg(long)]
        pruefe_falsch_gruen: bool,
        /// Zeilendiagnose (Zone, Typ, Begründung je Bonzeile) für auffällige
        /// Aufnahmen an bericht.md anhängen. Nur für künstliche Bilder.
        #[arg(long)]
        zeilen: bool,
    },
    /// Holdout (Standard 20 %) je Gruppe fest vergeben, anzeigen oder prüfen.
    Holdout {
        #[arg(long)]
        set: PathBuf,
        #[arg(long, default_value_t = 0.2)]
        anteil: f64,
        /// `holdout` in die truth.json-Dateien schreiben.
        #[arg(long)]
        schreiben: bool,
        /// Mit Fehler beenden, wenn die Dateien nicht zur Vergabe passen.
        #[arg(long)]
        pruefen: bool,
    },
    /// Entwurf einer truth.json aus der OCR eines Falls (mit einer Engine
    /// vorbelegt), zum Prüfen und Korrigieren.
    Draft {
        /// Fallordner mit `ocr.json`.
        #[arg(long)]
        fall: PathBuf,
        #[arg(long, default_value = "pipeline")]
        engine: String,
        /// Zieldatei, Standard `<fall>/truth.entwurf.json`.
        #[arg(long)]
        out: Option<PathBuf>,
    },
}

#[derive(clap::Args)]
struct ReportArgs {
    /// Bericht als JSON.
    #[arg(long)]
    json: Option<PathBuf>,
    /// Bericht als HTML.
    #[arg(long)]
    html: Option<PathBuf>,
    /// Kurzfassung als Markdown (z. B. für die Zusammenfassung in der CI).
    #[arg(long)]
    markdown: Option<PathBuf>,
    #[arg(long)]
    vorher: Option<PathBuf>,
    #[arg(long)]
    pruefe_regression: bool,
}

fn main() -> ExitCode {
    match real_main() {
        Ok(code) => code,
        Err(e) => {
            eprintln!("Fehler: {e}");
            ExitCode::from(2)
        }
    }
}

fn real_main() -> Result<ExitCode, String> {
    let cli = Cli::parse();
    match cli.cmd {
        Cmd::Engines => {
            for e in builtin_engines() {
                println!("{} {}", e.id(), e.version());
            }
            Ok(ExitCode::SUCCESS)
        }
        Cmd::Run {
            set,
            engine,
            out,
            heute,
        } => {
            let cases = load_set(&set)?;
            run(&cases, &engine, &out, heute)?;
            println!("{} Ergebnisse nach {}", cases.len(), out.display());
            Ok(ExitCode::SUCCESS)
        }
        Cmd::Score { set, results, out } => {
            let cases = load_set(&set)?;
            score_and_report(&cases, &set, &results, &out)
        }
        Cmd::Measure {
            set,
            engine,
            out,
            heute,
            vorher,
            pruefe_regression,
            lernen,
            antworten,
        } => {
            let cases = load_set(&set)?;
            let res_dir = out.join("ergebnisse");
            if res_dir.exists() {
                fs::remove_dir_all(&res_dir).map_err(|e| e.to_string())?;
            }
            if lernen {
                run_lernen(&cases, &engine, &res_dir, heute.clone())?;
            } else {
                run(&cases, &engine, &res_dir, heute.clone())?;
            }
            if let Some(dir) = antworten {
                wende_antworten(&cases, &res_dir, &dir, heute.as_deref())?;
            }
            score_and_report(
                &cases,
                &set,
                &res_dir,
                &ReportArgs {
                    json: Some(out.join("bericht.json")),
                    html: Some(out.join("bericht.html")),
                    markdown: Some(out.join("bericht.md")),
                    vorher,
                    pruefe_regression,
                },
            )
        }
        Cmd::Holdout {
            set,
            anteil,
            schreiben,
            pruefen,
        } => holdout(&set, anteil, schreiben, pruefen),
        Cmd::Draft { fall, engine, out } => draft(&fall, &engine, out),
        Cmd::Anfragen {
            set,
            engine,
            out,
            heute,
            alle,
            attrappe,
        } => anfragen(&set, &engine, &out, heute, alle, attrappe),
        Cmd::Ki {
            manifest,
            faelle,
            engine,
            out,
            heute,
            pruefe_falsch_gruen,
            zeilen,
        } => ki(
            &manifest,
            &faelle,
            &engine,
            &out,
            heute,
            pruefe_falsch_gruen,
            zeilen,
        ),
    }
}

/// Anfragen (und auf Wunsch Antworten der Attrappe) je Fall schreiben.
fn anfragen(
    set: &Path,
    engine: &str,
    out: &Path,
    today: Option<String>,
    alle: bool,
    mit_attrappe: bool,
) -> Result<ExitCode, String> {
    use receipt_core::stufe::{attrappe, baue_anfrage, braucht_stufe};
    let e = engine_by_id(engine).ok_or_else(|| format!("Engine „{engine}“ unbekannt"))?;
    let ctx = EngineContext {
        today,
        ..Default::default()
    };
    fs::create_dir_all(out).map_err(|e| e.to_string())?;
    let mut n = 0;
    for c in load_set(set)? {
        let r = e.recognize(&c.ocr, &ctx);
        if !alle && !braucht_stufe(&r) {
            continue;
        }
        let a = baue_anfrage(&c.ocr, &r);
        write_json(&out.join(format!("{}.anfrage.json", c.id)), &a)?;
        if mit_attrappe {
            write_json(
                &out.join(format!("{}.antwort.json", c.id)),
                &attrappe(&a, &r),
            )?;
        }
        n += 1;
    }
    println!("{n} Anfragen in {}", out.display());
    Ok(ExitCode::SUCCESS)
}

/// Wendet Antworten eines Zeilen-Beschrifters auf die Ergebnisse an.
fn wende_antworten(
    cases: &[Case],
    res_dir: &Path,
    dir: &Path,
    today: Option<&str>,
) -> Result<(), String> {
    use receipt_core::stufe::{baue_anfrage, braucht_stufe, mit_antwort, Anfrage, Antwort, Wahl};
    let (mut gefragt, mut genommen, mut verworfen) = (0, 0, 0);
    for c in cases {
        let pfad_antwort = dir.join(format!("{}.antwort.json", c.id));
        if !pfad_antwort.exists() {
            continue;
        }
        let pfad = res_dir.join(format!("{}.json", c.id));
        let lokal: ReceiptResult = read_json(&pfad)?;
        if !braucht_stufe(&lokal) {
            continue;
        }
        let pfad_anfrage = dir.join(format!("{}.anfrage.json", c.id));
        let anfrage: Anfrage = if pfad_anfrage.exists() {
            read_json(&pfad_anfrage)?
        } else {
            baue_anfrage(&c.ocr, &lokal)
        };
        let antwort: Antwort = read_json(&pfad_antwort)?;
        let (r, wahl) = mit_antwort(&c.ocr, &anfrage, &antwort, &lokal, today);
        gefragt += 1;
        match wahl {
            Wahl::Stufe => genommen += 1,
            Wahl::Lokal => {
                let v = r
                    .debug
                    .as_ref()
                    .and_then(|d| d["stufe"]["verstoesse"].as_array().map(|a| a.len()));
                if v.unwrap_or(0) > 0 {
                    verworfen += 1;
                }
            }
        }
        write_json(&pfad, &r)?;
    }
    println!("Stufe: {gefragt} gefragt, {genommen} übernommen, {verworfen} verworfen (Grounding).");
    Ok(())
}

fn run(cases: &[Case], engine: &str, out: &Path, today: Option<String>) -> Result<(), String> {
    let e = engine_by_id(engine)
        .ok_or_else(|| format!("Engine „{engine}“ unbekannt (bench engines)"))?;
    let ctx = EngineContext {
        today,
        ..Default::default()
    };
    for c in cases {
        let r = e.recognize(&c.ocr, &ctx);
        write_json(&out.join(format!("{}.json", c.id)), &r)?;
    }
    Ok(())
}

/// Wie [`run`], aber mit simuliertem Lernen (siehe `--lernen`).
fn run_lernen(
    cases: &[Case],
    engine: &str,
    out: &Path,
    today: Option<String>,
) -> Result<(), String> {
    use receipt_core::lernen::{erkenne_mit_wissen, Wissen};
    use receipt_core::receipt::Item;
    let e = engine_by_id(engine)
        .ok_or_else(|| format!("Engine „{engine}“ unbekannt (bench engines)"))?;
    let ctx = EngineContext {
        today,
        ..Default::default()
    };
    let gruppe = |c: &Case| {
        c.truth
            .as_ref()
            .and_then(|t| t.group.clone())
            .unwrap_or_else(|| c.id.clone())
    };
    let mut reihenfolge: Vec<&Case> = cases.iter().collect();
    reihenfolge.sort_by(|a, b| gruppe(a).cmp(&gruppe(b)).then(a.id.cmp(&b.id)));
    let mut wissen = Wissen::default();
    let mut i = 0;
    while i < reihenfolge.len() {
        let g = gruppe(reihenfolge[i]);
        let mut j = i;
        let mut gelernt = vec![];
        while j < reihenfolge.len() && gruppe(reihenfolge[j]) == g {
            let c = reihenfolge[j];
            let r = erkenne_mit_wissen(e.as_ref(), &c.ocr, &ctx, &wissen);
            write_json(&out.join(format!("{}.json", c.id)), &r)?;
            gelernt.push((c, r));
            j += 1;
        }
        // Erst nach der ganzen Gruppe lernen: nie vom gleichen Bon.
        for (c, r) in gelernt {
            let Some(t) = c.truth.as_ref().filter(|t| !t.holdout) else {
                continue;
            };
            let Some(markt) = t.store.name.as_deref().or(r.store.name.as_deref()) else {
                continue;
            };
            let s = bench::score::score_case(t, Some(&r), &c.ocr);
            let mut bestaetigt: Vec<Item> = vec![];
            for p in &s.pairs {
                let mut it = r.items[p.result].clone();
                it.name = t.items[p.truth].name.clone();
                bestaetigt.push(it);
            }
            // Ohne Paar, aber mit ähnlichem Soll-Namen: der Nutzer hätte den
            // Betrag korrigiert, nicht „kein Artikel“ gewählt.
            for &ri in &s.unmatched_result {
                let it = &r.items[ri];
                if let Some(&ti) = s.unmatched_truth.iter().find(|&&ti| {
                    receipt_core::text::name_similarity(&t.items[ti].name, &it.name) >= 0.8
                }) {
                    let mut neu = it.clone();
                    neu.name = t.items[ti].name.clone();
                    bestaetigt.push(neu);
                }
            }
            wissen.lerne(markt, &r.items, &bestaetigt);
        }
        i = j;
    }
    Ok(())
}

fn ki(
    manifest: &Path,
    faelle: &Path,
    engine: &str,
    out: &Path,
    heute: Option<String>,
    pruefe_falsch_gruen: bool,
    zeilen: bool,
) -> Result<ExitCode, String> {
    use bench::ki;
    let m = ki::lade_manifest(manifest)?;
    let e = engine_by_id(engine)
        .ok_or_else(|| format!("Engine „{engine}“ unbekannt (bench engines)"))?;
    let ctx = EngineContext {
        today: heute,
        ..Default::default()
    };
    let mut ergebnisse = BTreeMap::new();
    for a in &m.aufnahmen {
        let pfad = faelle.join(&a.id).join("ocr.json");
        if !pfad.exists() {
            eprintln!("Hinweis: {} ohne ocr.json, zählt als nicht gelesen", a.id);
            continue;
        }
        let ocr: receipt_core::ocr::OcrDocument = read_json(&pfad)?;
        let r = e.recognize(&ocr, &ctx);
        write_json(&out.join("ergebnisse").join(format!("{}.json", a.id)), &r)?;
        ergebnisse.insert(a.id.clone(), r);
    }
    let b = ki::bericht(&m, &ergebnisse, e.id(), e.version());
    write_json(&out.join("bericht.json"), &b)?;
    let mut md = ki::markdown(&b);
    if zeilen {
        md.push_str(&ki::zeilen_diagnose(&b, &ergebnisse));
    }
    fs::write(out.join("bericht.md"), &md).map_err(|e| e.to_string())?;
    println!("{md}");
    if pruefe_falsch_gruen && b.zusammenfassung.falsch_gruen > 0 {
        eprintln!(
            "{} Aufnahme(n) falsch-grün.",
            b.zusammenfassung.falsch_gruen
        );
        return Ok(ExitCode::from(1));
    }
    Ok(ExitCode::SUCCESS)
}

fn score_and_report(
    cases: &[Case],
    set: &Path,
    results_dir: &Path,
    args: &ReportArgs,
) -> Result<ExitCode, String> {
    let mut results: BTreeMap<String, ReceiptResult> = BTreeMap::new();
    let mut scores = vec![];
    let mut engine = (String::new(), String::new());
    let mut without_truth = 0;
    for c in cases {
        let Some(truth) = &c.truth else {
            without_truth += 1;
            continue;
        };
        let r = load_result(results_dir, &c.id)?;
        if let Some(r) = &r {
            if engine.0.is_empty() {
                engine = (r.engine.clone(), r.engine_version.clone());
            }
        }
        scores.push(bench::score::score_case(truth, r.as_ref(), &c.ocr));
        if let Some(r) = r {
            results.insert(c.id.clone(), r);
        }
    }
    if without_truth > 0 {
        eprintln!("Hinweis: {without_truth} Fälle ohne truth.json übersprungen.");
    }
    let set_name = set
        .canonicalize()
        .ok()
        .and_then(|p| p.file_name().map(|n| n.to_string_lossy().to_string()))
        .unwrap_or_else(|| "set".into());
    let report = build_report(&engine.0, &engine.1, &set_name, scores);
    let before: Option<Report> = match &args.vorher {
        Some(p) if p.exists() => Some(read_json(p)?),
        Some(p) => {
            eprintln!("Hinweis: Vorversion {} fehlt, kein Vergleich.", p.display());
            None
        }
        None => None,
    };
    print!("{}", text_summary(&report, before.as_ref()));
    if let Some(p) = &args.json {
        write_json(p, &report)?;
    }
    if let Some(p) = &args.markdown {
        fs::write(p, bench::report::markdown_summary(&report, before.as_ref()))
            .map_err(|e| format!("{}: {e}", p.display()))?;
    }
    if let Some(p) = &args.html {
        let dir = p.parent().map(Path::to_path_buf).unwrap_or_default();
        fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
        let html = html_report(&report, before.as_ref(), cases, &results, &dir);
        fs::write(p, html).map_err(|e| format!("{}: {e}", p.display()))?;
        println!("HTML-Bericht: {}", p.display());
    }
    if args.pruefe_regression {
        if let Some(b) = &before {
            let reg = regressions(&report, b);
            if !reg.is_empty() {
                eprintln!("Verschlechtert auf dem Trainingsteil:");
                for r in reg {
                    eprintln!("  {r}");
                }
                return Ok(ExitCode::FAILURE);
            }
            println!("Keine Verschlechterung auf dem Trainingsteil.");
        }
    }
    Ok(ExitCode::SUCCESS)
}

fn holdout(set: &Path, anteil: f64, schreiben: bool, pruefen: bool) -> Result<ExitCode, String> {
    let cases = load_set(set)?;
    let groups: Vec<String> = cases
        .iter()
        .filter_map(|c| c.truth.as_ref().map(|t| t.group_id().to_string()))
        .collect();
    let hold = holdout_groups(&groups, anteil);
    let mut mismatch = 0;
    for c in &cases {
        let Some(t) = &c.truth else { continue };
        let want = hold.contains(&t.group_id().to_string());
        if t.holdout != want {
            mismatch += 1;
            if schreiben {
                let mut t2 = t.clone();
                t2.holdout = want;
                write_json(&c.dir.join("truth.json"), &t2)?;
            } else {
                eprintln!("{}: holdout={} erwartet {}", c.id, t.holdout, want);
            }
        }
    }
    println!(
        "Holdout-Gruppen ({} von {}): {}",
        hold.len(),
        {
            let mut g = groups.clone();
            g.sort();
            g.dedup();
            g.len()
        },
        hold.join(", ")
    );
    if pruefen && mismatch > 0 && !schreiben {
        eprintln!(
            "{mismatch} truth.json passen nicht zur Holdout-Vergabe (bench holdout --schreiben)."
        );
        return Ok(ExitCode::FAILURE);
    }
    Ok(ExitCode::SUCCESS)
}

fn draft(fall: &Path, engine: &str, out: Option<PathBuf>) -> Result<ExitCode, String> {
    let ocr: receipt_core::ocr::OcrDocument = read_json(&fall.join("ocr.json"))?;
    let e = engine_by_id(engine).ok_or_else(|| format!("Engine „{engine}“ unbekannt"))?;
    let r = e.recognize(&ocr, &EngineContext::default());
    let truth = Truth::aus_ergebnis(
        &r,
        Some(&ocr),
        Some(format!(
            "ENTWURF aus {} {}: jede Angabe prüfen, dann als truth.json speichern.",
            r.engine, r.engine_version
        )),
    );
    let out = out.unwrap_or_else(|| fall.join("truth.entwurf.json"));
    write_json(&out, &truth)?;
    println!(
        "Entwurf: {} ({} Positionen)",
        out.display(),
        truth.items.len()
    );
    Ok(ExitCode::SUCCESS)
}
