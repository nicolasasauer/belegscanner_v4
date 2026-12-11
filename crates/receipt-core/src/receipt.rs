//! Beleg-Ergebnis einer Engine und Soll-Ergebnis (`truth.json`).
//!
//! Geld immer in Cent (ganze Zahlen, mit Vorzeichen). Formate und Schemas:
//! `schemas/result.schema.json`, `schemas/truth.schema.json`.

use serde::{Deserialize, Serialize};

use crate::checks::CheckResult;
use crate::ocr::BBox;

pub const RESULT_SCHEMA_VERSION: u32 = 1;
pub const TRUTH_SCHEMA_VERSION: u32 = 1;

/// Typ einer Position (Konzept 3.6, Datenmodell `item.type`).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Serialize, Deserialize, PartialOrd, Ord)]
#[serde(rename_all = "snake_case")]
pub enum ItemType {
    Article,
    Discount,
    Coupon,
    Deposit,
    DepositReturn,
    Storno,
    Fee,
}

impl ItemType {
    pub fn as_str(&self) -> &'static str {
        match self {
            ItemType::Article => "article",
            ItemType::Discount => "discount",
            ItemType::Coupon => "coupon",
            ItemType::Deposit => "deposit",
            ItemType::DepositReturn => "deposit_return",
            ItemType::Storno => "storno",
            ItemType::Fee => "fee",
        }
    }
}

/// Einheit der Menge.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Unit {
    Stk,
    Kg,
    L,
}

/// Konfidenzstufe eines Feldes (Konzept 3.8).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize, PartialOrd, Ord)]
#[serde(rename_all = "snake_case")]
pub enum Confidence {
    /// Keine Markierung.
    Sicher,
    /// Dezenter Punkt.
    Pruefen,
    /// Feld hervorgehoben, Beleg in „Braucht Blick“.
    Unsicher,
}

/// Stelle im Bild (für das Soll: Seite und Box der Quellzeile).
#[derive(Debug, Clone, Copy, PartialEq, Serialize, Deserialize)]
pub struct SourceRegion {
    pub page: u32,
    pub bbox: BBox,
}

/// Eine Position des Ergebnisses einer Engine.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Item {
    #[serde(rename = "type")]
    pub item_type: ItemType,
    pub name: String,
    /// Menge (Stück, kg oder l). Fehlt, wenn der Bon keine druckt (= 1).
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub qty: Option<f64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub unit: Option<Unit>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub unit_price_cents: Option<i64>,
    /// Betrag mit Vorzeichen (Rabatt, Leergut, Storno negativ).
    pub amount_cents: i64,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub tax_code: Option<String>,
    /// Identität der Position: die OCR-Zeilen- oder Wort-IDs, aus denen sie
    /// stammt. Zwei gleiche Bonzeilen ergeben zwei Positionen.
    #[serde(default)]
    pub source_line_ids: Vec<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub confidence: Option<Confidence>,
}

/// Zeile der MwSt-Tabelle.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct TaxLine {
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub code: Option<String>,
    /// Steuersatz in Promille (19 % = 190), damit es ganzzahlig bleibt.
    pub rate_permille: i64,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub net_cents: Option<i64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub tax_cents: Option<i64>,
    pub gross_cents: i64,
}

/// Händler.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize, Default)]
pub struct Store {
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub name: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub chain: Option<String>,
}

/// Zahlungsangaben (für die Prüfregel „Zahlung“).
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize, Default)]
pub struct Payment {
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub method: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub given_cents: Option<i64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub change_cents: Option<i64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub card_cents: Option<i64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub voucher_cents: Option<i64>,
    /// Trinkgeld (bezahlt über der gedruckten Summe, z. B. Karte = Summe +
    /// Trinkgeld). Keine Position.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub tip_cents: Option<i64>,
}

/// Selbsteinschätzung der Engine.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Status {
    /// Alle Prüfungen bestanden („grün“).
    Ok,
    /// Mindestens eine Prüfung gescheitert oder Felder unsicher.
    NeedsReview,
    /// Engine konnte nichts liefern.
    Failed,
}

/// Ergebnis einer Engine für einen Beleg.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct ReceiptResult {
    pub schema_version: u32,
    pub receipt_id: String,
    pub engine: String,
    pub engine_version: String,
    #[serde(default)]
    pub store: Store,
    /// Kaufdatum `JJJJ-MM-TT`.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub date: Option<String>,
    /// Uhrzeit `HH:MM`.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub time: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub currency: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub total_cents: Option<i64>,
    #[serde(default)]
    pub tax: Vec<TaxLine>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub payment: Option<Payment>,
    pub items: Vec<Item>,
    #[serde(default)]
    pub checks: Vec<CheckResult>,
    pub status: Status,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub runtime_ms: Option<f64>,
    /// Kosten in Mikro-Euro (Cloud-Engines), lokal 0.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub cost_micro_eur: Option<i64>,
    /// Freie Diagnose (z. B. gebildete Zeilen), wird nicht bewertet.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub debug: Option<serde_json::Value>,
}

/// Soll-Position.
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct TruthItem {
    #[serde(rename = "type")]
    pub item_type: ItemType,
    /// Name wie auf dem Bon gedruckt.
    pub name: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub qty: Option<f64>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub unit: Option<Unit>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub unit_price_cents: Option<i64>,
    pub amount_cents: i64,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub tax_code: Option<String>,
    /// Quellzeile im Bild.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub source: Option<SourceRegion>,
}

/// Zone eines Bons (Konzept 3.5).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Serialize, Deserialize, PartialOrd, Ord)]
#[serde(rename_all = "snake_case")]
pub enum Zone {
    Kopf,
    Positionen,
    Summe,
    Zahlung,
    Mwst,
    Fuss,
}

impl Truth {
    /// Gruppe (für den Holdout), sonst die Fall-ID.
    pub fn group_id(&self) -> &str {
        self.group.as_deref().unwrap_or(&self.receipt_id)
    }

    /// Soll aus einem Ergebnis: Positionen einzeln, wie sie sind, mit der
    /// Bildstelle ihrer Quellzeilen (Vereinigung der Boxen, Seite der
    /// ersten Zeile), wenn die OCR dabei ist. Für `bench draft` (Entwurf aus
    /// einer Engine) und den Feedback-Export der App (vom Nutzer
    /// korrigierter Stand). Die Fall-ID kommt aus der OCR, sonst aus dem
    /// Ergebnis.
    pub fn aus_ergebnis(
        r: &ReceiptResult,
        ocr: Option<&crate::ocr::OcrDocument>,
        note: Option<String>,
    ) -> Truth {
        let items = r
            .items
            .iter()
            .map(|it| TruthItem {
                item_type: it.item_type,
                name: it.name.clone(),
                qty: it.qty,
                unit: it.unit,
                unit_price_cents: it.unit_price_cents,
                amount_cents: it.amount_cents,
                tax_code: it.tax_code.clone(),
                source: ocr.and_then(|o| {
                    it.source_line_ids
                        .iter()
                        .filter_map(|id| o.bbox_of(id))
                        .reduce(|(p, a), (_, b)| (p, a.union(&b)))
                        .map(|(page, bbox)| SourceRegion { page, bbox })
                }),
            })
            .collect();
        Truth {
            schema_version: TRUTH_SCHEMA_VERSION,
            receipt_id: ocr.map_or_else(|| r.receipt_id.clone(), |o| o.receipt_id.clone()),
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
            note,
        }
    }
}

impl Zone {
    pub fn as_str(&self) -> &'static str {
        match self {
            Zone::Kopf => "kopf",
            Zone::Positionen => "positionen",
            Zone::Summe => "summe",
            Zone::Zahlung => "zahlung",
            Zone::Mwst => "mwst",
            Zone::Fuss => "fuss",
        }
    }
}

/// Zonengrenzen im Bild: von `top` bis `bottom` (Pixel) auf Seite `page`.
#[derive(Debug, Clone, Copy, PartialEq, Serialize, Deserialize)]
pub struct ZoneBand {
    pub zone: Zone,
    pub page: u32,
    pub top: f64,
    pub bottom: f64,
}

/// Soll-Ergebnis eines Belegs (`truth.json`).
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub struct Truth {
    pub schema_version: u32,
    pub receipt_id: String,
    /// Gruppe für Varianten desselben Bons (z. B. `K001` für `K001-flach`
    /// und `K001-foto`). Der Holdout wird je Gruppe vergeben.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub group: Option<String>,
    /// Zum Holdout (20 %): nie zum Optimieren von Regeln benutzen.
    #[serde(default)]
    pub holdout: bool,
    /// Merkmale des Bons (z. B. `duplikate`, `menge`, `gewicht`, `rabatt`,
    /// `pfand`, `storno`, `mehrseitig`, `foto`).
    #[serde(default)]
    pub tags: Vec<String>,
    #[serde(default)]
    pub store: Store,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub date: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub time: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub currency: Option<String>,
    pub total_cents: i64,
    #[serde(default)]
    pub tax: Vec<TaxLine>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub payment: Option<Payment>,
    pub items: Vec<TruthItem>,
    #[serde(default)]
    pub zones: Vec<ZoneBand>,
    /// Gedruckte Artikelanzahl („Anzahl Artikel: 7“), falls vorhanden.
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub printed_item_count: Option<u32>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub note: Option<String>,
}
