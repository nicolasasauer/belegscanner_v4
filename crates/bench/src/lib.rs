//! `bench` als Bibliothek: Laden der Sets, Matching, Kennzahlen, Berichte.
//! Das Befehlszeilenwerkzeug steht in `main.rs`, die Doku in `docs/BENCH.md`.

pub mod matching;
pub mod report;
pub mod score;
pub mod set;

/// FNV-1a (64 Bit), damit die Vergabe überall gleich ist (auch im
/// Python-Generator).
pub fn fnv1a(s: &str) -> u64 {
    let mut h: u64 = 0xcbf29ce484222325;
    for b in s.as_bytes() {
        h ^= *b as u64;
        h = h.wrapping_mul(0x100000001b3);
    }
    h
}

/// Gruppen, die zum Holdout gehören: nach Hash sortiert, die ersten
/// `round(anteil · n)`.
pub fn holdout_groups(groups: &[String], anteil: f64) -> Vec<String> {
    let mut g: Vec<String> = groups.to_vec();
    g.sort();
    g.dedup();
    let n = (g.len() as f64 * anteil).round() as usize;
    g.sort_by_key(|x| (fnv1a(x), x.clone()));
    let mut out: Vec<String> = g.into_iter().take(n).collect();
    out.sort();
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn fnv_bekannt() {
        assert_eq!(fnv1a(""), 0xcbf29ce484222325);
        assert_eq!(fnv1a("a"), 0xaf63dc4c8601ec8c);
    }

    #[test]
    fn holdout_anteil_und_stabil() {
        let g: Vec<String> = (1..=10).map(|i| format!("K{i:03}")).collect();
        let h = holdout_groups(&g, 0.2);
        assert_eq!(h.len(), 2);
        let mut rev = g.clone();
        rev.reverse();
        assert_eq!(holdout_groups(&rev, 0.2), h, "Reihenfolge egal");
    }
}
