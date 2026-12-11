//! `bench` als Bibliothek: Laden der Sets, Matching, Kennzahlen, Berichte.
//! Das Befehlszeilenwerkzeug steht in `main.rs`, die Doku in `docs/BENCH.md`.

pub mod ki;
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

/// Gehört eine Gruppe zum Holdout? Entscheidet allein ihr Name
/// (FNV-1a mod 1000 < Anteil · 1000). So bleibt die Zuordnung stabil, wenn
/// das Set wächst: Ein Bon wechselt nie nachträglich zwischen Training und
/// Holdout. Der Anteil liegt im Mittel bei `anteil`.
pub fn is_holdout(group: &str, anteil: f64) -> bool {
    fnv1a(group) % 1000 < (anteil * 1000.0).round() as u64
}

/// Alle Holdout-Gruppen einer Liste, sortiert und ohne Doppelte.
pub fn holdout_groups(groups: &[String], anteil: f64) -> Vec<String> {
    let mut g: Vec<String> = groups
        .iter()
        .filter(|x| is_holdout(x, anteil))
        .cloned()
        .collect();
    g.sort();
    g.dedup();
    g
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
        let g: Vec<String> = (1..=1000).map(|i| format!("R{i:03}")).collect();
        let h = holdout_groups(&g, 0.2);
        assert!((150..=250).contains(&h.len()), "{}", h.len());
        // Wächst das Set, bleibt die Zuordnung der alten Gruppen gleich.
        let klein = holdout_groups(&g[..100], 0.2);
        assert!(klein.iter().all(|x| h.contains(x)));
        assert_eq!(
            h.iter().filter(|x| g[..100].contains(x)).count(),
            klein.len()
        );
    }
}
