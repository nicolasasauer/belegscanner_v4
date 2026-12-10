//! Bericht als JSON und HTML, mit Vergleich zur Vorversion.

use std::collections::BTreeMap;
use std::fmt::Write as _;
use std::path::Path;

use serde::{Deserialize, Serialize};

use receipt_core::checks::{fmt_cents, Outcome};
use receipt_core::ocr::BBox;
use receipt_core::receipt::{ReceiptResult, Truth};

use crate::score::{summarize, zone_names, CaseScore, Summary};
use crate::set::{relative_path, Case};

pub const REPORT_SCHEMA_VERSION: u32 = 1;

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
pub struct Report {
    pub schema_version: u32,
    pub bench_version: String,
    pub engine: String,
    pub engine_version: String,
    /// Name des Sets (Ordnername, kein Pfad).
    pub set: String,
    /// `alle`, `training`, `holdout`.
    pub summary: BTreeMap<String, Summary>,
    /// Kennzahlen je Merkmal (`duplikate`, `mehrseitig`, …), alle Fälle.
    pub by_tag: BTreeMap<String, Summary>,
    pub cases: Vec<CaseScore>,
}

pub fn build_report(
    engine: &str,
    engine_version: &str,
    set_name: &str,
    scores: Vec<CaseScore>,
) -> Report {
    let mut summary = BTreeMap::new();
    summary.insert("alle".into(), summarize(&scores));
    summary.insert(
        "training".into(),
        summarize(scores.iter().filter(|c| !c.holdout)),
    );
    summary.insert(
        "holdout".into(),
        summarize(scores.iter().filter(|c| c.holdout)),
    );
    let mut tags: Vec<String> = scores.iter().flat_map(|c| c.tags.clone()).collect();
    tags.sort();
    tags.dedup();
    let by_tag = tags
        .into_iter()
        .map(|t| {
            let s = summarize(scores.iter().filter(|c| c.tags.contains(&t)));
            (t, s)
        })
        .collect();
    Report {
        schema_version: REPORT_SCHEMA_VERSION,
        bench_version: env!("CARGO_PKG_VERSION").into(),
        engine: engine.into(),
        engine_version: engine_version.into(),
        set: set_name.into(),
        summary,
        by_tag,
        cases: scores,
    }
}

/// Eine Kennzahl für Tabellen und den Regressionsvergleich.
pub struct Metric {
    pub key: &'static str,
    pub label: &'static str,
    /// `true`: höher ist besser.
    pub higher_is_better: bool,
    pub percent: bool,
    pub get: fn(&Summary) -> Option<f64>,
    /// Zählt für die CI-Regel „Training darf nicht schlechter werden“.
    pub gate: bool,
}

pub fn metrics() -> Vec<Metric> {
    vec![
        Metric {
            key: "fully_correct_rate",
            label: "Bon ohne Korrektur korrekt",
            higher_is_better: true,
            percent: true,
            get: |s| Some(s.fully_correct_rate),
            gate: true,
        },
        Metric {
            key: "f1",
            label: "Positions-F1",
            higher_is_better: true,
            percent: false,
            get: |s| Some(s.f1),
            gate: true,
        },
        Metric {
            key: "precision",
            label: "Positions-Präzision",
            higher_is_better: true,
            percent: false,
            get: |s| Some(s.precision),
            gate: false,
        },
        Metric {
            key: "recall",
            label: "Positions-Recall",
            higher_is_better: true,
            percent: false,
            get: |s| Some(s.recall),
            gate: false,
        },
        Metric {
            key: "f1_amount_only",
            label: "F1 nur Betrag (Diagnose)",
            higher_is_better: true,
            percent: false,
            get: |s| Some(s.f1_amount_only),
            gate: false,
        },
        Metric {
            key: "qty_correct_rate",
            label: "Menge richtig (je Paar)",
            higher_is_better: true,
            percent: true,
            get: |s| Some(s.qty_correct_rate),
            gate: false,
        },
        Metric {
            key: "swallowed_duplicates",
            label: "Verschluckte Duplikate",
            higher_is_better: false,
            percent: false,
            get: |s| Some(s.swallowed_duplicates as f64),
            gate: true,
        },
        Metric {
            key: "phantoms",
            label: "Phantom-Positionen",
            higher_is_better: false,
            percent: false,
            get: |s| Some(s.phantoms as f64),
            gate: true,
        },
        Metric {
            key: "total_hit_rate",
            label: "Summen-Treffer",
            higher_is_better: true,
            percent: true,
            get: |s| Some(s.total_hit_rate),
            gate: true,
        },
        Metric {
            key: "tax_hit_rate",
            label: "MwSt-Treffer",
            higher_is_better: true,
            percent: true,
            get: |s| s.tax_hit_rate,
            gate: false,
        },
        Metric {
            key: "head_hit_rate",
            label: "Kopf-Treffer (Markt, Datum)",
            higher_is_better: true,
            percent: true,
            get: |s| Some(s.head_hit_rate),
            gate: false,
        },
        Metric {
            key: "false_green_rate",
            label: "Falsch-grün",
            higher_is_better: false,
            percent: true,
            get: |s| Some(s.false_green_rate),
            gate: true,
        },
        Metric {
            key: "flag_hit_rate",
            label: "Markier-Treffer",
            higher_is_better: true,
            percent: true,
            get: |s| s.flag_hit_rate,
            gate: false,
        },
        Metric {
            key: "source_hit_rate",
            label: "Bildstelle richtig (je Paar)",
            higher_is_better: true,
            percent: true,
            get: |s| s.source_hit_rate,
            gate: false,
        },
        Metric {
            key: "runtime_ms_mean",
            label: "Laufzeit je Bon (ms)",
            higher_is_better: false,
            percent: false,
            get: |s| s.runtime_ms_mean,
            gate: false,
        },
    ]
}

fn fmt_metric(m: &Metric, v: Option<f64>) -> String {
    match v {
        None => "–".into(),
        Some(v) if m.percent => format!("{:.1} %", v * 100.0),
        Some(v) if m.key == "runtime_ms_mean" => format!("{v:.2}"),
        Some(v)
            if v.fract() == 0.0
                && !m.key.contains("f1")
                && !m.key.contains("precision")
                && !m.key.contains("recall") =>
        {
            format!("{v:.0}")
        }
        Some(v) => format!("{v:.3}"),
    }
}

fn fmt_delta(m: &Metric, now: Option<f64>, before: Option<f64>) -> (String, &'static str) {
    let (Some(a), Some(b)) = (now, before) else {
        return (String::new(), "");
    };
    let d = a - b;
    if d.abs() < 1e-9 {
        return ("±0".into(), "gleich");
    }
    let better = (d > 0.0) == m.higher_is_better;
    let class = if m.key == "runtime_ms_mean" {
        "gleich"
    } else if better {
        "besser"
    } else {
        "schlechter"
    };
    let s = if m.percent {
        format!("{:+.1} pp", d * 100.0)
    } else if m.key.contains("f1") || m.key.contains("precision") || m.key.contains("recall") {
        format!("{d:+.3}")
    } else if m.key == "runtime_ms_mean" {
        format!("{d:+.2}")
    } else {
        format!("{d:+.0}")
    };
    (s, class)
}

/// Verschlechterungen auf dem Trainingsteil (CI-Regel aus Konzept 6).
pub fn regressions(now: &Report, before: &Report) -> Vec<String> {
    let (Some(a), Some(b)) = (now.summary.get("training"), before.summary.get("training")) else {
        return vec![];
    };
    let mut out = vec![];
    for m in metrics().iter().filter(|m| m.gate) {
        if let (Some(x), Some(y)) = ((m.get)(a), (m.get)(b)) {
            let worse = if m.higher_is_better {
                x < y - 1e-9
            } else {
                x > y + 1e-9
            };
            if worse {
                out.push(format!(
                    "{}: {} → {}",
                    m.label,
                    fmt_metric(m, Some(y)),
                    fmt_metric(m, Some(x))
                ));
            }
        }
    }
    out
}

/// Kennzahlen als Markdown-Tabelle (für Pull Requests und die CI).
pub fn markdown_summary(r: &Report, before: Option<&Report>) -> String {
    let mut s = String::new();
    let _ = writeln!(
        s,
        "### Messlatte: {} {} auf „{}“\n",
        r.engine, r.engine_version, r.set
    );
    let splits = ["alle", "training", "holdout"];
    s.push_str("| Kennzahl |");
    for sp in splits {
        let n = r.summary.get(sp).map(|x| x.cases).unwrap_or(0);
        let _ = write!(s, " {sp} ({n}) |");
    }
    s.push_str("\n|---|");
    for _ in splits {
        s.push_str("---:|");
    }
    s.push('\n');
    for m in metrics() {
        let _ = write!(s, "| {} |", m.label);
        for sp in splits {
            let now = r.summary.get(sp).and_then(|x| (m.get)(x));
            let mut cell = fmt_metric(&m, now);
            if let Some(b) = before.and_then(|b| b.summary.get(sp)) {
                let (d, _) = fmt_delta(&m, now, (m.get)(b));
                if !d.is_empty() && d != "±0" {
                    cell = format!("{cell} ({d})");
                }
            }
            let _ = write!(s, " {cell} |");
        }
        s.push('\n');
    }
    s
}

/// Kennzahlen als Text für die Konsole.
pub fn text_summary(r: &Report, before: Option<&Report>) -> String {
    let mut s = String::new();
    let _ = writeln!(
        s,
        "Engine {} {} auf Set „{}“",
        r.engine, r.engine_version, r.set
    );
    let splits = ["alle", "training", "holdout"];
    let _ = write!(s, "{:<34}", "Kennzahl");
    for sp in splits {
        let n = r.summary.get(sp).map(|x| x.cases).unwrap_or(0);
        let _ = write!(s, "{:>24}", format!("{sp} ({n})"));
    }
    let _ = writeln!(s);
    for m in metrics() {
        let _ = write!(s, "{:<34}", m.label);
        for sp in splits {
            let now = r.summary.get(sp).and_then(|x| (m.get)(x));
            let mut cell = fmt_metric(&m, now);
            if let Some(b) = before.and_then(|b| b.summary.get(sp)) {
                let (d, _) = fmt_delta(&m, now, (m.get)(b));
                if !d.is_empty() && d != "±0" {
                    cell = format!("{cell} ({d})");
                }
            }
            let _ = write!(s, "{cell:>24}");
        }
        let _ = writeln!(s);
    }
    s
}

fn esc(s: &str) -> String {
    s.replace('&', "&amp;")
        .replace('<', "&lt;")
        .replace('>', "&gt;")
        .replace('"', "&quot;")
}

fn opt_cents(c: Option<i64>) -> String {
    c.map(fmt_cents).unwrap_or_else(|| "–".into())
}

fn mark(ok: Option<bool>) -> &'static str {
    match ok {
        Some(true) => "<span class=ok>✓</span>",
        Some(false) => "<span class=bad>✗</span>",
        None => "<span class=na>–</span>",
    }
}

const CSS: &str = r#"
:root{--bg:#fafafa;--fg:#1b1b1f;--muted:#5f6368;--line:#dadce0;--card:#fff;--ok:#1e7d32;--bad:#b3261e;--warn:#9a6700;--accent:#3b5bdb}
@media (prefers-color-scheme:dark){:root{--bg:#121316;--fg:#e3e3e8;--muted:#a0a4ab;--line:#33363c;--card:#1b1c20;--ok:#7bd88f;--bad:#ff8a80;--warn:#e6c350;--accent:#91a7ff}}
*{box-sizing:border-box}body{margin:0;padding:16px;background:var(--bg);color:var(--fg);font:14px/1.45 system-ui,sans-serif}
h1{font-size:20px;margin:0 0 4px}h2{font-size:16px;margin:24px 0 8px}.muted{color:var(--muted)}
table{border-collapse:collapse;width:100%;background:var(--card);font-variant-numeric:tabular-nums}
th,td{border-bottom:1px solid var(--line);padding:4px 8px;text-align:left;vertical-align:top}th{font-weight:600}
td.num,th.num{text-align:right}.ok{color:var(--ok)}.bad{color:var(--bad)}.na{color:var(--muted)}
.besser{color:var(--ok)}.schlechter{color:var(--bad)}.gleich{color:var(--muted)}
.wrap{overflow-x:auto}details{background:var(--card);border:1px solid var(--line);border-radius:8px;margin:8px 0;padding:8px 12px}
summary{cursor:pointer;font-weight:600}.case{display:flex;gap:16px;flex-wrap:wrap;margin-top:8px}.case svg{max-width:100%;height:auto;border:1px solid var(--line);background:#fff}
.chip{display:inline-block;padding:0 6px;border-radius:10px;border:1px solid var(--line);font-size:12px;margin-right:4px}
.row-missing td{background:color-mix(in srgb,var(--bad) 12%,transparent)}.row-phantom td{background:color-mix(in srgb,var(--warn) 15%,transparent)}
.row-qty td{background:color-mix(in srgb,var(--warn) 8%,transparent)}
"#;

/// HTML-Bericht. `report_dir` ist der Ordner, in den die Datei geschrieben
/// wird (für relative Bildpfade).
pub fn html_report(
    r: &Report,
    before: Option<&Report>,
    cases: &[Case],
    results: &BTreeMap<String, ReceiptResult>,
    report_dir: &Path,
) -> String {
    let mut h = String::new();
    let _ = write!(
        h,
        "<!doctype html><html lang=de><head><meta charset=utf-8><meta name=viewport content=\"width=device-width,initial-scale=1\"><title>Messlatte {}</title><style>{CSS}</style></head><body>",
        esc(&r.engine)
    );
    let _ = write!(
        h,
        "<h1>Messlatte: {} {}</h1><p class=muted>Set „{}“, {} Fälle, bench {}{}</p>",
        esc(&r.engine),
        esc(&r.engine_version),
        esc(&r.set),
        r.cases.len(),
        esc(&r.bench_version),
        before
            .map(|b| format!(
                " · Vergleich mit {} {}",
                esc(&b.engine),
                esc(&b.engine_version)
            ))
            .unwrap_or_default()
    );

    // Kennzahlen.
    h.push_str("<h2>Kennzahlen</h2><div class=wrap><table><tr><th>Kennzahl</th>");
    let splits = ["alle", "training", "holdout"];
    for sp in splits {
        let n = r.summary.get(sp).map(|x| x.cases).unwrap_or(0);
        let _ = write!(h, "<th class=num>{sp} ({n})</th>");
        if before.is_some() {
            h.push_str("<th class=num>Δ</th>");
        }
    }
    h.push_str("</tr>");
    for m in metrics() {
        let _ = write!(h, "<tr><td>{}</td>", m.label);
        for sp in splits {
            let now = r.summary.get(sp).and_then(|x| (m.get)(x));
            let _ = write!(h, "<td class=num>{}</td>", fmt_metric(&m, now));
            if let Some(b) = before {
                let (d, class) = fmt_delta(&m, now, b.summary.get(sp).and_then(|x| (m.get)(x)));
                let _ = write!(h, "<td class=\"num {class}\">{d}</td>");
            }
        }
        h.push_str("</tr>");
    }
    h.push_str("</table></div><p class=muted>Holdout (20 %) wird nur berichtet, nie zum Optimieren benutzt. Falsch-grün: Anteil aller Bons, die alle Prüfungen bestanden und trotzdem falsch sind.</p>");

    // Phantome nach Zone.
    if let Some(all) = r.summary.get("alle") {
        h.push_str("<h2>Phantom-Positionen nach Zone</h2><div class=wrap><table><tr>");
        for z in zone_names() {
            let _ = write!(h, "<th class=num>{z}</th>");
        }
        h.push_str("</tr><tr>");
        for z in zone_names() {
            let _ = write!(
                h,
                "<td class=num>{}</td>",
                all.phantoms_by_zone.get(z).copied().unwrap_or(0)
            );
        }
        h.push_str("</tr></table></div>");
    }

    // Je Merkmal.
    if !r.by_tag.is_empty() {
        h.push_str("<h2>Je Merkmal</h2><div class=wrap><table><tr><th>Merkmal</th><th class=num>Fälle</th><th class=num>Bon ohne Korrektur</th><th class=num>F1</th><th class=num>Summe</th><th class=num>verschluckt</th><th class=num>Phantome</th></tr>");
        for (t, s) in &r.by_tag {
            let _ = write!(
                h,
                "<tr><td>{}</td><td class=num>{}</td><td class=num>{:.1} %</td><td class=num>{:.3}</td><td class=num>{:.1} %</td><td class=num>{}</td><td class=num>{}</td></tr>",
                esc(t),
                s.cases,
                s.fully_correct_rate * 100.0,
                s.f1,
                s.total_hit_rate * 100.0,
                s.swallowed_duplicates,
                s.phantoms
            );
        }
        h.push_str("</table></div>");
    }

    // Veränderte Fälle.
    if let Some(b) = before {
        let prev: BTreeMap<&str, &CaseScore> = b.cases.iter().map(|c| (c.id.as_str(), c)).collect();
        let changed: Vec<_> = r
            .cases
            .iter()
            .filter_map(|c| prev.get(c.id.as_str()).map(|p| (c, *p)))
            .filter(|(c, p)| {
                c.fully_correct != p.fully_correct
                    || c.pairs.len() != p.pairs.len()
                    || c.result_items != p.result_items
            })
            .collect();
        h.push_str("<h2>Veränderte Fälle gegenüber der Vorversion</h2>");
        if changed.is_empty() {
            h.push_str("<p class=muted>Keine.</p>");
        } else {
            h.push_str("<div class=wrap><table><tr><th>Fall</th><th>vorher</th><th>jetzt</th><th class=num>Paare</th><th class=num>Ist-Positionen</th></tr>");
            for (c, p) in changed {
                let _ = write!(
                    h,
                    "<tr><td><a href=\"#fall-{0}\">{0}</a></td><td>{1}</td><td>{2}</td><td class=num>{3} → {4}</td><td class=num>{5} → {6}</td></tr>",
                    esc(&c.id),
                    if p.fully_correct { "korrekt" } else { "falsch" },
                    if c.fully_correct { "<span class=ok>korrekt</span>" } else { "<span class=bad>falsch</span>" },
                    p.pairs.len(),
                    c.pairs.len(),
                    p.result_items,
                    c.result_items
                );
            }
            h.push_str("</table></div>");
        }
    }

    // Übersicht und Ansicht je Bon.
    h.push_str("<h2>Bons</h2><div class=wrap><table><tr><th>Fall</th><th>Ergebnis</th><th>Engine</th><th class=num>Soll</th><th class=num>Ist</th><th class=num>Paare</th><th>Summe</th><th>MwSt</th><th>Kopf</th><th>Merkmale</th></tr>");
    for c in &r.cases {
        let _ = write!(
            h,
            "<tr><td><a href=\"#fall-{0}\">{0}</a>{1}</td><td>{2}</td><td>{3}</td><td class=num>{4}</td><td class=num>{5}</td><td class=num>{6}</td><td>{7}</td><td>{8}</td><td>{9}</td><td>{10}</td></tr>",
            esc(&c.id),
            if c.holdout { " <span class=chip>holdout</span>" } else { "" },
            if c.fully_correct { "<span class=ok>korrekt</span>" } else { "<span class=bad>falsch</span>" },
            match (c.green, c.false_green) {
                (true, true) => "<span class=bad>grün (falsch-grün)</span>",
                (true, false) => "<span class=ok>grün</span>",
                _ => "<span class=na>prüfen</span>",
            },
            c.truth_items,
            c.result_items,
            c.pairs.len(),
            mark(Some(c.total_ok)),
            mark(c.tax_ok),
            mark(Some(c.head_ok)),
            c.tags.iter().map(|t| format!("<span class=chip>{}</span>", esc(t))).collect::<String>()
        );
    }
    h.push_str("</table></div>");

    let by_id: BTreeMap<&str, &Case> = cases.iter().map(|c| (c.id.as_str(), c)).collect();
    for c in &r.cases {
        let Some(case) = by_id.get(c.id.as_str()) else {
            continue;
        };
        let Some(truth) = case.truth.as_ref() else {
            continue;
        };
        case_detail(&mut h, c, case, truth, results.get(&c.id), report_dir);
    }
    h.push_str("</body></html>\n");
    h
}

fn case_detail(
    h: &mut String,
    c: &CaseScore,
    case: &Case,
    truth: &Truth,
    res: Option<&ReceiptResult>,
    report_dir: &Path,
) {
    let _ = write!(
        h,
        "<details id=\"fall-{0}\"><summary>{0} · {1} · Soll {2} / Ist {3} / Paare {4}</summary>",
        esc(&c.id),
        if c.fully_correct {
            "<span class=ok>korrekt</span>"
        } else {
            "<span class=bad>falsch</span>"
        },
        c.truth_items,
        c.result_items,
        c.pairs.len()
    );
    // Kopf.
    let _ = write!(
        h,
        "<div class=wrap><table><tr><th>Feld</th><th>Soll</th><th>Ist</th><th></th></tr>\
<tr><td>Markt</td><td>{}</td><td>{}</td><td>{}</td></tr>\
<tr><td>Datum</td><td>{}</td><td>{}</td><td>{}</td></tr>\
<tr><td>Summe</td><td class=num>{}</td><td class=num>{}</td><td>{}</td></tr>\
<tr><td>MwSt</td><td>{}</td><td>{}</td><td>{}</td></tr></table></div>",
        esc(truth
            .store
            .chain
            .as_deref()
            .or(truth.store.name.as_deref())
            .unwrap_or("–")),
        esc(res.and_then(|r| r.store.name.as_deref()).unwrap_or("–")),
        mark(c.store_ok),
        esc(truth.date.as_deref().unwrap_or("–")),
        esc(res.and_then(|r| r.date.as_deref()).unwrap_or("–")),
        mark(c.date_ok),
        fmt_cents(truth.total_cents),
        opt_cents(res.and_then(|r| r.total_cents)),
        mark(Some(c.total_ok)),
        truth
            .tax
            .iter()
            .map(|t| format!(
                "{} {}",
                t.rate_permille as f64 / 10.0,
                fmt_cents(t.gross_cents)
            ))
            .collect::<Vec<_>>()
            .join(", "),
        res.map(|r| r
            .tax
            .iter()
            .map(|t| format!(
                "{} {}",
                t.rate_permille as f64 / 10.0,
                fmt_cents(t.gross_cents)
            ))
            .collect::<Vec<_>>()
            .join(", "))
            .unwrap_or_default(),
        mark(c.tax_ok),
    );

    h.push_str("<div class=case>");
    // Bild mit Boxen.
    let empty = vec![];
    let items = res.map(|r| &r.items).unwrap_or(&empty);
    for page in &case.ocr.pages {
        let (w, hgt) = (page.width.max(1) as f64, page.height.max(1) as f64);
        let _ = write!(
            h,
            "<svg viewBox=\"0 0 {w} {hgt}\" width=\"320\" role=img aria-label=\"Seite {}\">",
            page.index + 1
        );
        if let Some(img) = &page.image {
            let rel = relative_path(report_dir, &case.dir.join(img));
            let _ = write!(
                h,
                "<image href=\"{}\" x=0 y=0 width=\"{w}\" height=\"{hgt}\" opacity=0.55 />",
                esc(&rel)
            );
        }
        for b in &page.blocks {
            for l in &b.lines {
                rect(h, &l.bbox, "none", "#9aa0a6", 1.0, Some(&l.text));
            }
        }
        for (ti, t) in truth.items.iter().enumerate() {
            if let Some(src) = t.source.filter(|s| s.page == page.index) {
                let ok = c.pairs.iter().any(|p| p.truth == ti);
                rect(
                    h,
                    &src.bbox,
                    "none",
                    if ok { "#1e7d32" } else { "#b3261e" },
                    4.0,
                    Some(&format!("Soll: {} {}", t.name, fmt_cents(t.amount_cents))),
                );
            }
        }
        for &ri in &c.unmatched_result {
            if let Some(it) = items.get(ri) {
                for id in &it.source_line_ids {
                    if let Some((p, bb)) = case.ocr.bbox_of(id) {
                        if p == page.index {
                            rect(
                                h,
                                &bb,
                                "rgba(230,150,0,.35)",
                                "#9a6700",
                                2.0,
                                Some(&format!(
                                    "Phantom: {} {}",
                                    it.name,
                                    fmt_cents(it.amount_cents)
                                )),
                            );
                        }
                    }
                }
            }
        }
        h.push_str("</svg>");
    }

    // Positionen Soll ↔ Ist.
    h.push_str("<div class=wrap style=\"flex:1;min-width:300px\"><table><tr><th>Typ</th><th>Soll</th><th class=num>Menge</th><th class=num>Betrag</th><th>Ist</th><th class=num>Menge</th><th class=num>Betrag</th></tr>");
    for (ti, t) in truth.items.iter().enumerate() {
        let pair = c.pairs.iter().find(|p| p.truth == ti);
        let (class, ist) = match pair.and_then(|p| items.get(p.result).map(|r| (p, r))) {
            Some((p, r)) => (
                if p.qty_ok { "" } else { "row-qty" },
                format!(
                    "<td>{}</td><td class=num>{}</td><td class=num>{}</td>",
                    esc(&r.name),
                    r.qty.map(|q| q.to_string()).unwrap_or_default(),
                    fmt_cents(r.amount_cents)
                ),
            ),
            None => (
                "row-missing",
                "<td colspan=3 class=bad>fehlt</td>".to_string(),
            ),
        };
        let _ = write!(
            h,
            "<tr class=\"{class}\"><td>{}</td><td>{}</td><td class=num>{}</td><td class=num>{}</td>{ist}</tr>",
            t.item_type.as_str(),
            esc(&t.name),
            t.qty.map(|q| q.to_string()).unwrap_or_default(),
            fmt_cents(t.amount_cents)
        );
    }
    for &ri in &c.unmatched_result {
        if let Some(r) = items.get(ri) {
            let _ = write!(
                h,
                "<tr class=row-phantom><td>{}</td><td colspan=3 class=bad>Phantom</td><td>{}</td><td class=num>{}</td><td class=num>{}</td></tr>",
                r.item_type.as_str(),
                esc(&r.name),
                r.qty.map(|q| q.to_string()).unwrap_or_default(),
                fmt_cents(r.amount_cents)
            );
        }
    }
    h.push_str("</table>");
    if let Some(r) = res {
        h.push_str("<p><b>Prüfungen der Engine:</b> ");
        for ch in &r.checks {
            let cls = match ch.outcome {
                Outcome::Passed => "ok",
                Outcome::Failed => "bad",
                Outcome::Skipped => "na",
            };
            let _ = write!(
                h,
                "<span class=\"chip {cls}\" title=\"{}\">{}</span>",
                esc(&ch.message),
                esc(&ch.name)
            );
        }
        h.push_str("</p>");
    }
    h.push_str("</div></div></details>");
}

fn rect(h: &mut String, b: &BBox, fill: &str, stroke: &str, width: f64, title: Option<&str>) {
    let _ = write!(
        h,
        "<rect x=\"{:.1}\" y=\"{:.1}\" width=\"{:.1}\" height=\"{:.1}\" fill=\"{fill}\" stroke=\"{stroke}\" stroke-width=\"{width}\">",
        b.left,
        b.top,
        b.width().max(1.0),
        b.height().max(1.0)
    );
    if let Some(t) = title {
        let _ = write!(h, "<title>{}</title>", esc(t));
    }
    h.push_str("</rect>");
}
