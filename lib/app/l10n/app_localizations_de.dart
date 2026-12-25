// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Start';

  @override
  String get homeEmpty => 'Noch keine Gegenstände';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get categoriesAndRooms => 'Kategorien & Räume';

  @override
  String get categoriesTab => 'Kategorien';

  @override
  String get roomsTab => 'Räume';

  @override
  String get unnamedItem => 'Ohne Namen';

  @override
  String get uncategorized => 'Ohne Kategorie';

  @override
  String get createNew => 'Neu erstellen';

  @override
  String get searchHint => 'Suchen';

  @override
  String get noResults => 'Keine Treffer';

  @override
  String get actionRename => 'Umbenennen';

  @override
  String get actionHide => 'Ausblenden';

  @override
  String get actionUnhide => 'Einblenden';

  @override
  String get actionDelete => 'Löschen';

  @override
  String get actionCancel => 'Abbrechen';

  @override
  String get actionSave => 'Speichern';

  @override
  String get hiddenBadge => 'Ausgeblendet';

  @override
  String get newCategoryTitle => 'Neue Kategorie';

  @override
  String get newRoomTitle => 'Neuer Raum';

  @override
  String get renameTitle => 'Umbenennen';

  @override
  String get nameLabel => 'Name';

  @override
  String get errNameRequired => 'Bitte einen Namen eingeben';

  @override
  String get errNameTooLong => 'Der Name darf höchstens 40 Zeichen lang sein';

  @override
  String get errNameDuplicate => 'Dieser Name wird bereits verwendet';

  @override
  String get errGeneric =>
      'Etwas ist schiefgelaufen. Bitte versuchen Sie es erneut.';

  @override
  String deleteTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gegenstände werden zu „Ohne Kategorie“ verschoben.',
      one: '1 Gegenstand wird zu „Ohne Kategorie“ verschoben.',
      zero: 'Es sind keine Gegenstände betroffen.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'Fernseher';

  @override
  String get catMobile => 'Smartphone';

  @override
  String get catLaptop => 'Computer';

  @override
  String get catAirConditioner => 'Klimaanlage';

  @override
  String get catWashingMachine => 'Waschmaschine';

  @override
  String get catRefrigerator => 'Kühlschrank';

  @override
  String get catWaterPurifier => 'Wasserfilter';

  @override
  String get catVehicle => 'Fahrzeug';

  @override
  String get catElectrical => 'Elektro / Wechselrichter';

  @override
  String get catFurniture => 'Möbel';

  @override
  String get catTools => 'Werkzeug';

  @override
  String get catJewelry => 'Schmuck';

  @override
  String get catOther => 'Sonstiges';

  @override
  String get roomLiving => 'Wohnzimmer';

  @override
  String get roomBedroom => 'Schlafzimmer';

  @override
  String get roomKitchen => 'Küche';

  @override
  String get roomBathroom => 'Badezimmer';

  @override
  String get roomOffice => 'Arbeitszimmer';

  @override
  String get roomGarage => 'Garage';

  @override
  String get roomBalcony => 'Balkon';

  @override
  String get itemFormNewTitle => 'Gegenstand hinzufügen';

  @override
  String get itemFormEditTitle => 'Gegenstand bearbeiten';

  @override
  String get closeTooltip => 'Schließen';

  @override
  String get fieldName => 'Name des Gegenstands';

  @override
  String get requiredMark => 'erforderlich';

  @override
  String get fieldCategory => 'Kategorie';

  @override
  String get fieldRoom => 'Raum';

  @override
  String get sectionPurchase => 'Kauf';

  @override
  String get fieldPurchaseDate => 'Kaufdatum';

  @override
  String get fieldPrice => 'Preis';

  @override
  String get fieldCurrency => 'Währung';

  @override
  String get fieldRetailer => 'Händler';

  @override
  String get sectionWarranty => 'Garantie';

  @override
  String get modeMonths => 'Monate';

  @override
  String get modeUntil => 'Ablaufdatum';

  @override
  String get fieldMonths => 'Monate';

  @override
  String get monthsSuffix => 'Monate';

  @override
  String get fieldExpiryDate => 'Garantie läuft ab am';

  @override
  String warrantyExpires(String date) {
    return 'Läuft ab: $date';
  }

  @override
  String get sectionProduct => 'Produktdetails';

  @override
  String get fieldBrand => 'Marke';

  @override
  String get fieldModel => 'Modell';

  @override
  String get fieldSerial => 'Seriennummer';

  @override
  String get fieldBarcode => 'Barcode';

  @override
  String get fieldInvoiceNo => 'Rechnungsnummer';

  @override
  String get fieldNotes => 'Notizen';

  @override
  String get clearDate => 'Datum löschen';

  @override
  String get errItemNameTooLong =>
      'Der Name darf höchstens 160 Zeichen lang sein';

  @override
  String get errPurchaseInFuture =>
      'Das Kaufdatum darf nicht in der Zukunft liegen';

  @override
  String get errNeedPurchaseDate =>
      'Für die Berechnung des Ablaufs wird das Kaufdatum benötigt';

  @override
  String get errEndBeforePurchase =>
      'Das Ablaufdatum darf nicht vor dem Kaufdatum liegen';

  @override
  String get errPriceNegative => 'Der Preis darf nicht negativ sein';

  @override
  String get errPriceInvalid => 'Bitte einen gültigen Betrag eingeben';

  @override
  String get errMonthsRange => 'Bitte 0 bis 600 Monate eingeben';

  @override
  String errFieldTooLong(int max) {
    return 'Zu lang (höchstens $max Zeichen)';
  }

  @override
  String get discardTitle => 'Änderungen verwerfen?';

  @override
  String get discardKeepEditing => 'Weiter bearbeiten';

  @override
  String get discardConfirm => 'Verwerfen';

  @override
  String get draftFoundTitle => 'Sie haben einen nicht gespeicherten Entwurf';

  @override
  String get draftRestore => 'Wiederherstellen';

  @override
  String get saveErrNotFound => 'Dieser Gegenstand existiert nicht mehr.';

  @override
  String get saveErrStale =>
      'Dieser Gegenstand wurde anderswo geändert. Gehen Sie zurück und öffnen Sie ihn erneut.';

  @override
  String get saveErrCrypto =>
      'Die verschlüsselten Daten konnten nicht geschützt oder gelesen werden.';

  @override
  String get saveErrStorage => 'Nicht genügend Speicherplatz.';

  @override
  String get loadErrCrypto =>
      'Die verschlüsselten Daten können nicht gelesen werden. Stellen Sie sie aus einer Sicherung wieder her.';

  @override
  String get loadErrNotFound => 'Gegenstand nicht gefunden.';

  @override
  String get navReminders => 'Erinnerungen';

  @override
  String get navReports => 'Berichte';

  @override
  String get emptyHomeTitle => 'Beginnen Sie mit Ihrem teuersten Gegenstand';

  @override
  String get emptyHomeBody =>
      'Fügen Sie Ihren ersten Gegenstand hinzu. Smart Warranty verfolgt seine Garantie und erinnert Sie vor dem Ablauf.';

  @override
  String get emptyHomeAction => 'Gegenstand hinzufügen';

  @override
  String get homeGreetingMorning => 'Guten Morgen';

  @override
  String get homeGreetingNoon => 'Guten Mittag';

  @override
  String get homeGreetingAfternoon => 'Guten Nachmittag';

  @override
  String get homeGreetingEvening => 'Guten Abend';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Gegenstand hinzufügen';

  @override
  String get quickAddScanReceipt => 'Beleg scannen';

  @override
  String get quickAddScanReceiptHint => 'Füllt Name, Datum und Preis aus';

  @override
  String get quickAddManual => 'Manuell eingeben';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kostenlose Scans diesen Monat übrig',
      one: '1 kostenloser Scan diesen Monat übrig',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'Keine kostenlosen Scans mehr in diesem Monat';

  @override
  String quickAddOcrBadge(int count) {
    return 'Noch $count';
  }

  @override
  String get quickAddManualHint => 'Nur den Namen eingeben';

  @override
  String get quickAddPickPhoto => 'Foto';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr =>
      'Datei wird angehängt, nicht automatisch gelesen';

  @override
  String get receiptTip =>
      'Legen Sie den Beleg bei gutem Licht auf eine dunkle Fläche';

  @override
  String get cameraPrimerBody =>
      'Kamerazugriff erlauben, um den Beleg zu fotografieren? Das Foto bleibt auf Ihrem Gerät.';

  @override
  String get cameraDeniedBody =>
      'Der Kamerazugriff wurde nicht erlaubt. Sie können weiterhin ein vorhandenes Foto auswählen.';

  @override
  String get cameraBlockedBody =>
      'Der Kamerazugriff ist ausgeschaltet. Schalten Sie ihn in den Systemeinstellungen ein oder wählen Sie ein vorhandenes Foto.';

  @override
  String get cameraAllow => 'Erlauben';

  @override
  String get cameraChoosePhoto => 'Foto auswählen';

  @override
  String get openSettings => 'Einstellungen öffnen';

  @override
  String get actionClose => 'Schließen';

  @override
  String get fabAddItem => 'Gegenstand hinzufügen';

  @override
  String itemDeleted(String name) {
    return '$name gelöscht';
  }

  @override
  String get actionUndo => 'Rückgängig';

  @override
  String get actionRestore => 'Wiederherstellen';

  @override
  String get recentlyDeletedTitle => 'Zuletzt gelöscht';

  @override
  String get recentlyDeletedEmpty => 'Nichts gelöscht';

  @override
  String get recentlyDeletedNote =>
      'Gelöschte Gegenstände werden 30 Tage lang aufbewahrt, damit Sie sie wiederherstellen können.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'noch $count Tage',
      one: 'noch 1 Tag',
    );
    return 'Gelöscht am $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '$name wiederhergestellt';
  }

  @override
  String restoreItemSemantics(String name) {
    return '$name wiederherstellen';
  }

  @override
  String get actionEdit => 'Bearbeiten';

  @override
  String menuActionsFor(String name) {
    return 'Aktionen für $name';
  }

  @override
  String get menuActions => 'Aktionen';

  @override
  String get statusActive => 'In Garantie';

  @override
  String get statusExpiringSoon => 'Läuft bald ab';

  @override
  String get statusExpired => 'Abgelaufen';

  @override
  String get statusNone => 'Keine Garantieangaben';

  @override
  String get remainingLastDay => 'Heute ist der letzte Garantietag';

  @override
  String get expiredYesterday => 'Gestern abgelaufen';

  @override
  String get warrantyNoInfo => 'Noch keine Garantieangaben';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Monate',
      one: '1 Monat',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Jahre',
      one: '1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return 'noch $text';
  }

  @override
  String expiredAgo(String text) {
    return 'Vor $text abgelaufen';
  }

  @override
  String get attachStripLabel => 'Anhänge';

  @override
  String get attachAddPhoto => 'Foto';

  @override
  String get attachAddReceipt => 'Beleg';

  @override
  String get attachSheetTitle => 'Datei hinzufügen';

  @override
  String get attachKindHeading => 'Dateityp';

  @override
  String get kindPhoto => 'Foto';

  @override
  String get kindReceipt => 'Beleg';

  @override
  String get kindWarrantyCard => 'Garantiekarte';

  @override
  String get kindManual => 'Anleitung';

  @override
  String get kindServiceBill => 'Servicerechnung';

  @override
  String get kindOther => 'Sonstiges';

  @override
  String get attachSourceCamera => 'Foto aufnehmen';

  @override
  String get attachSourceGallery => 'Foto auswählen';

  @override
  String get attachSourcePdf => 'PDF auswählen';

  @override
  String get attachRemove => 'Datei entfernen';

  @override
  String get attachProcessing => 'Datei wird verarbeitet';

  @override
  String get actionProcessing => 'Wird verarbeitet';

  @override
  String get attachErrStorageFull =>
      'Der Speicher ist voll. Geben Sie Speicherplatz frei und versuchen Sie es erneut.';

  @override
  String get attachErrTooLarge => 'Diese Datei ist zu groß (höchstens 25 MB).';

  @override
  String get attachErrUnsupported =>
      'Nur JPEG-, PNG-, WebP- und PDF-Dateien werden unterstützt.';

  @override
  String get attachErrCorrupt => 'Diese Datei konnte nicht gelesen werden.';

  @override
  String get attachErrNotFound => 'Datei nicht gefunden.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Gegenstand gespeichert, aber $count Dateien konnten nicht angehängt werden.',
      one:
          'Gegenstand gespeichert, aber 1 Datei konnte nicht angehängt werden.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Duplizieren';

  @override
  String get actionShareInfo => 'Infos teilen';

  @override
  String savedNamed(String name) {
    return '$name gespeichert';
  }

  @override
  String get itemDuplicated => 'Gegenstand dupliziert';

  @override
  String get openInvoice => 'Beleg öffnen';

  @override
  String get addWarrantyInfo => 'Garantie hinzufügen';

  @override
  String get detailSectionProduct => 'Produkt';

  @override
  String get serialShow => 'Anzeigen';

  @override
  String get serialHide => 'Ausblenden';

  @override
  String get serialCopy => 'Kopieren';

  @override
  String get serialCopied => 'Seriennummer kopiert';

  @override
  String itemCopyName(String name) {
    return '$name (Kopie)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Fotos & Dokumente ($count)';
  }

  @override
  String get viewerActionShare => 'Teilen';

  @override
  String get viewerActionChangeKind => 'Typ ändern';

  @override
  String get viewerChangeKindTitle => 'Dateityp ändern';

  @override
  String get viewerEncryptedNote =>
      'Dateien sind auf diesem Gerät verschlüsselt. Beim Teilen wird eine entschlüsselte Kopie gesendet.';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'Seite $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'Seite $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return 'Seite $page von $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'Es werden nur die ersten $count Seiten angezeigt';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, Datei $index von $total';
  }

  @override
  String get homeSearchHint => 'Gegenstände, Marke, Seriennummer suchen…';

  @override
  String get clearSearch => 'Suche löschen';

  @override
  String get filterAll => 'Alle';

  @override
  String get sortLabel => 'Sortieren';

  @override
  String get sortExpiry => 'Zuerst ablaufende';

  @override
  String get sortName => 'Name';

  @override
  String get sortPurchaseDate => 'Kaufdatum';

  @override
  String get sortPrice => 'Preis';

  @override
  String get noMatchesTitle => 'Keine Gegenstände gefunden';

  @override
  String get clearFilters => 'Filter zurücksetzen';

  @override
  String get settingsExpiringTitle => 'Schwelle für „Läuft bald ab“';

  @override
  String get settingsExpiringHint =>
      'Gegenstände, deren Garantie innerhalb dieser Tage endet, gelten als bald ablaufend.';

  @override
  String get attentionTitle => 'Braucht Aufmerksamkeit';

  @override
  String get overviewSubtitle => 'Alle Ihre Garantien an einem Ort';

  @override
  String get ringCaption => 'in Garantie';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent % der Gegenstände mit Datum in Garantie, $inWarranty von $tracked: $active noch lange gültig, $soon laufen bald ab, $expired abgelaufen';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return 'In Garantie: $inWarranty von $tracked mit Datum';
  }

  @override
  String get overviewLegendActive => 'Noch lange gültig';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, zum Filtern tippen';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gegenstände',
      one: '1 Gegenstand',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Gesamtwert der gekauften Gegenstände';

  @override
  String get reportsAddPrice =>
      'Fügen Sie einen Kaufpreis hinzu, um den Gesamtwert zu sehen';

  @override
  String reportsActive(int count) {
    return '$count in Garantie';
  }

  @override
  String get reportsTimelineTitle => 'Garantieende in den nächsten 12 Monaten';

  @override
  String reportsTimelinePeak(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gegenstände',
      one: '1 Gegenstand',
    );
    return 'Höchstwert: $month, $_temp0';
  }

  @override
  String get reportsTimelineNone =>
      'In den nächsten 12 Monaten endet keine Garantie';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'Balkendiagramm der Garantieabläufe in den nächsten 12 Monaten. Die Tabelle darunter listet jeden Monat auf.';

  @override
  String get reportsTableToggle => 'Als Tabelle anzeigen';

  @override
  String get reportsTableMonth => 'Monat';

  @override
  String get reportsTableCount => 'Ablaufende Gegenstände';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count Gegenstände';
  }

  @override
  String get reportsBreakdownTitle => 'Nach Raum';

  @override
  String get benefitBreakdown => 'Wertaufteilung nach Raum und Kategorie';

  @override
  String get reportsBreakdownByCategory => 'Nach Kategorie';

  @override
  String get reportsNoRoom => 'Kein Raum';

  @override
  String reportsBreakdownRest(int count) {
    return 'Weitere ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return '$items in anderen Währungen nicht enthalten';
  }

  @override
  String get reportsBreakdownLocked =>
      'Mit Premium sehen, was jeder Raum wert ist';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'PDF-Bericht für die Versicherung exportieren';

  @override
  String get reportPdfTitle => 'Garantiebericht für die Versicherung';

  @override
  String reportPdfGenerated(String date) {
    return 'Erstellt am $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Eigentümer: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Gegenstände: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'In Garantie: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Gesamtwert: $amount';
  }

  @override
  String get reportPdfColumnItem => 'Gegenstand';

  @override
  String get reportPdfColumnBrandModel => 'Marke / Modell';

  @override
  String get reportPdfColumnSerial => 'Seriennr.';

  @override
  String get reportPdfColumnPurchased => 'Gekauft';

  @override
  String get reportPdfColumnPrice => 'Preis';

  @override
  String get reportPdfColumnStatus => 'Garantie';

  @override
  String get reportPdfAppendix => 'Anhang: Belege';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Beleg: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return '$count Bilder konnten nicht in diesen Bericht aufgenommen werden';
  }

  @override
  String get reportPdfFooter => 'Preise wie vom Eigentümer erfasst';

  @override
  String reportPdfPage(String page, String total) {
    return 'Seite $page / $total';
  }

  @override
  String get reportExportTitle => 'PDF-Bericht für die Versicherung';

  @override
  String get reportScopeTitle => 'Was enthalten sein soll';

  @override
  String get reportScopeStatus => 'Status';

  @override
  String get reportScopePick => 'Auswählen…';

  @override
  String get reportOptPhotos => 'Fotos der Gegenstände einbeziehen';

  @override
  String get reportOptReceipts => 'Belege im Anhang einbeziehen';

  @override
  String get reportOptMask => 'Seriennummern ausblenden';

  @override
  String get reportOptMaskHint => 'Nur die letzten 4 Zeichen werden angezeigt';

  @override
  String get reportOptOwner => 'Name des Eigentümers (optional)';

  @override
  String get reportPreviewTitle => 'Vorschau von Seite 1';

  @override
  String get reportPreviewEmpty => 'Keine Gegenstände in diesem Umfang';

  @override
  String get reportPreviewFailed =>
      'Die Vorschau konnte nicht angezeigt werden';

  @override
  String get reportExportAction => 'Exportieren & teilen';

  @override
  String reportGenerating(int done, int total) {
    return 'PDF wird erstellt… $done/$total Gegenstände';
  }

  @override
  String get reportFontJapanese => 'Japanisch';

  @override
  String get reportFontKorean => 'Koreanisch';

  @override
  String get reportFontChineseSimplified => 'Chinesisch (vereinfacht)';

  @override
  String get reportFontChineseTraditional => 'Chinesisch (traditionell)';

  @override
  String get reportFontNeededTitle => 'Schriftart herunterladen?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'Dieser Bericht benötigt die Schriftart $fonts ($size), um seinen Text anzuzeigen. Sie wird einmal heruntergeladen und auf diesem Gerät gespeichert.';
  }

  @override
  String get reportFontDownload => 'Herunterladen';

  @override
  String reportFontDownloading(int percent) {
    return 'Schriftart wird heruntergeladen… $percent %';
  }

  @override
  String get reportFontFailedTitle => 'Schriftart nicht heruntergeladen';

  @override
  String get reportFontFailedBody =>
      'Sie können jetzt exportieren, aber einige Zeichen erscheinen eventuell als Kästchen.';

  @override
  String get reportFontExportAnyway => 'Trotzdem exportieren';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'Die Schriftart $fonts ($size) wird beim Export heruntergeladen.';
  }

  @override
  String reportSkippedSnack(int count) {
    return '$count Bilder konnten nicht in den Bericht aufgenommen werden';
  }

  @override
  String get reportExportFailed => 'Das PDF konnte nicht erstellt werden';

  @override
  String get notifChannelWarranty => 'Garantie-Erinnerungen';

  @override
  String get notifChannelMaintenance => 'Wartung';

  @override
  String get notifChannelCustom => 'Eigene Erinnerungen';

  @override
  String get notifTitleLastDay => 'Heute ist der letzte Garantietag';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Noch $days Tage Garantie',
      one: 'Noch 1 Tag Garantie',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'Garantie läuft bald ab';

  @override
  String notifBodyLastDay(String item) {
    return '$item: Heute noch prüfen';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: Prüfen Sie den Gegenstand und nehmen Sie bei Bedarf die Garantie in Anspruch';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: Die Garantie endet am $date (noch $days Tage). Vorher prüfen?';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count Garantien laufen bald ab';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: heute';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: noch $days Tage';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'Eine Garantie läuft bald ab. Öffnen Sie die App, um sie anzusehen.';

  @override
  String get notifGroupHiddenBody => 'Öffnen Sie die App, um sie anzusehen.';

  @override
  String get notifActionView => 'Ansehen';

  @override
  String get notifActionSnoozeSevenDays => '7 Tage verschieben';

  @override
  String get notifActionSnoozeToLastDay => 'Auf letzten Tag verschieben';

  @override
  String get notifActionDone => 'Erledigt';

  @override
  String get notifActionMute => 'Nicht mehr erinnern';

  @override
  String remSegUpcoming(int count) {
    return 'Anstehend ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'Überfällig ($count)';
  }

  @override
  String get remSegDone => 'Erledigt';

  @override
  String get remGroupToday => 'Heute';

  @override
  String get remGroupThisWeek => 'Diese Woche';

  @override
  String get remGroupThisMonth => 'Diesen Monat';

  @override
  String get remGroupLater => 'Später';

  @override
  String remNextDates(String dates) {
    return 'Spätere Erinnerungen: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'Ende: $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Nächste Erinnerung: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Letzte Erinnerung: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Als erledigt markiert ($milestone)';
  }

  @override
  String get remActionDone => 'Erledigt';

  @override
  String get remDoneSnack => 'Als erledigt markiert';

  @override
  String get remSnoozedSevenDays => 'Um 7 Tage verschoben';

  @override
  String get remSnoozedToLastDay => 'Auf den letzten Tag verschoben';

  @override
  String get remEmptyUpcoming => 'Keine anstehenden Erinnerungen';

  @override
  String get remEmptyUpcomingBody =>
      'Garantie- und eigene Erinnerungen erscheinen hier.';

  @override
  String get remEmptyOverdue => 'Keine überfälligen Erinnerungen';

  @override
  String get remEmptyOverdueBody =>
      'Überfällige, nicht erledigte Erinnerungen erscheinen hier.';

  @override
  String get remEmptyDone => 'Keine erledigten Erinnerungen';

  @override
  String get remEmptyDoneBody =>
      'Als erledigt markierte Erinnerungen erscheinen hier.';

  @override
  String remBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Erinnerungen brauchen Aufmerksamkeit',
      one: '1 Erinnerung braucht Aufmerksamkeit',
    );
    return '$_temp0';
  }

  @override
  String get setRemSection => 'Erinnerungen';

  @override
  String get setRemEnabled => 'Garantie-Erinnerungen';

  @override
  String get setRemOffsets => 'Standard-Erinnerungstage';

  @override
  String get setRemTime => 'Uhrzeit der Erinnerung';

  @override
  String remOffsetsValue(String days) {
    return '$days Tage vorher';
  }

  @override
  String get remOffsetsSheetHint =>
      'Wählen Sie, wann Sie vor Ablauf der Garantie erinnert werden möchten.';

  @override
  String get remOffsetOnDay => 'Am letzten Tag';

  @override
  String get remOffsetsUseDefault => 'Standard verwenden';

  @override
  String get remOffsetsNeedOne => 'Wählen Sie mindestens eine Option';

  @override
  String get formRemSection => 'Erinnerungen';

  @override
  String get formRemSwitch => 'Mich an diese Garantie erinnern';

  @override
  String formRemOffsets(String value) {
    return 'Erinnern vorher: $value Tage';
  }

  @override
  String detailRemRow(int count) {
    return 'Erinnerungen ($count anstehend)';
  }

  @override
  String get detailRemOff => 'Garantie-Erinnerungen: aus';

  @override
  String get remBannerOff => 'Benachrichtigungen sind ausgeschaltet';

  @override
  String get remBannerEnable => 'Einschalten';

  @override
  String get primerTitle => 'Rechtzeitig erinnert werden';

  @override
  String get primerBody =>
      'Smart Warranty kann Sie vor Ablauf einer Garantie benachrichtigen. Erinnerungen bleiben auf diesem Gerät.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty kann Sie benachrichtigen, wenn eine Erinnerung fällig ist. Erinnerungen bleiben auf diesem Gerät.';

  @override
  String get primerAllow => 'Erlauben';

  @override
  String get primerLater => 'Nicht jetzt';

  @override
  String get notifHiddenCustomBody =>
      'Sie haben eine Erinnerung. Öffnen Sie die App, um sie anzusehen.';

  @override
  String get remAdd => 'Erinnerung hinzufügen';

  @override
  String get remDeletedSnack => 'Erinnerung gelöscht';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'alle $days Tage',
      one: 'jeden Tag',
    );
    return 'Wiederholt sich $_temp0';
  }

  @override
  String get remFormNewTitle => 'Neue Erinnerung';

  @override
  String get remFormEditTitle => 'Erinnerung bearbeiten';

  @override
  String get remFieldItem => 'Gegenstand';

  @override
  String get remFieldTitle => 'Titel';

  @override
  String get remFieldDate => 'Datum';

  @override
  String get remFieldTime => 'Uhrzeit';

  @override
  String get remFieldRepeat => 'Wiederholung';

  @override
  String get remRepeatNone => 'Keine Wiederholung';

  @override
  String get remRepeatEveryN => 'Tagesintervall';

  @override
  String get remRepeatDaysField => 'Tage zwischen den Erinnerungen';

  @override
  String get remErrItem => 'Wählen Sie einen Gegenstand';

  @override
  String get remNoItemsTitle => 'Zuerst einen Gegenstand hinzufügen';

  @override
  String get remNoItemsBody =>
      'Eine Erinnerung gehört zu einem Gegenstand. Füge einen hinzu und lege dann die Erinnerung an.';

  @override
  String get remErrTitle => 'Bitte einen Titel eingeben';

  @override
  String get remErrTitleLong => 'Höchstens 80 Zeichen verwenden';

  @override
  String get remErrDate => 'Wählen Sie ein Datum';

  @override
  String get remErrPast => 'Wählen Sie heute oder ein späteres Datum';

  @override
  String get remErrRepeat => 'Verwenden Sie eine Zahl von 1 bis 365';

  @override
  String get scanReviewTitle => 'Details prüfen';

  @override
  String get scanDiscardTitle => 'Gescannte Angaben verwerfen?';

  @override
  String get scanReading => 'Beleg wird gelesen…';

  @override
  String scanFoundCount(int count) {
    return '$count Angaben gefunden';
  }

  @override
  String get scanFromReceipt => 'Vom Beleg';

  @override
  String get scanTapToEnter => '—  (zum Eingeben tippen)';

  @override
  String scanReceiptSays(String value) {
    return 'Auf dem Beleg: $value';
  }

  @override
  String get scanUseValue => 'Übernehmen';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'Letztes Mal haben Sie $duration für $name eingegeben';
  }

  @override
  String get scanNothingRead =>
      'Auf dem Beleg konnte kein Text gelesen werden. Sie können die Angaben weiterhin von Hand eingeben – das Foto ist angehängt.';

  @override
  String get scanRetake => 'Neu aufnehmen';

  @override
  String get scanMoreDetails => 'Weitere Details';

  @override
  String get scanZoomReceipt => 'Belegfoto vergrößern';

  @override
  String get quickAddScanCode => 'Code scannen';

  @override
  String get codeScanTitle => 'Code scannen';

  @override
  String get codeScanHint =>
      'Richten Sie die Kamera auf einen Barcode oder QR-Code';

  @override
  String get codeManual => 'Code manuell eingeben';

  @override
  String get codeManualLabel => 'Code';

  @override
  String get codeFlashTooltip => 'Blitz';

  @override
  String get codeCameraError =>
      'Die Kamera konnte nicht gestartet werden. Du kannst den Code weiterhin von Hand eingeben.';

  @override
  String codeMatchTitle(String name) {
    return 'Sie haben $name bereits gespeichert';
  }

  @override
  String get codeUseAsSerial => 'Als Seriennummer verwenden?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'Der Code sieht wie eine Seriennummer aus: $serial';
  }

  @override
  String get codeNotSerial => 'Nein';

  @override
  String get codePrimerBody =>
      'Kamerazugriff erlauben, um Codes zu scannen? Nichts verlässt Ihr Gerät.';

  @override
  String get codeDeniedBody =>
      'Der Kamerazugriff wurde nicht erlaubt, daher können keine Codes gescannt werden.';

  @override
  String get codeBlockedBody =>
      'Der Kamerazugriff ist ausgeschaltet. Schalten Sie ihn in den Systemeinstellungen ein, um Codes zu scannen.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'Voller Schutz für Ihre Haushaltsgegenstände';

  @override
  String get benefitItems => 'Unbegrenzt viele Gegenstände';

  @override
  String get benefitPdf => 'PDF-Berichte für die Versicherung';

  @override
  String get benefitBackup => 'Sicherungen mit Fotos und Belegen';

  @override
  String get benefitAppLock => 'App-Sperre';

  @override
  String get benefitOcr => 'Unbegrenztes Scannen von Belegen';

  @override
  String get benefitAttachments => 'Unbegrenzt viele Dateien pro Gegenstand';

  @override
  String get benefitCsv => 'CSV-Export';

  @override
  String get planYearly => 'Jahresabo';

  @override
  String get planMonthly => 'Monatsabo';

  @override
  String get planLifetime => 'Lebenslang';

  @override
  String pricePerYear(String price) {
    return '$price/Jahr';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/Monat';
  }

  @override
  String paywallSave(int percent) {
    return '$percent % sparen';
  }

  @override
  String paywallTrialDays(int days) {
    return '$days Tage kostenlos testen';
  }

  @override
  String get paywallTrialGeneric => 'Kostenlose Testphase';

  @override
  String paywallCtaTrialDays(int days) {
    return '$days Tage kostenlos testen';
  }

  @override
  String get paywallCtaTrial => 'Kostenlos testen';

  @override
  String get paywallCtaBuy => 'Kaufen';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'Nach $days Tagen Testphase automatische Verlängerung für $price bis zur Kündigung. Jederzeit über Google Play kündbar.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'Nach der kostenlosen Testphase automatische Verlängerung für $price bis zur Kündigung. Jederzeit über Google Play kündbar.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. Automatische Verlängerung bis zur Kündigung. Jederzeit über Google Play kündbar.';
  }

  @override
  String get paywallLifetimeTerms =>
      'Einmalige Zahlung, keine automatische Verlängerung.';

  @override
  String get paywallClose => 'Schließen';

  @override
  String get paywallRestore => 'Käufe wiederherstellen';

  @override
  String get paywallTerms => 'Nutzungsbedingungen';

  @override
  String get paywallPrivacy => 'Datenschutz';

  @override
  String get paywallOfferingError =>
      'Die Angebote konnten nicht geladen werden.';

  @override
  String get paywallBuying => 'Ihr Kauf wird verarbeitet';

  @override
  String get paywallPending =>
      'Ihr Kauf steht noch aus. Premium wird aktiviert, sobald er abgeschlossen ist.';

  @override
  String get paywallFailed =>
      'Der Kauf ist nicht zustande gekommen. Bitte versuchen Sie es später erneut.';

  @override
  String get paywallWelcomeTitle => 'Willkommen bei Premium';

  @override
  String get paywallContinue => 'Weiter';

  @override
  String get restoreDone => 'Premium wiederhergestellt.';

  @override
  String get restoreNone => 'Kein Kauf zum Wiederherstellen gefunden.';

  @override
  String get restoreFailed =>
      'Die Wiederherstellung ist fehlgeschlagen. Ihre Daten wurden nicht geändert.';

  @override
  String get purchaseRestoreFailed =>
      'Käufe konnten nicht wiederhergestellt werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get restoreBackupAction => 'Backup wiederherstellen';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Premium ansehen';

  @override
  String itemsLimitTitle(int limit) {
    return 'Sie haben $limit/$limit kostenlose Gegenstände verwendet';
  }

  @override
  String get itemsLimitBody =>
      'Mit Premium können Sie beliebig viele Gegenstände hinzufügen. Ihre vorhandenen bleiben unverändert.';

  @override
  String get settingsSecuritySection => 'Sicherheit';

  @override
  String get lockSettingTitle => 'App-Sperre';

  @override
  String get lockAutoLockTitle => 'Sperren nach';

  @override
  String get lockTimeoutImmediate => 'Sofort';

  @override
  String get lockTimeout1m => '1 Minute';

  @override
  String get lockTimeout5m => '5 Minuten';

  @override
  String get lockScreenTitle => 'Smart Warranty ist gesperrt';

  @override
  String get lockScreenBody =>
      'Mit Fingerabdruck, Gesicht oder Bildschirmsperre öffnen. Der Inhalt ist in der Übersicht der letzten Apps ausgeblendet.';

  @override
  String get lockUnlock => 'Entsperren';

  @override
  String get lockAuthReasonUnlock => 'Smart Warranty entsperren';

  @override
  String get lockAuthReasonEnable =>
      'Bestätigen, um die App-Sperre einzuschalten';

  @override
  String get lockAuthReasonDisable =>
      'Bestätigen, um die App-Sperre auszuschalten';

  @override
  String get lockEnableTitle => 'App-Sperre einschalten';

  @override
  String get lockEnableBody =>
      'Bei aktiver App-Sperre zeigen Benachrichtigungen keine Namen von Gegenständen an. Die App-Sperre verhindert nur, dass andere Personen die App öffnen; sie fügt keine zusätzliche Verschlüsselung hinzu.';

  @override
  String get lockEnableConfirm => 'Einschalten';

  @override
  String get lockNoScreenLockTitle =>
      'Richten Sie zuerst eine Bildschirmsperre ein';

  @override
  String get lockNoScreenLockBody =>
      'Die App-Sperre nutzt die Bildschirmsperre Ihres Telefons. Richten Sie in den Systemeinstellungen eine ein und versuchen Sie es dann erneut.';

  @override
  String get lockOpenSecuritySettings => 'Sicherheitseinstellungen öffnen';

  @override
  String get lockTurnedOffTitle => 'App-Sperre ausgeschaltet';

  @override
  String get lockTurnedOffBody =>
      'Ihr Telefon hat keine Bildschirmsperre mehr, daher wurde die App-Sperre ausgeschaltet. Richten Sie eine Bildschirmsperre ein und schalten Sie die App-Sperre in den Einstellungen wieder ein.';

  @override
  String get settingsUpgradeShort => 'Upgraden';

  @override
  String get settingsManageShort => 'Verwalten';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '$used/$limit kostenlose Gegenstände genutzt';
  }

  @override
  String get backupLastToday => 'Heute';

  @override
  String backupLastDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get backupLastNever => 'Noch nie';

  @override
  String get settingsPremiumActive => 'Premium ist aktiv';

  @override
  String get settingsPremiumLifetime => 'Lebenslang';

  @override
  String settingsPremiumUntil(String date) {
    return 'Gültig bis $date';
  }

  @override
  String get settingsAppearanceSection => 'Darstellung';

  @override
  String get settingsThemeTitle => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get settingsComfortTitle => 'Komfortansicht';

  @override
  String get settingsComfortHint =>
      'Größerer Text und größere Schaltflächen, Beschriftungen unter Symbolen, einfachere Karten.';

  @override
  String get settingsDynamicColorTitle => 'Dynamische Farben';

  @override
  String get settingsDynamicColorHint =>
      'Die Akzentfarbe des Systems verwenden. Erfordert Android 12 oder neuer. Die Farben des Garantiestatus bleiben gleich.';

  @override
  String get comfortPreviewItemName => 'Waschmaschine';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Waschküche';

  @override
  String get onboardingSkip => 'Überspringen';

  @override
  String get onboardingContinue => 'Weiter';

  @override
  String get onboardingStart => 'Los geht’s';

  @override
  String get onboardingStep1Title => 'Alle Belege an einem Ort';

  @override
  String get onboardingStep1Body =>
      'Fotografieren Sie Belege und Garantiekarten und finden Sie sie in 2 Sekunden wieder';

  @override
  String get onboardingStep2Title => 'Verpassen Sie nie eine Garantiefrist';

  @override
  String get onboardingStep2Body =>
      'Erinnerungen 30 Tage und 7 Tage vorher sowie am Ablauftag';

  @override
  String get onboardingStep3Title => 'Privat auf Ihrem Telefon';

  @override
  String get onboardingStep3Body =>
      'Kein Konto nötig. Belege, Seriennummern und Notizen sind verschlüsselt und bleiben nur auf diesem Telefon';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get quickSetupTitle => 'Schnelleinrichtung';

  @override
  String get quickSetupSubtitle => 'Wähle eine Währung und eine Darstellung.';

  @override
  String get quickSetupCurrencyHint =>
      'Für neue Artikel und Summen. Nach deiner Sprache gewählt.';

  @override
  String get onboardingStep1Note =>
      'Kein Konto nötig · Daten bleiben auf deinem Telefon';

  @override
  String get onboardingStep2Note =>
      'Du kannst die Erinnerungszeiten jederzeit in den Einstellungen ändern';

  @override
  String get onboardingStep3Note =>
      'App mit Fingerabdruck oder Gesicht sperren';

  @override
  String get quickSetupBadge => 'Letzter Schritt';

  @override
  String get quickSetupNote =>
      'Du kannst das später in den Einstellungen ändern';

  @override
  String get quickSetupPreview => 'Vorschau';

  @override
  String get settingsCurrencyTitle => 'Währung';

  @override
  String get currencyPickerTitle => 'Währung auswählen';

  @override
  String get currencySearchHint => 'Nach Währungscode suchen';

  @override
  String get settingsBackupSection => 'Sicherung & Übertragung';

  @override
  String get settingsOrganizeSection => 'Ordnung';

  @override
  String get settingsBackupSub => 'Deine Gegenstände in einer Datei sichern';

  @override
  String get settingsRestoreSub =>
      'Gegenstände aus einer Sicherung zurückholen';

  @override
  String get settingsImportSub => 'Gegenstände aus einer Tabelle hinzufügen';

  @override
  String get settingsExportSub => 'Deine Liste als Tabelle speichern';

  @override
  String get backupTitle => 'Sichern';

  @override
  String get restoreTitle => 'Wiederherstellen';

  @override
  String get backupStepContent => 'Inhalt';

  @override
  String get backupStepPassword => 'Passwort';

  @override
  String get backupStepSave => 'Speichern';

  @override
  String backupFreeWarning(int files) {
    return 'Diese Sicherung enthält $files Fotos und Belege nicht. Belege sind Ihr Nachweis bei einem Garantieanspruch. Premium sichert alles.';
  }

  @override
  String get backupThumbsOnly => 'Nur Vorschaubilder behalten';

  @override
  String get backupTooLarge =>
      'Diese Sicherung ist größer als 2 GB. Behalten Sie nur Vorschaubilder, um sie zu verkleinern.';

  @override
  String get backupTooLargeThumbs =>
      'Diese Sicherung ist immer noch größer als 2 GB, weil Belege und Dokumente im Original bleiben.';

  @override
  String get backupContinue => 'Weiter';

  @override
  String get backupPasswordLabel => 'Passwort';

  @override
  String get backupPasswordConfirm => 'Passwort bestätigen';

  @override
  String get backupPasswordShow => 'Passwort anzeigen';

  @override
  String get backupPasswordHide => 'Passwort ausblenden';

  @override
  String get backupPasswordHelp => 'Mindestens 8 Zeichen';

  @override
  String get backupPasswordTooShort => 'Verwenden Sie mindestens 8 Zeichen';

  @override
  String get backupPasswordMismatch => 'Die Passwörter stimmen nicht überein';

  @override
  String get backupStrengthWeak => 'Schwach';

  @override
  String get backupStrengthFair => 'Mittel';

  @override
  String get backupStrengthStrong => 'Stark';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty kann dieses Passwort nicht wiederherstellen. Bewahren Sie es sicher auf.';

  @override
  String get backupPasswordSaved => 'Ich habe das Passwort sicher aufbewahrt';

  @override
  String get backupNotEstimated => 'Nicht geschätzt';

  @override
  String get backupMissingLength =>
      'Geben Sie ein Passwort mit mindestens 8 Zeichen ein.';

  @override
  String get backupMissingConfirm => 'Geben Sie dasselbe Passwort erneut ein.';

  @override
  String get backupMissingTick =>
      'Setzen Sie den Haken, sobald Sie das Passwort gesichert haben.';

  @override
  String get backupSaving => 'Sicherung wird erstellt…';

  @override
  String backupProgress(int done, int total) {
    return '$done von $total';
  }

  @override
  String get backupPicking =>
      'Wählen Sie, wo die Datei gespeichert werden soll';

  @override
  String get backupNotSavedTitle => 'Noch nicht gespeichert';

  @override
  String get backupNotSavedBody =>
      'Die Sicherung ist fertig, aber Sie haben noch keinen Speicherort gewählt.';

  @override
  String get backupChooseLocation => 'Speicherort wählen';

  @override
  String get backupLeave => 'Verlassen';

  @override
  String backupDoneTitle(int items) {
    return '$items Gegenstände gesichert';
  }

  @override
  String get backupDoneTip =>
      'Bewahren Sie die Datei nicht nur auf diesem Telefon auf, zum Beispiel in Google Drive oder auf einem Computer. Geht das Telefon verloren, können Sie trotzdem wiederherstellen.';

  @override
  String backupDoneSkippedFields(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Felder konnten nicht gelesen werden und bleiben leer',
      one: '1 Feld konnte nicht gelesen werden und bleibt leer',
    );
    return '$_temp0';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Dateien konnten nicht gelesen werden und fehlen in der Sicherung',
      one: '1 Datei konnte nicht gelesen werden und fehlt in der Sicherung',
    );
    return '$_temp0';
  }

  @override
  String get backupDone => 'Fertig';

  @override
  String get backupFailedStorage =>
      'Nicht genügend freier Speicherplatz für die Sicherung.';

  @override
  String get backupFailedGeneric =>
      'Die Sicherung konnte nicht erstellt werden.';

  @override
  String get backupTryAgain => 'Erneut versuchen';

  @override
  String get backupStopTitle => 'Sicherung abbrechen?';

  @override
  String get backupStopBody => 'Die unvollständige Datei wird gelöscht.';

  @override
  String get backupStopConfirm => 'Abbrechen';

  @override
  String get backupKeepGoing => 'Fortsetzen';

  @override
  String get backupContentHeading => 'Was wird gesichert?';

  @override
  String get backupStatItems => 'Gegenstände';

  @override
  String get backupStatFiles => 'Fotos & Dokumente';

  @override
  String backupLastAt(String when) {
    return 'Letzte Sicherung: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'Kleinere Datei, etwa $size. Belege bleiben in voller Größe.';
  }

  @override
  String get backupEncryptedNote =>
      'Die Sicherungsdatei wird mit dem Passwort verschlüsselt, das Sie im nächsten Schritt festlegen.';

  @override
  String get backupPasswordHeading => 'Passwort für die Sicherung festlegen';

  @override
  String get backupBack => 'Zurück';

  @override
  String get backupDoneBody =>
      'Fotos und Belege sind in der Datei, verschlüsselt mit Ihrem Passwort.';

  @override
  String get backupDoneBodyNoFiles =>
      'Fotos und Belege sind nicht in dieser Datei. Sie ist mit Ihrem Passwort verschlüsselt.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items Gegenstände · $files Dateien · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items Gegenstände · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Wählen Sie die Sicherungsdatei (.swbackup) aus, die Sie wiederherstellen möchten.';

  @override
  String get restoreChooseFile => 'Datei auswählen';

  @override
  String restorePasswordPrompt(String name) {
    return 'Geben Sie das Passwort für $name ein';
  }

  @override
  String get restoreOpen => 'Öffnen';

  @override
  String get restoreWrongPassword => 'Falsches Passwort';

  @override
  String get restoreErrCorrupted =>
      'Die Sicherungsdatei ist beschädigt oder unvollständig. Auf diesem Telefon wurde nichts geändert.';

  @override
  String get restoreErrNotBackup => 'Dies ist keine Smart-Warranty-Sicherung.';

  @override
  String get restoreErrNewer =>
      'Diese Sicherung wurde mit einer neueren Version der App erstellt. Aktualisieren Sie die App und versuchen Sie es erneut.';

  @override
  String get restoreNoFiles =>
      'Diese Sicherung enthält keine Fotos oder Belege.';

  @override
  String get restoreThumbsOnly =>
      'Einige Fotos in dieser Sicherung sind nur Vorschaubilder.';

  @override
  String get restoreUpdateExisting =>
      'Vorhandene Gegenstände aktualisieren, wenn die Sicherung neuer ist';

  @override
  String get restoreAction => 'Wiederherstellen';

  @override
  String get restoring => 'Wird wiederhergestellt…';

  @override
  String get restoreKeepOpenNote =>
      'Lass die App geöffnet, bis die Wiederherstellung abgeschlossen ist.';

  @override
  String restoreDoneTitle(int added) {
    return '$added Gegenstände wiederhergestellt';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '$count bereits vorhandene Gegenstände wurden übersprungen';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '$count Gegenstände wurden aktualisiert';
  }

  @override
  String restoreDoneFiles(int count) {
    return '$count Dateien konnten nicht wiederhergestellt werden';
  }

  @override
  String restoreDamaged(int count) {
    return '$count beschädigte Einträge können nicht wiederhergestellt werden';
  }

  @override
  String get restoreFailedStorage =>
      'Nicht genügend freier Speicherplatz zum Wiederherstellen. Geben Sie Speicherplatz auf diesem Telefon frei und versuchen Sie es erneut. Ihre Daten wurden nicht geändert.';

  @override
  String get restoreRetryNote =>
      'Die letzte Wiederherstellung wurde nicht abgeschlossen. Ihre Daten wurden nicht geändert. Geben Sie das Passwort ein, um es erneut zu versuchen.';

  @override
  String get restoreChooseOther => 'Andere Datei auswählen';

  @override
  String get backupBannerTitle => 'Sichern Sie Ihre Gegenstände';

  @override
  String get backupBannerBody =>
      'Es sind mehr als 30 Tage vergangen. Erstellen Sie eine Sicherung, damit ein verlorenes Telefon Ihre Belege nicht mitnimmt.';

  @override
  String get backupBannerAction => 'Sichern';

  @override
  String get backupBannerDismiss => 'Schließen';

  @override
  String get csvImportTitle => 'CSV importieren';

  @override
  String get csvExportTitle => 'CSV exportieren';

  @override
  String get csvPickPrompt =>
      'Wählen Sie eine CSV-Datei aus. Die Spalten werden automatisch zugeordnet und Sie können sie im nächsten Schritt anpassen.';

  @override
  String get csvPickAction => 'Datei auswählen';

  @override
  String get csvErrTooLarge => 'Die Datei ist größer als 5 MB.';

  @override
  String get csvErrUnreadable => 'Die Datei konnte nicht gelesen werden.';

  @override
  String get csvErrEmpty => 'Die Datei enthält keine Datenzeilen.';

  @override
  String csvFileSummary(int rows, int columns) {
    String _temp0 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows Zeilen',
      one: '1 Zeile',
    );
    String _temp1 = intl.Intl.pluralLogic(
      columns,
      locale: localeName,
      other: '$columns Spalten',
      one: '1 Spalte',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get csvAutoDetected => 'automatisch erkannt';

  @override
  String get csvMapTitle => 'Spalten den Feldern von Smart Warranty zuordnen';

  @override
  String get csvMapSkip => 'Überspringen';

  @override
  String get csvMapUnrecognized => 'Nicht erkannt';

  @override
  String get csvMapFileColumn => 'Spalte in der Datei';

  @override
  String get csvMapNameRequired =>
      'Ordnen Sie dem Feld „Name“ eine Spalte zu, um fortzufahren';

  @override
  String get csvPreviewTitle => 'Vorschau der ersten Zeile';

  @override
  String csvPreviewRow(int row) {
    return 'Zeile $row';
  }

  @override
  String csvImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeilen importieren',
      one: '1 Zeile importieren',
    );
    return '$_temp0';
  }

  @override
  String get csvImportFailed =>
      'Import nicht möglich. Es wurde nichts hinzugefügt.';

  @override
  String csvOverLimitTitle(int count) {
    return '$count weitere Gegenstände erfordern Premium';
  }

  @override
  String get csvOverLimitBody =>
      'Der kostenlose Tarif fasst 25 Gegenstände. Führen Sie ein Upgrade durch, um den Rest hinzuzufügen.';

  @override
  String get csvViewErrors => 'Fehlerzeilen anzeigen';

  @override
  String get csvErrorsTitle => 'Zeilen mit Fehlern';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Zeile $row: $reasons';
  }

  @override
  String get csvShareErrors => 'Teilen';

  @override
  String get csvDone => 'Fertig';

  @override
  String get csvRowDateInvalid => 'Das Datum ist ungültig';

  @override
  String get csvRowPriceUnreadable => 'Der Preis kann nicht gelesen werden';

  @override
  String get csvRowMonthsUnreadable =>
      'Die Garantiemonate können nicht gelesen werden';

  @override
  String get csvRowCategoryTooLong => 'Der Kategoriename ist zu lang';

  @override
  String get csvRowRoomTooLong => 'Der Raumname ist zu lang';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'Name';

  @override
  String get csvFieldCategory => 'Kategorie';

  @override
  String get csvFieldRoom => 'Raum';

  @override
  String get csvFieldBrand => 'Marke';

  @override
  String get csvFieldModel => 'Modell';

  @override
  String get csvFieldSerial => 'Seriennummer';

  @override
  String get csvFieldBarcode => 'Barcode';

  @override
  String get csvFieldPurchaseDate => 'Kaufdatum';

  @override
  String get csvFieldPrice => 'Preis';

  @override
  String get csvFieldCurrency => 'Währung';

  @override
  String get csvFieldRetailer => 'Händler';

  @override
  String get csvFieldInvoiceNo => 'Rechnungsnummer';

  @override
  String get csvFieldWarrantyMonths => 'Garantiemonate';

  @override
  String get csvFieldWarrantyEnd => 'Garantieende';

  @override
  String get csvFieldStatus => 'Status';

  @override
  String get csvFieldNotes => 'Notizen';

  @override
  String get csvExportDelimiter => 'Trennzeichen';

  @override
  String get csvDelimComma => 'Komma ( , )';

  @override
  String get csvDelimSemicolon => 'Semikolon ( ; )';

  @override
  String get csvExportHint =>
      'Verwenden Sie ein Semikolon, wenn Ihre Tabellenkalkulation alles in einer Spalte öffnet.';

  @override
  String get csvExportAction => 'Exportieren';

  @override
  String get csvExportFailed => 'Die Datei konnte nicht exportiert werden.';

  @override
  String get settingsVersionTitle => 'Version';

  @override
  String get diagnosticsTitle => 'Diagnose';

  @override
  String get diagnosticsScheduled => 'Geplante Erinnerungen';

  @override
  String get diagnosticsSchedulerError => 'Letzter Planerfehler';

  @override
  String get diagnosticsAppError => 'Letzter App-Fehler';

  @override
  String get diagnosticsNone => 'Keine';

  @override
  String get diagnosticsDataSize => 'Datengröße';

  @override
  String get galleryTitle => 'Design-Galerie';

  @override
  String get galleryItemFridge => 'Kühlschrank';

  @override
  String get galleryItemWasher => 'Waschmaschine';

  @override
  String get galleryItemMicrowave => 'Mikrowelle';

  @override
  String get galleryItemFan => 'Standventilator';

  @override
  String get galleryRoom => 'Küche';

  @override
  String get galleryPaywallTitle => 'Limit von 25 Gegenständen';

  @override
  String get galleryPaywallBody =>
      'Führen Sie ein Upgrade durch, um beliebig viele hinzuzufügen.';

  @override
  String get galleryButtonSave => 'Speichern';

  @override
  String get galleryButtonTonal => 'Tonal';

  @override
  String get galleryButtonCancel => 'Abbrechen';

  @override
  String get galleryButtonText => 'Text';

  @override
  String get galleryEmptyTitle => 'Noch keine Gegenstände';

  @override
  String get galleryEmptyBody =>
      'Fügen Sie Ihren ersten Gegenstand hinzu, um seine Garantie zu verfolgen.';

  @override
  String get galleryEmptyAction => 'Gegenstand hinzufügen';

  @override
  String get settingsSupportSection => 'Support';

  @override
  String get feedbackTitle => 'Feedback senden';

  @override
  String get feedbackSubtitle => 'Schreiben Sie uns mit Ihren Geräteangaben';

  @override
  String get feedbackPreviewTitle => 'Vorschau Ihrer E-Mail';

  @override
  String get feedbackPreviewNote =>
      'Ihre E-Mail enthält nur diese Angaben. Ihre Gegenstände werden nie mitgesendet.';

  @override
  String feedbackDevice(String value) {
    return 'Gerät: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'App-Version: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'Sprache: $value';
  }

  @override
  String get feedbackSend => 'Senden';

  @override
  String get feedbackSubject => 'Smart-Warranty-Feedback';

  @override
  String feedbackNoMail(String email) {
    return 'Keine E-Mail-App gefunden. Adresse kopiert: $email';
  }

  @override
  String get rateTitle => 'App bewerten';

  @override
  String get shareTitle => 'Einem Freund empfehlen';

  @override
  String shareText(String url) {
    return 'Ich verwalte meine Garantien in Smart Warranty. Die App ist privat und funktioniert offline: $url';
  }

  @override
  String get settingsLegalSection => 'Rechtliches';

  @override
  String get privacyPolicyTitle => 'Datenschutzerklärung';

  @override
  String get termsTitle => 'Nutzungsbedingungen';

  @override
  String get licensesTitle => 'Open-Source-Lizenzen';

  @override
  String get settingsDangerSection => 'Gefahrenbereich';

  @override
  String get wipeTitle => 'Alle Daten löschen';

  @override
  String get wipeSubtitle =>
      'Alle Gegenstände, Dateien und Einstellungen auf diesem Gerät löschen';

  @override
  String get wipeDialogTitle => 'Alle Daten löschen?';

  @override
  String get wipeDialogBody =>
      'Alle Gegenstände, Fotos, Dokumente, Erinnerungen und Einstellungen auf diesem Gerät werden gelöscht und können nicht wiederhergestellt werden. Sicherungsdateien (.swbackup) und bereits exportierte CSV-Dateien bleiben dort, wo Sie sie gespeichert haben. Ihr Premium-Abo gehört zu Ihrem Google-Play-Konto und ist nicht betroffen.';

  @override
  String get wipeConfirmWord => 'LÖSCHEN';

  @override
  String wipeTypePrompt(String word) {
    return 'Geben Sie zur Bestätigung $word ein';
  }

  @override
  String get wipeConfirmButton => 'Alles löschen';

  @override
  String get wipeRunning => 'Wird gelöscht…';

  @override
  String get wipeFailed =>
      'Es konnte nicht alles gelöscht werden. Bitte versuchen Sie es erneut.';

  @override
  String get wipeRetry => 'Erneut versuchen';

  @override
  String get actionRetry => 'Erneut versuchen';

  @override
  String get actionGoBack => 'Zurück';

  @override
  String get unreadableTitle => 'Verschlüsselungsschlüssel verloren';

  @override
  String get unreadableBody =>
      'Seriennummern, Rechnungsnummern, Notizen und Anhänge können nicht mehr gelesen werden. Alles andere bleibt erhalten.';

  @override
  String get unreadableAction => 'Schlüssel zurücksetzen';

  @override
  String get keyResetDialogTitle => 'Verschlüsselungsschlüssel zurücksetzen?';

  @override
  String get keyResetDialogLost =>
      'Entfernt werden: Seriennummern, Rechnungsnummern, Notizen, Anhänge und Entwürfe.';

  @override
  String get keyResetDialogKept =>
      'Erhalten bleiben: Namen, Marken, Modelle, Kaufdaten, Preise, Garantiedaten, Erinnerungen, Kategorien und Räume.';

  @override
  String get keyResetFailed =>
      'Der Schlüssel konnte nicht zurückgesetzt werden. Versuchen Sie es erneut.';

  @override
  String get keyResetBannerTitle =>
      'Verschlüsselungsschlüssel wurde zurückgesetzt';

  @override
  String get keyResetBannerBody =>
      'Wenn Sie eine Sicherung haben, stellen Sie sie wieder her, um Seriennummern, Notizen und Anhänge zurückzubekommen.';

  @override
  String restoreDoneRepaired(int count) {
    return '$count Gegenstände haben Seriennummern, Notizen und Dateien zurückerhalten';
  }

  @override
  String get dbUnavailableTitle => 'Ihre Daten können nicht geöffnet werden';

  @override
  String get dbUnavailableBody =>
      'Ihre Daten sind noch auf diesem Telefon, aber die App konnte sie nicht öffnen. Starten Sie die App neu, um es erneut zu versuchen.';

  @override
  String get dbUnavailableAction => 'App neu starten';

  @override
  String get keystoreStuckBody =>
      'Die App kann ihren Verschlüsselungsschlüssel weiterhin nicht lesen. Starten Sie Ihr Telefon neu und versuchen Sie es erneut. Wenn das nicht hilft, können Sie den Schlüssel zurücksetzen: Seriennummern, Notizen und Anhänge werden entfernt, alles andere bleibt erhalten.';

  @override
  String get dbMigrationFailedBody =>
      'Dieses Update konnte Ihre Daten nicht öffnen. Ihre Daten sind auf diesem Telefon weiterhin sicher. Aktualisieren Sie die App erneut, sobald eine Korrektur verfügbar ist.';

  @override
  String dbCorruptBody(String date) {
    return 'Ihre Datendatei ist beschädigt. Eine Kopie vom $date, erstellt vor dem letzten Update, ist noch auf diesem Telefon.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Frühere Kopie wiederherstellen';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'Kopie vom $date wiederherstellen?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'Nach dem $date hinzugefügte Artikel und Dateien gehen verloren. Die App startet danach neu.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Wiederherstellen und neu starten';

  @override
  String get dbCorruptNoCopyBody =>
      'Deine Datendatei ist beschädigt und lässt sich nicht öffnen. Sie bleibt auf diesem Telefon. Wenn du eine Sicherungsdatei hast, kannst du daraus wiederherstellen.';

  @override
  String get dbBackupRestoreAction => 'Aus Sicherung wiederherstellen';

  @override
  String get dbBackupRestoreTitle => 'Aus einer Sicherung wiederherstellen?';

  @override
  String get dbBackupRestoreBody =>
      'Die beschädigten Daten werden beiseitegelegt, nicht gelöscht. Die App startet mit leeren Daten neu und öffnet die Wiederherstellung, die nur zurückholt, was deine Sicherung enthält. Halte deine .swbackup-Datei und ihr Passwort bereit. Einstellungen wie Sprache, Darstellung und App-Sperre müssen neu gesetzt werden. Wenn du die Wiederherstellung verlässt, startest du mit leeren Daten.';

  @override
  String get dbBackupRestoreConfirm => 'Weiter und neu starten';

  @override
  String get settingsLanguageTitle => 'Sprache';

  @override
  String get settingsLanguageSystem => 'Systemstandard';

  @override
  String get supportTitle => 'Herstellersupport';

  @override
  String get supportCall => 'Garantie anrufen';

  @override
  String supportCallNumber(String phone) {
    return '$phone anrufen';
  }

  @override
  String get supportWebsite => 'Website';

  @override
  String get supportEmailAction => 'E-Mail senden';

  @override
  String supportVerifiedOn(String date) {
    return 'Geprüft am $date';
  }

  @override
  String supportSource(String date) {
    return 'Smart Warranty Support-Verzeichnis, aktualisiert am $date';
  }

  @override
  String get supportStale =>
      'Keine neuere Version erhalten. Gespeicherte Daten werden angezeigt.';

  @override
  String get supportNeedsBrand => 'Dieser Gegenstand hat noch keine Marke.';

  @override
  String supportNoBrand(String brand) {
    return 'Noch keine Supportdaten für $brand.';
  }

  @override
  String get supportNotPublished =>
      'Noch kein Support-Verzeichnis für dieses Land.';

  @override
  String get supportOffline =>
      'Support-Verzeichnis konnte nicht geladen werden. Prüfe die Verbindung und versuche es erneut.';

  @override
  String get supportCountry => 'Land';

  @override
  String get supportCountryNeeded =>
      'Wähle dein Land, um den Herstellersupport zu sehen.';

  @override
  String supportCountryChange(String country) {
    return '$country · Ändern';
  }

  @override
  String get supportEditBrand => 'Marke bearbeiten';

  @override
  String get supportCountrySearch => 'Land suchen';

  @override
  String get supportChooseCountry => 'Land wählen';

  @override
  String get restoreStepFile => 'Datei';

  @override
  String get restoreStepReview => 'Prüfen';

  @override
  String get restorePreviewNew => 'Neue Gegenstände';

  @override
  String get restorePreviewExisting => 'Bereits vorhanden';

  @override
  String get restorePreviewMissing => 'Fehlende oder beschädigte Dateien';

  @override
  String get restorePreviewKept => 'Bleiben unverändert';

  @override
  String get restorePreviewUpdated =>
      'Werden aktualisiert, wenn die Sicherung neuer ist';

  @override
  String get csvResultToAdd => 'Wird hinzugefügt';

  @override
  String get csvDiscardTitle => 'Nicht gespeicherte Daten verwerfen?';

  @override
  String get csvResultAdded => 'Hinzugefügt';

  @override
  String get csvResultDuplicates => 'Duplikate';

  @override
  String get csvResultErrors => 'Fehler';

  @override
  String get csvExporting => 'Wird exportiert…';

  @override
  String get paywallLoading => 'Tarife werden geladen…';

  @override
  String get lockTimeoutNeedsLock =>
      'App-Sperre aktivieren, um diese Zeit festzulegen';

  @override
  String get reportsEmptyTitle => 'Noch keine Berichtsdaten';

  @override
  String get reportsEmptyBody =>
      'Füge Gegenstände mit Preis hinzu, um den Gesamtwert und das Ende der Garantien zu sehen.';

  @override
  String get csvPickHint =>
      'Die Namensspalte ist erforderlich. Vor dem Speichern siehst du eine Vorschau.';

  @override
  String get wizardStepBasic => 'Grundlagen';

  @override
  String get wizardNext => 'Weiter';

  @override
  String get wizardBasicHint => 'Name und Garantie reichen zum Speichern.';

  @override
  String get wizardAttachHint =>
      'Ein Foto des Belegs erleichtert den Garantiefall.';

  @override
  String get wizardOptionalHint => 'Optional. Du kannst das später ausfüllen.';

  @override
  String get detailSectionEmpty => 'Noch keine Angaben';

  @override
  String get detailSectionAdd => 'Hinzufügen';

  @override
  String get codeOpenExisting => 'Vorhandenen Gegenstand öffnen';

  @override
  String get codeKeepCode => 'Code trotzdem verwenden';

  @override
  String get noWarrantyTitle => 'Noch keine Garantiedauer';

  @override
  String get noWarrantyBody =>
      'Die App wird Sie nicht an diesen Gegenstand erinnern.';

  @override
  String get noWarrantySave => 'Trotzdem speichern';

  @override
  String get fieldResponsible => 'Verantwortliche Person';

  @override
  String get noResponsible => 'Niemand zugewiesen';

  @override
  String get householdTitle => 'Haushaltsmitglieder';

  @override
  String get householdLocalNote =>
      'Nur auf diesem Telefon gespeichert, nicht synchronisiert.';

  @override
  String get householdEmpty => 'Noch keine Mitglieder';

  @override
  String get householdEmptyBody =>
      'Füge die Personen deines Haushalts hinzu, um festzulegen, wer sich um welchen Gegenstand kümmert.';

  @override
  String get householdAdd => 'Mitglied hinzufügen';

  @override
  String get newMemberTitle => 'Neues Mitglied';

  @override
  String get editMemberTitle => 'Mitglied bearbeiten';

  @override
  String get memberRoleLabel => 'Rolle (optional)';

  @override
  String get errRoleTooLong => 'Die Rolle darf höchstens 40 Zeichen lang sein';

  @override
  String get csvRowMemberTooLong =>
      'Name der verantwortlichen Person ist zu lang';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gegenstände haben dann keine verantwortliche Person mehr.',
      one: '1 Gegenstand hat dann keine verantwortliche Person mehr.',
      zero: 'Keine Gegenstände sind betroffen.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Garantieverlängerung hinzufügen';

  @override
  String get coverageAddReturn => 'Rückgabefrist hinzufügen';

  @override
  String get coverageKindExtended => 'Garantieverlängerung';

  @override
  String get coverageKindReturn => 'Rückgabefrist';

  @override
  String get coverageNameLabel => 'Name (optional)';

  @override
  String get coverageStartLabel => 'Beginn';

  @override
  String get coverageEndLabel => 'Ende';

  @override
  String get coverageReturnEndLabel => 'Rückgabe bis';

  @override
  String get coverageProviderLabel => 'Anbieter (optional)';

  @override
  String get coverageCostLabel => 'Kosten (optional)';

  @override
  String coverageDaysChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String coverageMonthsChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Monate',
      one: '1 Monat',
    );
    return '$_temp0';
  }

  @override
  String coverageUntil(String date) {
    return 'Bis $date';
  }

  @override
  String get coverageStateActive => 'Aktiv';

  @override
  String get coverageStateEnded => 'Abgelaufen';

  @override
  String get coverageStateUpcoming => 'Noch nicht begonnen';

  @override
  String get errCoverageEndRequired => 'Enddatum wählen';

  @override
  String get errCoverageEndBeforeStart => 'Das Ende liegt vor dem Beginn';

  @override
  String errTooManyCoverages(int max) {
    return 'Höchstens $max Absicherungen pro Gegenstand';
  }

  @override
  String get errReturnWindowDuplicate =>
      'Dieser Gegenstand hat bereits eine Rückgabefrist';

  @override
  String get detailSectionCoverage => 'Weitere Absicherung';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Noch $days Tage für die Rückgabe',
      one: 'Noch 1 Tag für die Rückgabe',
      zero: 'Letzter Tag für die Rückgabe',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item kann bis $date zurückgegeben werden.';
  }

  @override
  String get notifHiddenReturnBody =>
      'Eine Rückgabefrist läuft bald ab. Öffnen Sie die App, um sie anzusehen.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'Geteilte Dateien';

  @override
  String sharedCount(int count) {
    return 'Dateien: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'Ausgelassene Dateien: $count.';
  }

  @override
  String get sharedLimits =>
      'Bis zu 10 Bilder oder PDFs pro Vorgang, je 25 MB.';

  @override
  String get sharedCreate => 'Neuen Gegenstand anlegen';

  @override
  String get sharedAttach => 'An vorhandenen Gegenstand anhängen';

  @override
  String get sharedPickItem => 'Gegenstand wählen';

  @override
  String get sharedAttachAction => 'Anhängen';

  @override
  String get sharedWaiting =>
      'Geteilte Dateien warten. Sie erscheinen, sobald Sie hier fertig sind.';

  @override
  String sharedAttached(String name, int count) {
    return 'An $name angehängte Dateien: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'Angehängte Dateien: $saved von $total';
  }

  @override
  String get sweepTitle => 'Raum für Raum hinzufügen';

  @override
  String get sweepHint =>
      'Durch die Wohnung gehen und Gegenstände nacheinander fotografieren';

  @override
  String get sweepPickRoom => 'In welchem Raum sind Sie?';

  @override
  String get sweepNext => 'Nächster Gegenstand';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gegenstände hinzugefügt',
      one: '1 Gegenstand hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Gegenstände haben noch keine Garantie. Ergänzen Sie sie, um rechtzeitig vor Ablauf erinnert zu werden.',
      one: '1 Gegenstand hat noch keine Garantie. Ergänzen Sie sie, um rechtzeitig vor Ablauf erinnert zu werden.',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'Zu „Start“';

  @override
  String get sweepAnotherRoom => 'Weiteren Raum hinzufügen';

  @override
  String get sameReceiptTitle => 'Gegenstand vom selben Beleg';

  @override
  String sameReceiptPriceOf(String name) {
    return 'Preis von $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'Das ist möglicherweise die Gesamtsumme des Belegs. Ändern Sie sie in den Preis dieses einzelnen Gegenstands.';

  @override
  String get scanLabelAction => 'Typenschild scannen';

  @override
  String get readAgainAction => 'Erneut lesen';

  @override
  String get readSheetTitle => 'Gefundene Angaben';

  @override
  String get readCheckHint =>
      'Vergleichen Sie jeden Code mit dem Original: 0 und O, 1 und I werden leicht verwechselt.';

  @override
  String readCurrentValue(String value) {
    return 'Gespeichert: $value';
  }

  @override
  String get readReceiptTotal => 'Gesamtbetrag des Belegs';

  @override
  String get readApply => 'Übernehmen';

  @override
  String get readNothing =>
      'Es konnten keine Angaben gelesen werden. Am besten klappt es mit einem scharfen Foto aus der Nähe.';

  @override
  String get readNothingNew =>
      'Nichts Neues: Diese Angaben sind bereits gespeichert.';

  @override
  String get missingLabel => 'Fehlt';

  @override
  String get missingWarranty => 'Ohne Garantie';

  @override
  String get missingReceipt => 'Ohne Beleg';

  @override
  String get missingPhoto => 'Ohne Foto';

  @override
  String get missingSerial => 'Ohne Seriennummer';

  @override
  String healthScore(int percent) {
    return 'Angaben zu $percent % vollständig';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gegenstände ohne Garantie',
      one: '1 Gegenstand ohne Garantie',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gegenstände ohne Beleg',
      one: '1 Gegenstand ohne Beleg',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gegenstände ohne Foto',
      one: '1 Gegenstand ohne Foto',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'Ihre Monatsübersicht';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Garantien enden in den nächsten $days Tagen',
      one: '1 Garantie endet in den nächsten $days Tagen',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gegenstände mit unvollständigen Angaben',
      one: '1 Gegenstand mit unvollständigen Angaben',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => 'Seit über 30 Tagen keine Sicherung';

  @override
  String get setDigest => 'Monatsübersicht';

  @override
  String get setDigestHint => 'Am 1. des Monats, entfällt, wenn nichts anliegt';

  @override
  String get checkupTitle => 'Vor Garantieende prüfen';

  @override
  String get checkupOk => 'In Ordnung';

  @override
  String get checkupProblem => 'Problem';

  @override
  String get checkupAllGood => 'Alles in Ordnung';

  @override
  String get checkupHint => 'Beantworten Sie alle Punkte, um abzuschließen.';

  @override
  String get checkupClaim => 'Garantie in Anspruch nehmen';

  @override
  String get checkupContactSeller =>
      'Wenden Sie sich an den Händler und bringen Sie vorhandene Kaufunterlagen mit.';

  @override
  String get checkupDisclaimer =>
      'Diese Hinweise dienen Ihrer eigenen Prüfung. Sie ersetzen weder Fachleute noch die Garantiebedingungen des Herstellers. Öffnen Sie das Gerät nicht.';

  @override
  String get checkupAllGoodSnack => 'Alles sieht gut aus';

  @override
  String get notifActionCheck => 'Prüfen';

  @override
  String get checkScreen =>
      'Der Bildschirm hat keine Pixelfehler, Streifen oder Flecken';

  @override
  String get checkTvSpeakers => 'Die Lautsprecher klingen klar, ohne Knistern';

  @override
  String get checkTvPorts => 'HDMI- und USB-Anschlüsse erkennen Geräte';

  @override
  String get checkTvWifi => 'Das WLAN bleibt verbunden';

  @override
  String get checkTvRemote => 'Fernbedienung und Tasten funktionieren';

  @override
  String get checkTouch => 'Der Touchscreen reagiert in jeder Ecke';

  @override
  String get checkBattery =>
      'Der Akku entlädt sich nicht schnell und ist nicht aufgebläht';

  @override
  String get checkCharging => 'Das Laden läuft stabil';

  @override
  String get checkSoundAndCamera =>
      'Lautsprecher, Mikrofon und Kamera funktionieren';

  @override
  String get checkKeyboard => 'Tastatur und Touchpad funktionieren';

  @override
  String get checkLaptopPorts => 'Laden und alle Anschlüsse funktionieren';

  @override
  String get checkLaptopHeat => 'Der Lüfter ist leise und nichts überhitzt';

  @override
  String get checkCooling => 'Es kühlt schnell und gleichmäßig';

  @override
  String get checkDripping => 'Aus dem Innengerät tropft kein Wasser';

  @override
  String get checkNoise =>
      'Es gibt keine ungewöhnlichen Geräusche oder Vibrationen';

  @override
  String get checkSmell => 'Es gibt keinen ungewöhnlichen Geruch';

  @override
  String get checkAcRemote => 'Fernbedienung und alle Modi funktionieren';

  @override
  String get checkWashCycle =>
      'Waschen, Spülen und Schleudern laufen bis zum Ende';

  @override
  String get checkWaterLeak => 'Es tritt kein Wasser aus';

  @override
  String get checkDoorSeal => 'Tür und Dichtung schließen fest';

  @override
  String get checkControls => 'Tasten und Bedienfeld funktionieren';

  @override
  String get checkFridgeCold => 'Kühl- und Gefrierfach sind kalt genug';

  @override
  String get checkFrost =>
      'Es gibt keine ungewöhnliche Wasser- oder Eisbildung';

  @override
  String get checkLightAndPanel => 'Licht und Bedienfeld funktionieren';

  @override
  String get checkLikeNew => 'Es funktioniert so gut wie neu';

  @override
  String get checkDamage => 'Nichts ist gerissen, locker oder verbogen';

  @override
  String get checkMovingParts =>
      'Tasten, Schlösser und bewegliche Teile funktionieren';

  @override
  String get checkUnusualSigns =>
      'Es gibt keine ungewöhnlichen Geräusche, Gerüche oder Hitze';

  @override
  String get checkAccessories => 'Das mitgelieferte Zubehör funktioniert noch';

  @override
  String get claimTitle => 'Etwas kaputt?';

  @override
  String claimRow(String status) {
    return 'Garantiefall: $status';
  }

  @override
  String get claimStatusDraft => 'Nicht gesendet';

  @override
  String get claimStatusSubmitted => 'Gesendet';

  @override
  String get claimStatusResolved => 'Erledigt';

  @override
  String get claimStatusRejected => 'Abgelehnt';

  @override
  String get claimCoverTitle => 'Besteht noch Garantie?';

  @override
  String get claimCoverOwn => 'Durch die eigene Garantie gedeckt';

  @override
  String claimReturnOpen(String date) {
    return 'Rückgabe noch möglich bis $date';
  }

  @override
  String get claimPapersTitle => 'Unterlagen';

  @override
  String get claimPaperHave => 'Vorhanden';

  @override
  String get claimPaperMissing => 'Fehlt';

  @override
  String get claimContactTitle => 'Kontakt';

  @override
  String claimContactSeller(String retailer) {
    return 'Gekauft bei $retailer';
  }

  @override
  String get claimFaultTitle => 'Was ist defekt';

  @override
  String get claimFaultHint =>
      'Beschreiben Sie den Fehler und wann er auftritt';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Fehlerfotos ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Foto hinzufügen';

  @override
  String get kindFaultPhoto => 'Fehlerfoto';

  @override
  String get claimRecordTitle => 'Garantiefall festhalten';

  @override
  String get claimFieldStatus => 'Status';

  @override
  String get claimFieldDate => 'Gesendet am';

  @override
  String get claimFieldReference => 'Vorgangsnummer';

  @override
  String get claimFollowUp => 'An Nachfassen erinnern';

  @override
  String get claimFollowUpDate => 'Erinnerungsdatum';

  @override
  String get claimFollowUpTitle => 'Beim Garantiefall nachfassen';

  @override
  String get claimMarkSent => 'Als gesendet markieren';

  @override
  String get claimSaved => 'Gespeichert';

  @override
  String get claimClosedSnack => 'Garantiefall abgeschlossen';

  @override
  String get claimDelete => 'Garantiefall löschen';

  @override
  String get claimDeleteConfirm =>
      'Diesen Garantiefall und seine Fehlerfotos löschen?';

  @override
  String claimCheckFailed(String text) {
    return 'Nicht in Ordnung: $text';
  }

  @override
  String get claimPackTitle => 'Unterlagen zum Garantiefall';

  @override
  String get claimPackAction => 'Unterlagen exportieren';

  @override
  String get claimPackMainWarranty => 'Hauptgarantie';

  @override
  String get claimPackWarning =>
      'Diese Datei enthält die Seriennummer, den Beleg und Ihre Fehlerfotos. Geben Sie sie nur an den Hersteller oder den Händler weiter.';

  @override
  String get claimPackSave => 'Auf dem Gerät speichern';

  @override
  String get claimLookup => 'Garantie auf der Herstellerseite prüfen';

  @override
  String get claimLookupHint => 'Ihre Seriennummer wird für Sie kopiert';

  @override
  String get serviceTitle => 'Serviceverlauf';

  @override
  String serviceRow(int count) {
    return 'Serviceverlauf ($count)';
  }

  @override
  String get serviceEmptyTitle => 'Noch keine Reparaturen';

  @override
  String get serviceEmptyBody =>
      'Erfassen Sie eine Reparatur, um Datum, Kosten und Rechnung bei diesem Gegenstand aufzubewahren.';

  @override
  String get repairTitle => 'Reparatur';

  @override
  String get repairAdd => 'Reparatur hinzufügen';

  @override
  String get repairFieldDate => 'Reparaturdatum';

  @override
  String get repairFieldDescription => 'Was wurde gemacht';

  @override
  String get repairDescriptionHint => 'Zum Beispiel: Netzteilplatine ersetzt';

  @override
  String get repairErrDescription => 'Beschreiben Sie, was gemacht wurde';

  @override
  String get repairMoreDetails => 'Details hinzufügen';

  @override
  String get repairFieldProvider => 'Repariert von';

  @override
  String get repairFieldCost => 'Kosten';

  @override
  String get repairFieldWarrantyEnd => 'Reparaturgarantie bis';

  @override
  String get repairErrWarrantyEnd => 'Darf nicht vor dem Reparaturdatum liegen';

  @override
  String repairWarrantyUntil(String date) {
    return 'Reparaturgarantie bis $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count von $max';
  }

  @override
  String get repairAddBill => 'Rechnung hinzufügen';

  @override
  String get repairSaved => 'Reparatur gespeichert';

  @override
  String get repairDelete => 'Reparatur löschen';

  @override
  String get repairDeleteConfirm =>
      'Diese Reparatur und ihre Rechnungen löschen?';

  @override
  String get claimRecordRepairTitle => 'Reparatur erfassen?';

  @override
  String get claimRecordRepairBody =>
      'Bewahren Sie Datum, Kosten und Rechnung dieser Reparatur beim Gegenstand auf.';

  @override
  String get claimRecordRepairSkip => 'Nicht jetzt';

  @override
  String get notifRepairTitle => 'Reparaturgarantie endet bald';

  @override
  String get notifRepairTitleToday => 'Reparaturgarantie endet heute';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: Die Reparatur ist bis $date abgedeckt.';
  }

  @override
  String get repairRemindPro => 'Mit Premium erinnern lassen';

  @override
  String get benefitMaintenance => 'Unbegrenzte Wartungspläne';

  @override
  String get maintTitle => 'Wartung';

  @override
  String maintRow(int count) {
    return 'Wartung ($count)';
  }

  @override
  String get maintSuggestRow => 'Regelmäßige Aufgaben ansehen';

  @override
  String get maintSuggestHint => 'Vorschläge – Sie können sie ändern';

  @override
  String get maintAdd => 'Hinzufügen';

  @override
  String get maintAddOwn => 'Weitere Aufgabe hinzufügen';

  @override
  String maintAdded(String title) {
    return '$title hinzugefügt';
  }

  @override
  String get maintEmptyTitle => 'Keine Wartung geplant';

  @override
  String get maintEmptyBody =>
      'Fügen Sie eine wiederkehrende Aufgabe hinzu, etwa eine Reinigung oder Prüfung.';

  @override
  String get maintRecordDate => 'Erledigt am';

  @override
  String get maintRecordPlace => 'Erledigt von';

  @override
  String get maintRecordDelete => 'Wartungseintrag löschen';

  @override
  String get maintRecordDeleteConfirm =>
      'Diesen Wartungseintrag löschen? Der Plan bleibt erhalten.';

  @override
  String get taskAcFilter => 'Luftfilter reinigen';

  @override
  String get taskAcService => 'Klimaanlage komplett warten';

  @override
  String get taskWaterFilter => 'Wasserfilter wechseln';

  @override
  String get taskWaterTank => 'Wassertank reinigen';

  @override
  String get taskWasherDrum => 'Trommel reinigen';

  @override
  String get taskWasherFilter => 'Flusensieb reinigen';

  @override
  String get taskFridgeSeal => 'Türdichtung reinigen';

  @override
  String get taskFridgeCoil => 'Kondensator reinigen';

  @override
  String get taskTyres => 'Reifen prüfen';

  @override
  String get taskVehicleService => 'Regelmäßige Fahrzeugwartung';

  @override
  String get taskLaptopVents => 'Lüftungsschlitze reinigen';

  @override
  String get calendarAdd => 'Zum Kalender hinzufügen';

  @override
  String calendarEventTitle(String item) {
    return '$item: Garantie endet';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle =>
      'Automatische Sicherung funktioniert nicht';

  @override
  String get notifAutoBackupBodyAction =>
      'Öffnen Sie die App, um den Sicherungsordner neu auszuwählen oder das Sicherungspasswort einzugeben.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'Seit 3 Tagen konnte keine Sicherung gespeichert werden. Öffnen Sie die App, um den Sicherungsordner zu prüfen.';

  @override
  String get benefitAutoBackup =>
      'Automatische Sicherungen mit mehreren Versionen';

  @override
  String get autoBackupTitle => 'Automatische Sicherung';

  @override
  String get autoBackupRowOff =>
      'Speichert Sicherungen von selbst in einem Ordner Ihrer Wahl';

  @override
  String get autoBackupRowPaused => 'Pausiert';

  @override
  String get autoBackupRowNotWorking => 'Funktioniert nicht';

  @override
  String get autoBackupIntro =>
      'Smart Warranty speichert täglich oder wöchentlich eine verschlüsselte Sicherung in einem Ordner Ihrer Wahl, wenn sich Ihre Daten geändert haben. Ohne Ihr Passwort kann niemand die Dateien öffnen.';

  @override
  String get autoBackupPausedTitle =>
      'Pausiert, weil der Verschlüsselungsschlüssel zurückgesetzt wurde';

  @override
  String get autoBackupPausedBody =>
      'Die Sicherungen im Ordner enthalten noch Ihre Fotos und Belege. Stellen Sie zuerst eine wieder her, wenn Sie sie brauchen: Neue Sicherungen verdrängen die alten.';

  @override
  String get autoBackupResume => 'Sicherung fortsetzen';

  @override
  String get autoBackupNoPremiumTitle =>
      'Pausiert, weil Premium abgelaufen ist';

  @override
  String get autoBackupNoPremiumBody =>
      'Ihr Ordner, Ihr Passwort und die gespeicherten Sicherungen bleiben erhalten. Die automatische Sicherung läuft weiter, sobald Sie Premium verlängern.';

  @override
  String get autoBackupFolderLostTitle =>
      'Der Sicherungsordner ist nicht erreichbar';

  @override
  String get autoBackupFolderLostBody =>
      'Die App hat keinen Zugriff mehr auf den Ordner, oder der Ordner wurde entfernt. Wählen Sie erneut einen Ordner aus. Ihr Passwort bleibt gleich.';

  @override
  String get autoBackupKeyLostTitle => 'Sicherungspasswort neu festlegen';

  @override
  String get autoBackupKeyLostBody =>
      'Dieses Telefon hat den Schlüssel Ihrer automatischen Sicherungen nicht mehr. Legen Sie das Passwort neu fest, um fortzufahren.';

  @override
  String get autoBackupFailingBody =>
      'Seit mehreren Tagen konnte keine Sicherung gespeichert werden. Prüfen Sie, ob der Ordner noch vorhanden ist und freien Speicher hat, und sichern Sie dann jetzt.';

  @override
  String get autoBackupRetrying =>
      'Die letzte Sicherung konnte nicht gespeichert werden. Die App versucht es von selbst erneut.';

  @override
  String get autoBackupOnDeviceTitle =>
      'Die Sicherungen liegen auf diesem Telefon selbst';

  @override
  String get autoBackupOnDeviceBody =>
      'Geht das Telefon verloren oder kaputt, sind sie mit verloren. Wählen Sie einen Ordner auf einer Speicherkarte oder einen, den eine andere App mit der Cloud synchronisiert, oder speichern Sie ab und zu eine Sicherung an einem anderen Ort.';

  @override
  String autoBackupVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sicherungen im Ordner',
      one: '1 Sicherung im Ordner',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupNow => 'Jetzt sichern';

  @override
  String get autoBackupRunning => 'Sicherung läuft…';

  @override
  String get autoBackupSaved => 'Sicherung gespeichert';

  @override
  String get autoBackupUpToDate => 'Bereits aktuell';

  @override
  String get autoBackupBusy =>
      'Es läuft gerade eine andere Sicherung oder Wiederherstellung. Versuchen Sie es gleich noch einmal.';

  @override
  String get autoBackupFailed =>
      'Die Sicherung konnte nicht gespeichert werden';

  @override
  String get autoBackupOptions => 'Zeitplan und Inhalt';

  @override
  String get autoBackupFrequency => 'Häufigkeit';

  @override
  String get autoBackupDaily => 'Täglich';

  @override
  String get autoBackupWeekly => 'Wöchentlich';

  @override
  String get autoBackupKeep => 'Sicherungen behalten';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'Etwa $size pro Sicherung × $count';
  }

  @override
  String get autoBackupFolderSection => 'Ordner und Passwort';

  @override
  String get autoBackupFolder => 'Ordner';

  @override
  String get autoBackupChangeFolderTitle => 'Ordner ändern?';

  @override
  String get autoBackupChangeFolderBody =>
      'Die Sicherungen im bisherigen Ordner bleiben dort. Die App speichert eine vollständige Sicherung im neuen Ordner.';

  @override
  String get autoBackupChooseFolder => 'Ordner auswählen';

  @override
  String get autoBackupCheckPassword => 'Passwort prüfen';

  @override
  String get autoBackupCheckRight => 'Das Passwort stimmt';

  @override
  String get autoBackupCheckWrong => 'Das ist nicht das Sicherungspasswort';

  @override
  String get autoBackupChangePassword => 'Passwort ändern';

  @override
  String get autoBackupChangePasswordNote =>
      'Das neue Passwort gilt für die Sicherungen ab jetzt. Die Sicherungen, die schon im Ordner liegen, lassen sich weiter mit dem alten Passwort öffnen.';

  @override
  String get autoBackupPasswordChanged => 'Passwort geändert';

  @override
  String get autoBackupOffTitle => 'Automatische Sicherung ausschalten?';

  @override
  String get autoBackupOffBody =>
      'Die gespeicherten Sicherungen bleiben im Ordner. Zum erneuten Einschalten legen Sie wieder ein Passwort fest und wählen einen Ordner aus.';

  @override
  String get autoBackupOffConfirm => 'Ausschalten';

  @override
  String get autoBackupFolderHeading =>
      'Wählen Sie, wohin die Sicherungen gehen';

  @override
  String get autoBackupFolderHintOwn =>
      'Erstellen oder wählen Sie einen eigenen Ordner, zum Beispiel Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'Damit die Sicherungen einen Verlust des Telefons überstehen, wählen Sie einen Ordner auf einer Speicherkarte oder einen, den eine andere App mit der Cloud synchronisiert.';

  @override
  String get backupBannerBodyOnDevice =>
      'Die automatischen Sicherungen liegen auf diesem Telefon. Speichern Sie eine weitere Sicherung an einem anderen Ort.';

  @override
  String get autoBackupNoticeBody =>
      'Es werden keine neuen Sicherungen gespeichert, bis Sie nachsehen.';

  @override
  String get autoBackupInvite => 'Automatische Sicherung einschalten';

  @override
  String get diagnosticsAutoBackupError => 'Fehler der automatischen Sicherung';

  @override
  String get ownershipTitle => 'Besitzkosten';

  @override
  String get ownershipLocked =>
      'Mit Premium sehen, was deine Sachen wirklich kosten';

  @override
  String get ownershipOpen => 'Details ansehen';

  @override
  String get ownershipSpent => 'Gesamtausgaben';

  @override
  String get ownershipPurchase => 'Kauf';

  @override
  String ownershipPerYear(String amount) {
    return '$amount pro Jahr';
  }

  @override
  String get ownershipByYear => 'Ausgaben pro Jahr';

  @override
  String get ownershipByCategory => 'Ausgaben nach Kategorie';

  @override
  String get ownershipNoDate => 'Ohne Datum';

  @override
  String ownershipCovered(String percent) {
    return '$percent des Kaufwerts haben noch Garantie';
  }

  @override
  String get ownershipItems => 'Gegenstände nach Kosten pro Jahr';

  @override
  String get ownershipEstimate => 'Geschätzter aktueller Wert';

  @override
  String get ownershipEstimateNote =>
      'Eine Schätzung, die den Preis gleichmäßig über die Lebensdauer der Kategorie senkt. Keine Wertermittlung.';

  @override
  String ownershipUndated(String items) {
    return '$items ohne Kaufdatum nicht geschätzt';
  }

  @override
  String get ownershipLifetimes => 'Lebensdauer der Gegenstände';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Jahre',
      one: '1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'Reparaturen haben $percent des Kaufpreises gekostet. Vergleiche mit dem Preis eines neuen.';
  }

  @override
  String get benefitOwnership => 'Besitzkosten: Reparaturen, Wartung und Wert';
}
