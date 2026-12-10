//! Zuordnung Soll ↔ Ist als Multimenge (Hungarian-Verfahren).
//!
//! Gleiche Positionen zählen einzeln: Zwei Soll-Positionen „MILCH 1,19“
//! brauchen zwei Ist-Positionen. Gesucht wird die Zuordnung mit den meisten
//! Paaren; bei Gleichstand gewinnt die mit ähnlicheren Namen und passender
//! Bildstelle.

/// Gewichte für ein mögliches Paar. `None` = darf nicht gepaart werden.
pub type Weight = Option<f64>;

/// Maximiert die Summe der Gewichte über eine Zuordnung (jede Zeile und
/// jede Spalte höchstens einmal). Liefert die Paare `(zeile, spalte)`.
///
/// O(n³), für Bons mit bis zu einigen hundert Positionen ausreichend.
pub fn max_weight_matching(weights: &[Vec<Weight>]) -> Vec<(usize, usize)> {
    let rows = weights.len();
    let cols = weights.first().map(|r| r.len()).unwrap_or(0);
    if rows == 0 || cols == 0 {
        return vec![];
    }
    let n = rows.max(cols);
    let max_w = weights
        .iter()
        .flatten()
        .filter_map(|w| *w)
        .fold(0.0_f64, f64::max);
    // Kostenmatrix (minimieren): nicht erlaubte Paare kosten max_w + 1,
    // sind also nie besser als „kein Paar“ und werden danach verworfen.
    let big = max_w + 1.0;
    let cost = |i: usize, j: usize| -> f64 {
        if i < rows && j < cols {
            match weights[i][j] {
                Some(w) => max_w - w,
                None => big,
            }
        } else {
            big
        }
    };
    // Klassisches Hungarian-Verfahren mit Potentialen (1-basiert).
    let inf = f64::INFINITY;
    let mut u = vec![0.0; n + 1];
    let mut v = vec![0.0; n + 1];
    let mut p = vec![0usize; n + 1];
    let mut way = vec![0usize; n + 1];
    for i in 1..=n {
        p[0] = i;
        let mut j0 = 0;
        let mut minv = vec![inf; n + 1];
        let mut used = vec![false; n + 1];
        loop {
            used[j0] = true;
            let i0 = p[j0];
            let mut delta = inf;
            let mut j1 = 0;
            for j in 1..=n {
                if !used[j] {
                    let cur = cost(i0 - 1, j - 1) - u[i0] - v[j];
                    if cur < minv[j] {
                        minv[j] = cur;
                        way[j] = j0;
                    }
                    if minv[j] < delta {
                        delta = minv[j];
                        j1 = j;
                    }
                }
            }
            for j in 0..=n {
                if used[j] {
                    u[p[j]] += delta;
                    v[j] -= delta;
                } else {
                    minv[j] -= delta;
                }
            }
            j0 = j1;
            if p[j0] == 0 {
                break;
            }
        }
        loop {
            let j1 = way[j0];
            p[j0] = p[j1];
            j0 = j1;
            if j0 == 0 {
                break;
            }
        }
    }
    let mut out = vec![];
    for j in 1..=n {
        let i = p[j];
        if i >= 1 && i - 1 < rows && j - 1 < cols && weights[i - 1][j - 1].is_some() {
            out.push((i - 1, j - 1));
        }
    }
    out.sort();
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn leer() {
        assert!(max_weight_matching(&[]).is_empty());
        assert!(max_weight_matching(&[vec![None]]).is_empty());
    }

    #[test]
    fn maximale_anzahl_vor_gewicht() {
        // Zeile 0 passt besser zu Spalte 0, aber nur so bekommen beide ein Paar.
        let w = vec![vec![Some(1009.0), Some(1001.0)], vec![Some(1008.0), None]];
        assert_eq!(max_weight_matching(&w), vec![(0, 1), (1, 0)]);
    }

    #[test]
    fn rechteckig() {
        let w = vec![vec![Some(1.0), Some(2.0), Some(3.0)]];
        assert_eq!(max_weight_matching(&w), vec![(0, 2)]);
        let w = vec![vec![Some(1.0)], vec![Some(2.0)], vec![None]];
        assert_eq!(max_weight_matching(&w), vec![(1, 0)]);
    }

    #[test]
    fn duplikate_zaehlen_einzeln() {
        // Zwei gleiche Soll-Positionen, eine Ist-Position.
        let w = vec![vec![Some(1010.0)], vec![Some(1010.0)]];
        assert_eq!(max_weight_matching(&w).len(), 1);
    }
}
