//! `bench`: die Messlatte des Belegscanners. Siehe `docs/BENCH.md`.

use std::collections::BTreeMap;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::ExitCode;

use clap::{Parser, Subcommand};

use receipt_core::engine::{builtin_engines, engine_by_id, EngineContext};
use receipt_core::receipt::{ReceiptResult, SourceRegion, Truth, TruthItem, TRUTH_SCHEMA_VERSION};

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
        #[arg(long, default_value = "baseline-akt")]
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
        } => {
            let cases = load_set(&set)?;
            let res_dir = out.join("ergebnisse");
            if res_dir.exists() {
                fs::remove_dir_all(&res_dir).map_err(|e| e.to_string())?;
            }
            run(&cases, &engine, &res_dir, heute)?;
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
    }
}

fn run(cases: &[Case], engine: &str, out: &Path, today: Option<String>) -> Result<(), String> {
    let e = engine_by_id(engine)
        .ok_or_else(|| format!("Engine „{engine}“ unbekannt (bench engines)"))?;
    let ctx = EngineContext { today };
    for c in cases {
        let r = e.recognize(&c.ocr, &ctx);
        write_json(&out.join(format!("{}.json", c.id)), &r)?;
    }
    Ok(())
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
    let items = r
        .items
        .iter()
        .map(|it| {
            let source = it
                .source_line_ids
                .iter()
                .filter_map(|id| ocr.bbox_of(id))
                .reduce(|(p, a), (_, b)| (p, a.union(&b)))
                .map(|(page, bbox)| SourceRegion { page, bbox });
            TruthItem {
                item_type: it.item_type,
                name: it.name.clone(),
                qty: it.qty,
                unit: it.unit,
                unit_price_cents: it.unit_price_cents,
                amount_cents: it.amount_cents,
                tax_code: it.tax_code.clone(),
                source,
            }
        })
        .collect();
    let truth = Truth {
        schema_version: TRUTH_SCHEMA_VERSION,
        receipt_id: ocr.receipt_id.clone(),
        group: None,
        holdout: false,
        tags: vec![],
        store: r.store.clone(),
        date: r.date.clone(),
        time: r.time.clone(),
        currency: r.currency.clone(),
        total_cents: r.total_cents.unwrap_or(0),
        tax: r.tax.clone(),
        payment: r.payment.clone(),
        items,
        zones: vec![],
        printed_item_count: None,
        note: Some(format!(
            "ENTWURF aus {} {}: jede Angabe prüfen, dann als truth.json speichern.",
            r.engine, r.engine_version
        )),
    };
    let out = out.unwrap_or_else(|| fall.join("truth.entwurf.json"));
    write_json(&out, &truth)?;
    println!(
        "Entwurf: {} ({} Positionen)",
        out.display(),
        truth.items.len()
    );
    Ok(ExitCode::SUCCESS)
}
