// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'texte.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TexteEn extends Texte {
  TexteEn([String locale = 'en']) : super(locale);

  @override
  String get appTitel => 'Receipt Scanner';

  @override
  String get listeTitel => 'Receipts';

  @override
  String get filterAlle => 'All';

  @override
  String filterBrauchtBlick(int anzahl) {
    return 'Needs review ($anzahl)';
  }

  @override
  String get filterDiesenMonat => 'This month';

  @override
  String get filterLabel => 'Filter';

  @override
  String get aktionScannen => 'Scan';

  @override
  String get aktionGalerie => 'From gallery';

  @override
  String get aktionKatalog => 'Components';

  @override
  String get aktionMehr => 'More';

  @override
  String get aktionZurueck => 'Back';

  @override
  String get statusQueued => 'Queued';

  @override
  String get statusProcessing => 'Reading';

  @override
  String get statusNeedsReview => 'Needs review';

  @override
  String get statusOkAuto => 'Done';

  @override
  String get statusOkVerified => 'Verified';

  @override
  String get statusFailed => 'Error';

  @override
  String get marktUnbekannt => 'Unknown store';

  @override
  String get datumUnbekannt => 'Unknown date';

  @override
  String get betragUnbekannt => '–';

  @override
  String seitenAnzahl(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(anzahl, locale: localeName, other: '$anzahl pages', one: '1 page');
    return '$_temp0';
  }

  @override
  String belegKarteSemantik(String markt, String datum, String betrag, String status) {
    return '$markt, $datum, $betrag, $status';
  }

  @override
  String get wirdGeladen => 'Loading';

  @override
  String get leerListeTitel => 'No receipts yet';

  @override
  String get leerListeText => 'Scan your first receipt or pick photos from the gallery.';

  @override
  String get leerFilterTitel => 'Nothing to review';

  @override
  String get leerFilterText => 'All receipts in this view are done.';

  @override
  String get fehlerTitel => 'Something went wrong';

  @override
  String get fehlerText => 'The data could not be loaded.';

  @override
  String get fehlerErneut => 'Try again';

  @override
  String get detailTitel => 'Receipt';

  @override
  String abgleichBon(String betrag) {
    return 'Receipt $betrag';
  }

  @override
  String abgleichPositionen(String betrag) {
    return 'Items $betrag';
  }

  @override
  String abgleichDifferenz(String betrag) {
    return 'Difference $betrag';
  }

  @override
  String get abgleichOhneSumme => 'Total not read';

  @override
  String get abgleichStimmt => 'Total matches';

  @override
  String get abgleichNaechstesProblem => 'Next issue';

  @override
  String get positionenLeerTitel => 'No items yet';

  @override
  String get positionenLeerText => 'No items were found in this image.';

  @override
  String positionMenge(String menge) {
    return '$menge ×';
  }

  @override
  String positionEinzelpreis(String betrag) {
    return '$betrag each';
  }

  @override
  String positionStellen(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl spots in the image',
      one: '1 spot in the image',
    );
    return '$_temp0';
  }

  @override
  String get typArticle => 'Item';

  @override
  String get typDiscount => 'Discount';

  @override
  String get typCoupon => 'Coupon';

  @override
  String get typDeposit => 'Deposit';

  @override
  String get typDepositReturn => 'Deposit return';

  @override
  String get typStorno => 'Void';

  @override
  String get typFee => 'Fee';

  @override
  String get konfidenzPruefen => 'please check';

  @override
  String get konfidenzUnsicher => 'uncertain';

  @override
  String bildSemantik(int seite, int seiten) {
    return 'Receipt image, page $seite of $seiten';
  }

  @override
  String get bildFehlt => 'Image not available';

  @override
  String bildSeite(int seite, int seiten) {
    return '$seite/$seiten';
  }

  @override
  String erfassungHinzugefuegt(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl receipts added',
      one: '1 receipt added',
    );
    return '$_temp0';
  }

  @override
  String erfassungDuplikate(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl images were already there',
      one: '1 image was already there',
    );
    return '$_temp0';
  }

  @override
  String get erfassungFehler => 'Capture failed';

  @override
  String get erfassungAbgebrochen => 'No images added';

  @override
  String get katalogTitel => 'Components';

  @override
  String get katalogBetrag => 'Amount';

  @override
  String get katalogStatus => 'Status chip';

  @override
  String get katalogAbgleich => 'Reconciliation bar';

  @override
  String get katalogPosition => 'Item row';

  @override
  String get katalogKarte => 'Receipt card';

  @override
  String get katalogBild => 'Image viewer';

  @override
  String get katalogLeer => 'Empty state';

  @override
  String get katalogFehler => 'Error state';

  @override
  String get korrekturName => 'Name';

  @override
  String get korrekturMenge => 'Quantity';

  @override
  String get korrekturEinzelpreis => 'Unit price';

  @override
  String get korrekturBetrag => 'Amount';

  @override
  String get korrekturTyp => 'Type';

  @override
  String get mengeWeniger => 'Decrease quantity';

  @override
  String get mengeMehr => 'Increase quantity';

  @override
  String get aktionTeilen => 'Split';

  @override
  String get aktionZusammenfuehren => 'Merge';

  @override
  String get aktionKeinArtikel => 'Not an item';

  @override
  String get aktionVorzeichen => 'Sign';

  @override
  String get aktionFertig => 'Done';

  @override
  String get aktionRueckgaengig => 'Undo';

  @override
  String get aktionWiederholen => 'Redo';

  @override
  String get aktionSchliessen => 'Close';

  @override
  String get aktionEinzeln => 'Show individually';

  @override
  String get aktionZusammenfassen => 'Group equal items';

  @override
  String get aktionAuswahlBeenden => 'End selection';

  @override
  String get keinArtikelEntfernt => 'Removed as “not an item”';

  @override
  String get fehltZeile => 'Amount without item';

  @override
  String get fehltUebernehmen => 'Add as item';

  @override
  String auswahlAnzahl(int anzahl) {
    return '$anzahl selected';
  }

  @override
  String get alleGeprueft => 'All receipts are checked';

  @override
  String get betragUngueltig => 'Amount not readable';

  @override
  String get bildZeileGewaehlt => 'Selected line in the image';

  @override
  String get katalogEditor => 'Edit row';
}
