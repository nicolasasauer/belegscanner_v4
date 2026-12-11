// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texte.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class TexteDe extends Texte {
  TexteDe([String locale = 'de']) : super(locale);

  @override
  String get appTitel => 'Belegscanner';

  @override
  String get listeTitel => 'Belege';

  @override
  String get filterAlle => 'Alle';

  @override
  String filterBrauchtBlick(int anzahl) {
    return 'Braucht Blick ($anzahl)';
  }

  @override
  String get filterDiesenMonat => 'Diesen Monat';

  @override
  String get filterLabel => 'Filter';

  @override
  String get aktionScannen => 'Scannen';

  @override
  String get aktionGalerie => 'Aus Galerie';

  @override
  String get aktionKatalog => 'Komponenten';

  @override
  String get aktionMehr => 'Mehr';

  @override
  String get aktionZurueck => 'Zurück';

  @override
  String get statusQueued => 'Wartet';

  @override
  String get statusProcessing => 'Wird gelesen';

  @override
  String get statusNeedsReview => 'Braucht Blick';

  @override
  String get statusOkAuto => 'Fertig';

  @override
  String get statusOkVerified => 'Geprüft';

  @override
  String get statusFailed => 'Fehler';

  @override
  String get marktUnbekannt => 'Markt unbekannt';

  @override
  String get datumUnbekannt => 'Datum unbekannt';

  @override
  String get betragUnbekannt => '–';

  @override
  String seitenAnzahl(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(anzahl, locale: localeName, other: '$anzahl Seiten', one: '1 Seite');
    return '$_temp0';
  }

  @override
  String belegKarteSemantik(String markt, String datum, String betrag, String status) {
    return '$markt, $datum, $betrag, $status';
  }

  @override
  String get wirdGeladen => 'Wird geladen';

  @override
  String get leerListeTitel => 'Noch keine Belege';

  @override
  String get leerListeText => 'Scanne deinen ersten Kassenbon oder wähle Fotos aus der Galerie.';

  @override
  String get leerFilterTitel => 'Nichts zu prüfen';

  @override
  String get leerFilterText => 'Alle Belege in dieser Ansicht sind fertig.';

  @override
  String get fehlerTitel => 'Etwas ist schiefgelaufen';

  @override
  String get fehlerText => 'Die Daten konnten nicht geladen werden.';

  @override
  String get fehlerErneut => 'Erneut versuchen';

  @override
  String get detailTitel => 'Beleg';

  @override
  String abgleichBon(String betrag) {
    return 'Bon $betrag';
  }

  @override
  String abgleichPositionen(String betrag) {
    return 'Positionen $betrag';
  }

  @override
  String abgleichDifferenz(String betrag) {
    return 'Differenz $betrag';
  }

  @override
  String get abgleichOhneSumme => 'Summe nicht gelesen';

  @override
  String get abgleichStimmt => 'Summe stimmt';

  @override
  String get abgleichNaechstesProblem => 'Nächstes Problem';

  @override
  String get positionenLeerTitel => 'Noch keine Positionen';

  @override
  String get positionenLeerText => 'Auf diesem Bild wurden keine Positionen gefunden.';

  @override
  String positionMenge(String menge) {
    return '$menge ×';
  }

  @override
  String positionEinzelpreis(String betrag) {
    return 'je $betrag';
  }

  @override
  String positionStellen(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl Stellen im Bild',
      one: '1 Stelle im Bild',
    );
    return '$_temp0';
  }

  @override
  String get typArticle => 'Artikel';

  @override
  String get typDiscount => 'Rabatt';

  @override
  String get typCoupon => 'Coupon';

  @override
  String get typDeposit => 'Pfand';

  @override
  String get typDepositReturn => 'Leergut';

  @override
  String get typStorno => 'Storno';

  @override
  String get typFee => 'Gebühr';

  @override
  String get konfidenzPruefen => 'bitte prüfen';

  @override
  String get konfidenzUnsicher => 'unsicher';

  @override
  String bildSemantik(int seite, int seiten) {
    return 'Belegbild, Seite $seite von $seiten';
  }

  @override
  String get bildFehlt => 'Bild nicht verfügbar';

  @override
  String bildSeite(int seite, int seiten) {
    return '$seite/$seiten';
  }

  @override
  String erfassungHinzugefuegt(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl Belege hinzugefügt',
      one: '1 Beleg hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String erfassungDuplikate(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl Bilder waren schon vorhanden',
      one: '1 Bild war schon vorhanden',
    );
    return '$_temp0';
  }

  @override
  String get erfassungFehler => 'Erfassung fehlgeschlagen';

  @override
  String get erfassungAbgebrochen => 'Keine Bilder übernommen';

  @override
  String get katalogTitel => 'Komponenten';

  @override
  String get katalogBetrag => 'Betrag';

  @override
  String get katalogStatus => 'Statuschip';

  @override
  String get katalogAbgleich => 'Abgleich-Leiste';

  @override
  String get katalogPosition => 'Positionszeile';

  @override
  String get katalogKarte => 'Belegkarte';

  @override
  String get katalogBild => 'Bildbetrachter';

  @override
  String get katalogLeer => 'Leerzustand';

  @override
  String get katalogFehler => 'Fehlerzustand';

  @override
  String get korrekturName => 'Name';

  @override
  String get korrekturMenge => 'Menge';

  @override
  String get korrekturEinzelpreis => 'Einzelpreis';

  @override
  String get korrekturBetrag => 'Betrag';

  @override
  String get korrekturTyp => 'Typ';

  @override
  String get mengeWeniger => 'Menge verringern';

  @override
  String get mengeMehr => 'Menge erhöhen';

  @override
  String get aktionTeilen => 'Teilen';

  @override
  String get aktionZusammenfuehren => 'Zusammenführen';

  @override
  String get aktionKeinArtikel => 'Kein Artikel';

  @override
  String get aktionVorzeichen => 'Vorzeichen';

  @override
  String get aktionFertig => 'Fertig';

  @override
  String get aktionRueckgaengig => 'Rückgängig';

  @override
  String get aktionWiederholen => 'Wiederholen';

  @override
  String get aktionSchliessen => 'Schließen';

  @override
  String get aktionEinzeln => 'Einzeln anzeigen';

  @override
  String get aktionZusammenfassen => 'Gleiche zusammenfassen';

  @override
  String get aktionAuswahlBeenden => 'Auswahl beenden';

  @override
  String get keinArtikelEntfernt => 'Als „kein Artikel“ entfernt';

  @override
  String get fehltZeile => 'Betrag ohne Position';

  @override
  String get fehltUebernehmen => 'Als Position übernehmen';

  @override
  String auswahlAnzahl(int anzahl) {
    return '$anzahl ausgewählt';
  }

  @override
  String get alleGeprueft => 'Alle Belege sind geprüft';

  @override
  String get betragUngueltig => 'Betrag nicht lesbar';

  @override
  String get bildZeileGewaehlt => 'Gewählte Zeile im Bild';

  @override
  String get katalogEditor => 'Bearbeitungszeile';

  @override
  String get navBelege => 'Belege';

  @override
  String get navArtikel => 'Artikel';

  @override
  String get navAusgaben => 'Ausgaben';

  @override
  String get aktionSuchen => 'Suchen';

  @override
  String get sucheHinweis => 'Markt, Artikel, Kommentar';

  @override
  String get sucheLeeren => 'Suche leeren';

  @override
  String get leerSucheTitel => 'Nichts gefunden';

  @override
  String get leerSucheText => 'Andere oder weniger Wörter versuchen.';

  @override
  String get artikelTitel => 'Artikel';

  @override
  String artikelKaeufe(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(anzahl, locale: localeName, other: '$anzahl Käufe', one: '1 Kauf');
    return '$_temp0';
  }

  @override
  String preisJeKg(String preis) {
    return '$preis/kg';
  }

  @override
  String preisJeL(String preis) {
    return '$preis/l';
  }

  @override
  String preisTeurer(String betrag) {
    return '+$betrag seit letztem Kauf';
  }

  @override
  String preisGuenstiger(String betrag) {
    return '−$betrag seit letztem Kauf';
  }

  @override
  String get preisGleich => 'Preis unverändert';

  @override
  String get leerArtikelTitel => 'Noch keine Artikel';

  @override
  String get leerArtikelText => 'Artikel erscheinen hier, sobald Belege erkannt sind.';

  @override
  String artikelSemantik(String name, String kategorie, String kaeufe, String preis) {
    return '$name, $kategorie, $kaeufe, zuletzt $preis';
  }

  @override
  String get verlaufKaeufe => 'Käufe';

  @override
  String get verlaufSumme => 'Summe';

  @override
  String get verlaufGuenstigster => 'Günstigster';

  @override
  String get verlaufTeuerster => 'Teuerster';

  @override
  String get verlaufListe => 'Alle Käufe';

  @override
  String verlaufDiagramm(int anzahl, String min, String max) {
    String _temp0 = intl.Intl.pluralLogic(anzahl, locale: localeName, other: '$anzahl Käufe', one: '1 Kauf');
    return 'Preisverlauf, $_temp0, von $min bis $max';
  }

  @override
  String get kategorieLabel => 'Kategorie';

  @override
  String get kategorieOhne => 'Ohne Kategorie';

  @override
  String get kategorieWaehlen => 'Kategorie wählen';

  @override
  String kategorieGemerkt(String name) {
    return 'Gemerkt: gilt für alle „$name“.';
  }

  @override
  String get katLebensmittel => 'Lebensmittel';

  @override
  String get katObstGemuese => 'Obst und Gemüse';

  @override
  String get katMilchEier => 'Milchprodukte und Eier';

  @override
  String get katFleischFisch => 'Fleisch und Fisch';

  @override
  String get katBrotBackwaren => 'Brot und Backwaren';

  @override
  String get katVorrat => 'Vorrat';

  @override
  String get katTiefkuehl => 'Tiefkühl';

  @override
  String get katSuessesSnacks => 'Süßes und Snacks';

  @override
  String get katGetraenke => 'Getränke';

  @override
  String get katDrogerie => 'Drogerie';

  @override
  String get katHaushalt => 'Haushalt';

  @override
  String get katPfand => 'Pfand';

  @override
  String get katSonstiges => 'Sonstiges';

  @override
  String get ausgabenTitel => 'Ausgaben';

  @override
  String get ausgabenGesamt => 'Gesamt';

  @override
  String get monatVorher => 'Vorheriger Monat';

  @override
  String get monatNaechster => 'Nächster Monat';

  @override
  String get leerAusgabenTitel => 'Keine Ausgaben in diesem Monat';

  @override
  String get leerAusgabenText => 'Belege mit Kaufdatum in diesem Monat erscheinen hier.';

  @override
  String get katalogArtikel => 'Artikelzeile';

  @override
  String get katalogDiagramm => 'Preisdiagramm';

  @override
  String get aktionExport => 'Exportieren (ZIP)';

  @override
  String get aktionImport => 'Importieren';

  @override
  String get exportLaeuft => 'Export wird erstellt …';

  @override
  String get exportFehler => 'Export fehlgeschlagen.';

  @override
  String importNeu(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl Belege importiert',
      one: '1 Beleg importiert',
      zero: 'Keine neuen Belege',
    );
    return '$_temp0';
  }

  @override
  String importBekannt(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl waren schon vorhanden',
      one: '1 war schon vorhanden',
    );
    return '$_temp0';
  }

  @override
  String get importFehler => 'Import fehlgeschlagen: keine gültige Exportdatei.';

  @override
  String get aktionMelden => 'Erkennung melden';

  @override
  String get meldenTitel => 'Erkennung melden?';

  @override
  String get meldenText =>
      'Erstellt eine ZIP-Datei mit Bild, Texterkennung und deinem aktuellen Stand dieses Belegs, damit daraus ein Testfall werden kann. Sie enthält den echten Beleg: teile sie nur an einem vertrauenswürdigen Ort, etwa im privaten Testbons-Repo. Die App sendet nichts von selbst.';

  @override
  String get meldenOk => 'Datei erstellen';

  @override
  String get aktionAbbrechen => 'Abbrechen';

  @override
  String get meldenNichtMoeglich => 'Dieser Beleg ist noch nicht erkannt.';
}
