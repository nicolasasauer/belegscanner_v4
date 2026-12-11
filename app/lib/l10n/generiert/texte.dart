import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'texte_de.dart';
import 'texte_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Texte
/// returned by `Texte.of(context)`.
///
/// Applications need to include `Texte.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generiert/texte.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Texte.localizationsDelegates,
///   supportedLocales: Texte.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Texte.supportedLocales
/// property.
abstract class Texte {
  Texte(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Texte of(BuildContext context) {
    return Localizations.of<Texte>(context, Texte)!;
  }

  static const LocalizationsDelegate<Texte> delegate = _TexteDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('de'), Locale('en')];

  /// Name der App
  ///
  /// In de, this message translates to:
  /// **'Belegscanner'**
  String get appTitel;

  /// No description provided for @listeTitel.
  ///
  /// In de, this message translates to:
  /// **'Belege'**
  String get listeTitel;

  /// No description provided for @filterAlle.
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get filterAlle;

  /// No description provided for @filterBrauchtBlick.
  ///
  /// In de, this message translates to:
  /// **'Braucht Blick ({anzahl})'**
  String filterBrauchtBlick(int anzahl);

  /// No description provided for @filterDiesenMonat.
  ///
  /// In de, this message translates to:
  /// **'Diesen Monat'**
  String get filterDiesenMonat;

  /// No description provided for @filterLabel.
  ///
  /// In de, this message translates to:
  /// **'Filter'**
  String get filterLabel;

  /// No description provided for @aktionScannen.
  ///
  /// In de, this message translates to:
  /// **'Scannen'**
  String get aktionScannen;

  /// No description provided for @aktionGalerie.
  ///
  /// In de, this message translates to:
  /// **'Aus Galerie'**
  String get aktionGalerie;

  /// No description provided for @aktionKatalog.
  ///
  /// In de, this message translates to:
  /// **'Komponenten'**
  String get aktionKatalog;

  /// No description provided for @aktionMehr.
  ///
  /// In de, this message translates to:
  /// **'Mehr'**
  String get aktionMehr;

  /// No description provided for @aktionZurueck.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get aktionZurueck;

  /// No description provided for @statusQueued.
  ///
  /// In de, this message translates to:
  /// **'Wartet'**
  String get statusQueued;

  /// No description provided for @statusProcessing.
  ///
  /// In de, this message translates to:
  /// **'Wird gelesen'**
  String get statusProcessing;

  /// No description provided for @statusNeedsReview.
  ///
  /// In de, this message translates to:
  /// **'Braucht Blick'**
  String get statusNeedsReview;

  /// No description provided for @statusOkAuto.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get statusOkAuto;

  /// No description provided for @statusOkVerified.
  ///
  /// In de, this message translates to:
  /// **'Geprüft'**
  String get statusOkVerified;

  /// No description provided for @statusFailed.
  ///
  /// In de, this message translates to:
  /// **'Fehler'**
  String get statusFailed;

  /// No description provided for @marktUnbekannt.
  ///
  /// In de, this message translates to:
  /// **'Markt unbekannt'**
  String get marktUnbekannt;

  /// No description provided for @datumUnbekannt.
  ///
  /// In de, this message translates to:
  /// **'Datum unbekannt'**
  String get datumUnbekannt;

  /// No description provided for @betragUnbekannt.
  ///
  /// In de, this message translates to:
  /// **'–'**
  String get betragUnbekannt;

  /// No description provided for @seitenAnzahl.
  ///
  /// In de, this message translates to:
  /// **'{anzahl, plural, =1{1 Seite} other{{anzahl} Seiten}}'**
  String seitenAnzahl(int anzahl);

  /// No description provided for @belegKarteSemantik.
  ///
  /// In de, this message translates to:
  /// **'{markt}, {datum}, {betrag}, {status}'**
  String belegKarteSemantik(String markt, String datum, String betrag, String status);

  /// No description provided for @wirdGeladen.
  ///
  /// In de, this message translates to:
  /// **'Wird geladen'**
  String get wirdGeladen;

  /// No description provided for @leerListeTitel.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Belege'**
  String get leerListeTitel;

  /// No description provided for @leerListeText.
  ///
  /// In de, this message translates to:
  /// **'Scanne deinen ersten Kassenbon oder wähle Fotos aus der Galerie.'**
  String get leerListeText;

  /// No description provided for @leerFilterTitel.
  ///
  /// In de, this message translates to:
  /// **'Nichts zu prüfen'**
  String get leerFilterTitel;

  /// No description provided for @leerFilterText.
  ///
  /// In de, this message translates to:
  /// **'Alle Belege in dieser Ansicht sind fertig.'**
  String get leerFilterText;

  /// No description provided for @fehlerTitel.
  ///
  /// In de, this message translates to:
  /// **'Etwas ist schiefgelaufen'**
  String get fehlerTitel;

  /// No description provided for @fehlerText.
  ///
  /// In de, this message translates to:
  /// **'Die Daten konnten nicht geladen werden.'**
  String get fehlerText;

  /// No description provided for @fehlerErneut.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get fehlerErneut;

  /// No description provided for @detailTitel.
  ///
  /// In de, this message translates to:
  /// **'Beleg'**
  String get detailTitel;

  /// No description provided for @abgleichBon.
  ///
  /// In de, this message translates to:
  /// **'Bon {betrag}'**
  String abgleichBon(String betrag);

  /// No description provided for @abgleichPositionen.
  ///
  /// In de, this message translates to:
  /// **'Positionen {betrag}'**
  String abgleichPositionen(String betrag);

  /// No description provided for @abgleichDifferenz.
  ///
  /// In de, this message translates to:
  /// **'Differenz {betrag}'**
  String abgleichDifferenz(String betrag);

  /// No description provided for @abgleichOhneSumme.
  ///
  /// In de, this message translates to:
  /// **'Summe nicht gelesen'**
  String get abgleichOhneSumme;

  /// No description provided for @abgleichStimmt.
  ///
  /// In de, this message translates to:
  /// **'Summe stimmt'**
  String get abgleichStimmt;

  /// No description provided for @abgleichNaechstesProblem.
  ///
  /// In de, this message translates to:
  /// **'Nächstes Problem'**
  String get abgleichNaechstesProblem;

  /// No description provided for @positionenLeerTitel.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Positionen'**
  String get positionenLeerTitel;

  /// No description provided for @positionenLeerText.
  ///
  /// In de, this message translates to:
  /// **'Auf diesem Bild wurden keine Positionen gefunden.'**
  String get positionenLeerText;

  /// No description provided for @positionMenge.
  ///
  /// In de, this message translates to:
  /// **'{menge} ×'**
  String positionMenge(String menge);

  /// No description provided for @positionEinzelpreis.
  ///
  /// In de, this message translates to:
  /// **'je {betrag}'**
  String positionEinzelpreis(String betrag);

  /// No description provided for @positionStellen.
  ///
  /// In de, this message translates to:
  /// **'{anzahl, plural, =1{1 Stelle im Bild} other{{anzahl} Stellen im Bild}}'**
  String positionStellen(int anzahl);

  /// No description provided for @typArticle.
  ///
  /// In de, this message translates to:
  /// **'Artikel'**
  String get typArticle;

  /// No description provided for @typDiscount.
  ///
  /// In de, this message translates to:
  /// **'Rabatt'**
  String get typDiscount;

  /// No description provided for @typCoupon.
  ///
  /// In de, this message translates to:
  /// **'Coupon'**
  String get typCoupon;

  /// No description provided for @typDeposit.
  ///
  /// In de, this message translates to:
  /// **'Pfand'**
  String get typDeposit;

  /// No description provided for @typDepositReturn.
  ///
  /// In de, this message translates to:
  /// **'Leergut'**
  String get typDepositReturn;

  /// No description provided for @typStorno.
  ///
  /// In de, this message translates to:
  /// **'Storno'**
  String get typStorno;

  /// No description provided for @typFee.
  ///
  /// In de, this message translates to:
  /// **'Gebühr'**
  String get typFee;

  /// No description provided for @konfidenzPruefen.
  ///
  /// In de, this message translates to:
  /// **'bitte prüfen'**
  String get konfidenzPruefen;

  /// No description provided for @konfidenzUnsicher.
  ///
  /// In de, this message translates to:
  /// **'unsicher'**
  String get konfidenzUnsicher;

  /// No description provided for @bildSemantik.
  ///
  /// In de, this message translates to:
  /// **'Belegbild, Seite {seite} von {seiten}'**
  String bildSemantik(int seite, int seiten);

  /// No description provided for @bildFehlt.
  ///
  /// In de, this message translates to:
  /// **'Bild nicht verfügbar'**
  String get bildFehlt;

  /// No description provided for @bildSeite.
  ///
  /// In de, this message translates to:
  /// **'{seite}/{seiten}'**
  String bildSeite(int seite, int seiten);

  /// No description provided for @erfassungHinzugefuegt.
  ///
  /// In de, this message translates to:
  /// **'{anzahl, plural, =1{1 Beleg hinzugefügt} other{{anzahl} Belege hinzugefügt}}'**
  String erfassungHinzugefuegt(int anzahl);

  /// No description provided for @erfassungDuplikate.
  ///
  /// In de, this message translates to:
  /// **'{anzahl, plural, =1{1 Bild war schon vorhanden} other{{anzahl} Bilder waren schon vorhanden}}'**
  String erfassungDuplikate(int anzahl);

  /// No description provided for @erfassungFehler.
  ///
  /// In de, this message translates to:
  /// **'Erfassung fehlgeschlagen'**
  String get erfassungFehler;

  /// No description provided for @erfassungAbgebrochen.
  ///
  /// In de, this message translates to:
  /// **'Keine Bilder übernommen'**
  String get erfassungAbgebrochen;

  /// No description provided for @katalogTitel.
  ///
  /// In de, this message translates to:
  /// **'Komponenten'**
  String get katalogTitel;

  /// No description provided for @katalogBetrag.
  ///
  /// In de, this message translates to:
  /// **'Betrag'**
  String get katalogBetrag;

  /// No description provided for @katalogStatus.
  ///
  /// In de, this message translates to:
  /// **'Statuschip'**
  String get katalogStatus;

  /// No description provided for @katalogAbgleich.
  ///
  /// In de, this message translates to:
  /// **'Abgleich-Leiste'**
  String get katalogAbgleich;

  /// No description provided for @katalogPosition.
  ///
  /// In de, this message translates to:
  /// **'Positionszeile'**
  String get katalogPosition;

  /// No description provided for @katalogKarte.
  ///
  /// In de, this message translates to:
  /// **'Belegkarte'**
  String get katalogKarte;

  /// No description provided for @katalogBild.
  ///
  /// In de, this message translates to:
  /// **'Bildbetrachter'**
  String get katalogBild;

  /// No description provided for @katalogLeer.
  ///
  /// In de, this message translates to:
  /// **'Leerzustand'**
  String get katalogLeer;

  /// No description provided for @katalogFehler.
  ///
  /// In de, this message translates to:
  /// **'Fehlerzustand'**
  String get katalogFehler;

  /// No description provided for @korrekturName.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get korrekturName;

  /// No description provided for @korrekturMenge.
  ///
  /// In de, this message translates to:
  /// **'Menge'**
  String get korrekturMenge;

  /// No description provided for @korrekturEinzelpreis.
  ///
  /// In de, this message translates to:
  /// **'Einzelpreis'**
  String get korrekturEinzelpreis;

  /// No description provided for @korrekturBetrag.
  ///
  /// In de, this message translates to:
  /// **'Betrag'**
  String get korrekturBetrag;

  /// No description provided for @korrekturTyp.
  ///
  /// In de, this message translates to:
  /// **'Typ'**
  String get korrekturTyp;

  /// No description provided for @mengeWeniger.
  ///
  /// In de, this message translates to:
  /// **'Menge verringern'**
  String get mengeWeniger;

  /// No description provided for @mengeMehr.
  ///
  /// In de, this message translates to:
  /// **'Menge erhöhen'**
  String get mengeMehr;

  /// No description provided for @aktionTeilen.
  ///
  /// In de, this message translates to:
  /// **'Teilen'**
  String get aktionTeilen;

  /// No description provided for @aktionZusammenfuehren.
  ///
  /// In de, this message translates to:
  /// **'Zusammenführen'**
  String get aktionZusammenfuehren;

  /// No description provided for @aktionKeinArtikel.
  ///
  /// In de, this message translates to:
  /// **'Kein Artikel'**
  String get aktionKeinArtikel;

  /// No description provided for @aktionVorzeichen.
  ///
  /// In de, this message translates to:
  /// **'Vorzeichen'**
  String get aktionVorzeichen;

  /// No description provided for @aktionFertig.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get aktionFertig;

  /// No description provided for @aktionRueckgaengig.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get aktionRueckgaengig;

  /// No description provided for @aktionWiederholen.
  ///
  /// In de, this message translates to:
  /// **'Wiederholen'**
  String get aktionWiederholen;

  /// No description provided for @aktionSchliessen.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get aktionSchliessen;

  /// No description provided for @aktionEinzeln.
  ///
  /// In de, this message translates to:
  /// **'Einzeln anzeigen'**
  String get aktionEinzeln;

  /// No description provided for @aktionZusammenfassen.
  ///
  /// In de, this message translates to:
  /// **'Gleiche zusammenfassen'**
  String get aktionZusammenfassen;

  /// No description provided for @aktionAuswahlBeenden.
  ///
  /// In de, this message translates to:
  /// **'Auswahl beenden'**
  String get aktionAuswahlBeenden;

  /// No description provided for @keinArtikelEntfernt.
  ///
  /// In de, this message translates to:
  /// **'Als „kein Artikel“ entfernt'**
  String get keinArtikelEntfernt;

  /// No description provided for @fehltZeile.
  ///
  /// In de, this message translates to:
  /// **'Betrag ohne Position'**
  String get fehltZeile;

  /// No description provided for @fehltUebernehmen.
  ///
  /// In de, this message translates to:
  /// **'Als Position übernehmen'**
  String get fehltUebernehmen;

  /// No description provided for @auswahlAnzahl.
  ///
  /// In de, this message translates to:
  /// **'{anzahl} ausgewählt'**
  String auswahlAnzahl(int anzahl);

  /// No description provided for @alleGeprueft.
  ///
  /// In de, this message translates to:
  /// **'Alle Belege sind geprüft'**
  String get alleGeprueft;

  /// No description provided for @betragUngueltig.
  ///
  /// In de, this message translates to:
  /// **'Betrag nicht lesbar'**
  String get betragUngueltig;

  /// No description provided for @bildZeileGewaehlt.
  ///
  /// In de, this message translates to:
  /// **'Gewählte Zeile im Bild'**
  String get bildZeileGewaehlt;

  /// No description provided for @katalogEditor.
  ///
  /// In de, this message translates to:
  /// **'Bearbeitungszeile'**
  String get katalogEditor;
}

class _TexteDelegate extends LocalizationsDelegate<Texte> {
  const _TexteDelegate();

  @override
  Future<Texte> load(Locale locale) {
    return SynchronousFuture<Texte>(lookupTexte(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_TexteDelegate old) => false;
}

Texte lookupTexte(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return TexteDe();
    case 'en':
      return TexteEn();
  }

  throw FlutterError(
    'Texte.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
