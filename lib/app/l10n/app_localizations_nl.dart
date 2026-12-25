// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeEmpty => 'Nog geen items';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get categoriesAndRooms => 'Categorieën en kamers';

  @override
  String get categoriesTab => 'Categorieën';

  @override
  String get roomsTab => 'Kamers';

  @override
  String get unnamedItem => 'Naamloos';

  @override
  String get uncategorized => 'Zonder categorie';

  @override
  String get createNew => 'Nieuw maken';

  @override
  String get searchHint => 'Zoeken';

  @override
  String get noResults => 'Geen resultaten';

  @override
  String get actionRename => 'Hernoemen';

  @override
  String get actionHide => 'Verbergen';

  @override
  String get actionUnhide => 'Tonen';

  @override
  String get actionDelete => 'Verwijderen';

  @override
  String get actionCancel => 'Annuleren';

  @override
  String get actionSave => 'Opslaan';

  @override
  String get hiddenBadge => 'Verborgen';

  @override
  String get newCategoryTitle => 'Nieuwe categorie';

  @override
  String get newRoomTitle => 'Nieuwe kamer';

  @override
  String get renameTitle => 'Hernoemen';

  @override
  String get nameLabel => 'Naam';

  @override
  String get errNameRequired => 'Naam is verplicht';

  @override
  String get errNameTooLong => 'De naam mag maximaal 40 tekens bevatten';

  @override
  String get errNameDuplicate => 'Deze naam is al in gebruik';

  @override
  String get errGeneric => 'Er is iets misgegaan. Probeer het opnieuw.';

  @override
  String deleteTitle(String name) {
    return '\"$name\" verwijderen?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items worden verplaatst naar Zonder categorie.',
      one: '1 item wordt verplaatst naar Zonder categorie.',
      zero: 'Er zijn geen items betrokken.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'TV';

  @override
  String get catMobile => 'Telefoon';

  @override
  String get catLaptop => 'Computer';

  @override
  String get catAirConditioner => 'Airconditioner';

  @override
  String get catWashingMachine => 'Wasmachine';

  @override
  String get catRefrigerator => 'Koelkast';

  @override
  String get catWaterPurifier => 'Waterzuiveraar';

  @override
  String get catVehicle => 'Voertuig';

  @override
  String get catElectrical => 'Elektra / omvormer';

  @override
  String get catFurniture => 'Meubels';

  @override
  String get catTools => 'Gereedschap';

  @override
  String get catJewelry => 'Sieraden';

  @override
  String get catOther => 'Overig';

  @override
  String get roomLiving => 'Woonkamer';

  @override
  String get roomBedroom => 'Slaapkamer';

  @override
  String get roomKitchen => 'Keuken';

  @override
  String get roomBathroom => 'Badkamer';

  @override
  String get roomOffice => 'Thuiskantoor';

  @override
  String get roomGarage => 'Garage';

  @override
  String get roomBalcony => 'Balkon';

  @override
  String get itemFormNewTitle => 'Item toevoegen';

  @override
  String get itemFormEditTitle => 'Item bewerken';

  @override
  String get closeTooltip => 'Sluiten';

  @override
  String get fieldName => 'Itemnaam';

  @override
  String get requiredMark => 'verplicht';

  @override
  String get fieldCategory => 'Categorie';

  @override
  String get fieldRoom => 'Kamer';

  @override
  String get sectionPurchase => 'Aankoop';

  @override
  String get fieldPurchaseDate => 'Aankoopdatum';

  @override
  String get fieldPrice => 'Prijs';

  @override
  String get fieldCurrency => 'Valuta';

  @override
  String get fieldRetailer => 'Winkel';

  @override
  String get sectionWarranty => 'Garantie';

  @override
  String get modeMonths => 'Maanden';

  @override
  String get modeUntil => 'Einddatum';

  @override
  String get fieldMonths => 'Maanden';

  @override
  String get monthsSuffix => 'maanden';

  @override
  String get fieldExpiryDate => 'Garantie verloopt op';

  @override
  String warrantyExpires(String date) {
    return 'Verloopt op: $date';
  }

  @override
  String get sectionProduct => 'Productgegevens';

  @override
  String get fieldBrand => 'Merk';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldSerial => 'Serienummer';

  @override
  String get fieldBarcode => 'Streepjescode';

  @override
  String get fieldInvoiceNo => 'Factuurnummer';

  @override
  String get fieldNotes => 'Notities';

  @override
  String get clearDate => 'Datum wissen';

  @override
  String get errItemNameTooLong => 'De naam mag maximaal 160 tekens bevatten';

  @override
  String get errPurchaseInFuture =>
      'De aankoopdatum mag niet in de toekomst liggen';

  @override
  String get errNeedPurchaseDate =>
      'De aankoopdatum is nodig om de einddatum te berekenen';

  @override
  String get errEndBeforePurchase =>
      'De einddatum mag niet voor de aankoopdatum liggen';

  @override
  String get errPriceNegative => 'De prijs mag niet negatief zijn';

  @override
  String get errPriceInvalid => 'Voer een geldig bedrag in';

  @override
  String get errMonthsRange => 'Voer 0 tot 600 maanden in';

  @override
  String errFieldTooLong(int max) {
    return 'Te lang (max. $max tekens)';
  }

  @override
  String get discardTitle => 'Wijzigingen verwerpen?';

  @override
  String get discardKeepEditing => 'Verder bewerken';

  @override
  String get discardConfirm => 'Verwerpen';

  @override
  String get draftFoundTitle => 'Je hebt een niet-opgeslagen concept';

  @override
  String get draftRestore => 'Herstellen';

  @override
  String get saveErrNotFound => 'Dit item bestaat niet meer.';

  @override
  String get saveErrStale =>
      'Dit item is elders gewijzigd. Ga terug en open het opnieuw.';

  @override
  String get saveErrCrypto =>
      'De versleutelde gegevens konden niet worden beveiligd of gelezen.';

  @override
  String get saveErrStorage => 'Er is niet genoeg opslagruimte.';

  @override
  String get loadErrCrypto =>
      'De versleutelde gegevens kunnen niet worden gelezen. Herstel vanaf een back-up.';

  @override
  String get loadErrNotFound => 'Item niet gevonden.';

  @override
  String get navReminders => 'Herinneringen';

  @override
  String get navReports => 'Rapporten';

  @override
  String get emptyHomeTitle => 'Begin met je duurste item';

  @override
  String get emptyHomeBody =>
      'Voeg je eerste item toe en Smart Warranty houdt de garantie bij en herinnert je voordat deze verloopt.';

  @override
  String get emptyHomeAction => 'Item toevoegen';

  @override
  String get homeGreetingMorning => 'Goedemorgen';

  @override
  String get homeGreetingNoon => 'Goedemiddag';

  @override
  String get homeGreetingAfternoon => 'Goedemiddag';

  @override
  String get homeGreetingEvening => 'Goedenavond';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Een item toevoegen';

  @override
  String get quickAddScanReceipt => 'Een bon scannen';

  @override
  String get quickAddScanReceiptHint => 'Vult naam, datum en prijs in';

  @override
  String get quickAddManual => 'Handmatig invoeren';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gratis scans over deze maand',
      one: '1 gratis scan over deze maand',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'Geen gratis scans meer over deze maand';

  @override
  String quickAddOcrBadge(int count) {
    return 'Nog $count';
  }

  @override
  String get quickAddManualHint => 'Typ alleen de naam';

  @override
  String get quickAddPickPhoto => 'Foto';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr =>
      'Het bestand wordt bijgevoegd, niet automatisch gelezen';

  @override
  String get receiptTip =>
      'Leg de bon op een donkere ondergrond bij goed licht';

  @override
  String get cameraPrimerBody =>
      'Toegang tot de camera toestaan om de bon te fotograferen? De foto blijft op je apparaat.';

  @override
  String get cameraDeniedBody =>
      'Toegang tot de camera is niet verleend. Je kunt nog steeds een bestaande foto kiezen.';

  @override
  String get cameraBlockedBody =>
      'Toegang tot de camera staat uit. Zet deze aan in de systeeminstellingen of kies een bestaande foto.';

  @override
  String get cameraAllow => 'Toestaan';

  @override
  String get cameraChoosePhoto => 'Foto kiezen';

  @override
  String get openSettings => 'Instellingen openen';

  @override
  String get actionClose => 'Sluiten';

  @override
  String get fabAddItem => 'Item toevoegen';

  @override
  String itemDeleted(String name) {
    return '$name verwijderd';
  }

  @override
  String get actionUndo => 'Ongedaan maken';

  @override
  String get actionRestore => 'Herstellen';

  @override
  String get recentlyDeletedTitle => 'Onlangs verwijderd';

  @override
  String get recentlyDeletedEmpty => 'Niets verwijderd';

  @override
  String get recentlyDeletedNote =>
      'Verwijderde items worden 30 dagen bewaard, zodat je ze kunt herstellen.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nog $count dagen',
      one: 'nog 1 dag',
    );
    return 'Verwijderd op $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '$name hersteld';
  }

  @override
  String restoreItemSemantics(String name) {
    return '$name herstellen';
  }

  @override
  String get actionEdit => 'Bewerken';

  @override
  String menuActionsFor(String name) {
    return 'Acties voor $name';
  }

  @override
  String get menuActions => 'Acties';

  @override
  String get statusActive => 'Onder garantie';

  @override
  String get statusExpiringSoon => 'Verloopt binnenkort';

  @override
  String get statusExpired => 'Verlopen';

  @override
  String get statusNone => 'Geen garantiegegevens';

  @override
  String get remainingLastDay => 'Vandaag is de laatste dag van de garantie';

  @override
  String get expiredYesterday => 'Gisteren verlopen';

  @override
  String get warrantyNoInfo => 'Nog geen garantiegegevens';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maanden',
      one: '1 maand',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jaar',
      one: '1 jaar',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return 'Nog $text';
  }

  @override
  String expiredAgo(String text) {
    return '$text geleden verlopen';
  }

  @override
  String get attachStripLabel => 'Bijlagen';

  @override
  String get attachAddPhoto => 'Foto';

  @override
  String get attachAddReceipt => 'Bon';

  @override
  String get attachSheetTitle => 'Een bestand toevoegen';

  @override
  String get attachKindHeading => 'Bestandstype';

  @override
  String get kindPhoto => 'Foto';

  @override
  String get kindReceipt => 'Bon';

  @override
  String get kindWarrantyCard => 'Garantiekaart';

  @override
  String get kindManual => 'Handleiding';

  @override
  String get kindServiceBill => 'Servicefactuur';

  @override
  String get kindOther => 'Overig';

  @override
  String get attachSourceCamera => 'Een foto maken';

  @override
  String get attachSourceGallery => 'Een foto kiezen';

  @override
  String get attachSourcePdf => 'Een PDF kiezen';

  @override
  String get attachRemove => 'Bestand verwijderen';

  @override
  String get attachProcessing => 'Bestand wordt verwerkt';

  @override
  String get actionProcessing => 'Bezig met verwerken';

  @override
  String get attachErrStorageFull =>
      'De opslag is vol. Maak ruimte vrij en probeer het opnieuw.';

  @override
  String get attachErrTooLarge => 'Dit bestand is te groot (maximaal 25 MB).';

  @override
  String get attachErrUnsupported =>
      'Alleen JPEG-, PNG-, WebP- en PDF-bestanden worden ondersteund.';

  @override
  String get attachErrCorrupt => 'Dit bestand kon niet worden gelezen.';

  @override
  String get attachErrNotFound => 'Bestand niet gevonden.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Item opgeslagen, maar $count bestanden konden niet worden bijgevoegd.',
      one: 'Item opgeslagen, maar 1 bestand kon niet worden bijgevoegd.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Dupliceren';

  @override
  String get actionShareInfo => 'Gegevens delen';

  @override
  String savedNamed(String name) {
    return '$name opgeslagen';
  }

  @override
  String get itemDuplicated => 'Item gedupliceerd';

  @override
  String get openInvoice => 'Bon openen';

  @override
  String get addWarrantyInfo => 'Garantie toevoegen';

  @override
  String get detailSectionProduct => 'Product';

  @override
  String get serialShow => 'Tonen';

  @override
  String get serialHide => 'Verbergen';

  @override
  String get serialCopy => 'Kopiëren';

  @override
  String get serialCopied => 'Serienummer gekopieerd';

  @override
  String itemCopyName(String name) {
    return '$name (kopie)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Foto’s en documenten ($count)';
  }

  @override
  String get viewerActionShare => 'Delen';

  @override
  String get viewerActionChangeKind => 'Type wijzigen';

  @override
  String get viewerChangeKindTitle => 'Bestandstype wijzigen';

  @override
  String get viewerEncryptedNote =>
      'Bestanden zijn op dit apparaat versleuteld. Bij het delen wordt een ontsleutelde kopie verzonden.';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'Pagina $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'Pagina $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return 'Pagina $page van $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'Alleen de eerste $count pagina’s worden getoond';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, bestand $index van $total';
  }

  @override
  String get homeSearchHint => 'Zoek items, merk, serienummer…';

  @override
  String get clearSearch => 'Zoekopdracht wissen';

  @override
  String get filterAll => 'Alles';

  @override
  String get sortLabel => 'Sorteren';

  @override
  String get sortExpiry => 'Eerst verlopend';

  @override
  String get sortName => 'Naam';

  @override
  String get sortPurchaseDate => 'Aankoopdatum';

  @override
  String get sortPrice => 'Prijs';

  @override
  String get noMatchesTitle => 'Geen items gevonden';

  @override
  String get clearFilters => 'Filters wissen';

  @override
  String get settingsExpiringTitle => 'Drempel voor \"Verloopt binnenkort\"';

  @override
  String get settingsExpiringHint =>
      'Items waarvan de garantie binnen dit aantal dagen eindigt, tellen als binnenkort verlopend.';

  @override
  String get attentionTitle => 'Aandacht nodig';

  @override
  String get overviewSubtitle => 'Al je garanties op één plek';

  @override
  String get ringCaption => 'onder garantie';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent% van de items met datum onder garantie, $inWarranty van $tracked: $active nog lang geldig, $soon verloopt binnenkort, $expired verlopen';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return 'Onder garantie: $inWarranty van $tracked met datum';
  }

  @override
  String get overviewLegendActive => 'Nog lang geldig';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, tik om te filteren';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Totale waarde van gekochte spullen';

  @override
  String get reportsAddPrice =>
      'Voeg een aankoopprijs toe om de totale waarde te zien';

  @override
  String reportsActive(int count) {
    return '$count onder garantie';
  }

  @override
  String get reportsTimelineTitle =>
      'Garanties die aflopen in de komende 12 maanden';

  @override
  String reportsTimelinePeak(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Piek: $month, $_temp0';
  }

  @override
  String get reportsTimelineNone =>
      'Er lopen geen garanties af in de komende 12 maanden';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'Staafdiagram van garantie-einddata in de komende 12 maanden. De tabel hieronder toont elke maand.';

  @override
  String get reportsTableToggle => 'Als tabel bekijken';

  @override
  String get reportsTableMonth => 'Maand';

  @override
  String get reportsTableCount => 'Verlopende items';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count items';
  }

  @override
  String get reportsBreakdownTitle => 'Per kamer';

  @override
  String get benefitBreakdown => 'Waardeverdeling per kamer en categorie';

  @override
  String get reportsBreakdownByCategory => 'Per categorie';

  @override
  String get reportsNoRoom => 'Geen kamer';

  @override
  String reportsBreakdownRest(int count) {
    return 'Overige ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return '$items in andere valuta niet meegeteld';
  }

  @override
  String get reportsBreakdownLocked =>
      'Zie met Premium wat elke kamer waard is';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'PDF-rapport voor verzekering exporteren';

  @override
  String get reportPdfTitle => 'Garantierapport voor verzekering';

  @override
  String reportPdfGenerated(String date) {
    return 'Gemaakt op $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Eigenaar: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Items: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'Onder garantie: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Totale waarde: $amount';
  }

  @override
  String get reportPdfColumnItem => 'Item';

  @override
  String get reportPdfColumnBrandModel => 'Merk / model';

  @override
  String get reportPdfColumnSerial => 'Serienr.';

  @override
  String get reportPdfColumnPurchased => 'Gekocht';

  @override
  String get reportPdfColumnPrice => 'Prijs';

  @override
  String get reportPdfColumnStatus => 'Garantie';

  @override
  String get reportPdfAppendix => 'Bijlage: bonnen';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Bon: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return '$count afbeeldingen konden niet in dit rapport worden opgenomen';
  }

  @override
  String get reportPdfFooter => 'Prijzen zoals vastgelegd door de eigenaar';

  @override
  String reportPdfPage(String page, String total) {
    return 'Pagina $page / $total';
  }

  @override
  String get reportExportTitle => 'PDF-rapport voor verzekering';

  @override
  String get reportScopeTitle => 'Wat opnemen';

  @override
  String get reportScopeStatus => 'Status';

  @override
  String get reportScopePick => 'Kiezen…';

  @override
  String get reportOptPhotos => 'Itemfoto’s opnemen';

  @override
  String get reportOptReceipts => 'Bonnen opnemen in de bijlage';

  @override
  String get reportOptMask => 'Serienummers verbergen';

  @override
  String get reportOptMaskHint => 'Alleen de laatste 4 tekens worden getoond';

  @override
  String get reportOptOwner => 'Naam van de eigenaar (optioneel)';

  @override
  String get reportPreviewTitle => 'Voorbeeld van pagina 1';

  @override
  String get reportPreviewEmpty => 'Geen items in dit bereik';

  @override
  String get reportPreviewFailed => 'Het voorbeeld kon niet worden getoond';

  @override
  String get reportExportAction => 'Exporteren en delen';

  @override
  String reportGenerating(int done, int total) {
    return 'PDF wordt gemaakt… $done/$total items';
  }

  @override
  String get reportFontJapanese => 'Japans';

  @override
  String get reportFontKorean => 'Koreaans';

  @override
  String get reportFontChineseSimplified => 'Vereenvoudigd Chinees';

  @override
  String get reportFontChineseTraditional => 'Traditioneel Chinees';

  @override
  String get reportFontNeededTitle => 'Lettertype downloaden?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'Dit rapport heeft het lettertype $fonts ($size) nodig om de tekst te tonen. Het wordt één keer gedownload en op dit apparaat bewaard.';
  }

  @override
  String get reportFontDownload => 'Downloaden';

  @override
  String reportFontDownloading(int percent) {
    return 'Lettertype downloaden… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'Lettertype niet gedownload';

  @override
  String get reportFontFailedBody =>
      'U kunt nu exporteren, maar sommige tekens kunnen als vakjes verschijnen.';

  @override
  String get reportFontExportAnyway => 'Toch exporteren';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'Het lettertype $fonts ($size) wordt gedownload wanneer u exporteert.';
  }

  @override
  String reportSkippedSnack(int count) {
    return '$count afbeeldingen konden niet in het rapport worden opgenomen';
  }

  @override
  String get reportExportFailed => 'De PDF kon niet worden gemaakt';

  @override
  String get notifChannelWarranty => 'Garantieherinneringen';

  @override
  String get notifChannelMaintenance => 'Onderhoud';

  @override
  String get notifChannelCustom => 'Eigen herinneringen';

  @override
  String get notifTitleLastDay => 'Vandaag is de laatste dag van de garantie';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Nog $days dagen garantie',
      one: 'Nog 1 dag garantie',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'Garantie verloopt binnenkort';

  @override
  String notifBodyLastDay(String item) {
    return '$item: controleer het vandaag';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: controleer het en maak zo nodig aanspraak op de garantie';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: garantie eindigt op $date (nog $days dagen). Vooraf controleren?';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count garanties verlopen binnenkort';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: vandaag';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: nog $days dagen';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'Een garantie verloopt binnenkort. Open de app om te bekijken.';

  @override
  String get notifGroupHiddenBody => 'Open de app om te bekijken.';

  @override
  String get notifActionView => 'Bekijken';

  @override
  String get notifActionSnoozeSevenDays => '7 dagen uitstellen';

  @override
  String get notifActionSnoozeToLastDay => 'Uitstellen tot laatste dag';

  @override
  String get notifActionDone => 'Klaar';

  @override
  String get notifActionMute => 'Niet meer herinneren';

  @override
  String remSegUpcoming(int count) {
    return 'Aankomend ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'Te laat ($count)';
  }

  @override
  String get remSegDone => 'Klaar';

  @override
  String get remGroupToday => 'Vandaag';

  @override
  String get remGroupThisWeek => 'Deze week';

  @override
  String get remGroupThisMonth => 'Deze maand';

  @override
  String get remGroupLater => 'Later';

  @override
  String remNextDates(String dates) {
    return 'Latere herinneringen: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'Einde: $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Volgende herinnering: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Herinnerd: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Gemarkeerd als gedaan ($milestone)';
  }

  @override
  String get remActionDone => 'Klaar';

  @override
  String get remDoneSnack => 'Gemarkeerd als klaar';

  @override
  String get remSnoozedSevenDays => '7 dagen uitgesteld';

  @override
  String get remSnoozedToLastDay => 'Uitgesteld tot de laatste dag';

  @override
  String get remEmptyUpcoming => 'Geen komende herinneringen';

  @override
  String get remEmptyUpcomingBody =>
      'Garantie- en eigen herinneringen verschijnen hier.';

  @override
  String get remEmptyOverdue => 'Geen herinneringen te laat';

  @override
  String get remEmptyOverdueBody =>
      'Herinneringen die te laat zijn en niet afgerond, verschijnen hier.';

  @override
  String get remEmptyDone => 'Geen afgeronde herinneringen';

  @override
  String get remEmptyDoneBody =>
      'Herinneringen die je als gedaan markeert, verschijnen hier.';

  @override
  String remBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count herinneringen hebben aandacht nodig',
      one: '1 herinnering heeft aandacht nodig',
    );
    return '$_temp0';
  }

  @override
  String get setRemSection => 'Herinneringen';

  @override
  String get setRemEnabled => 'Garantieherinneringen';

  @override
  String get setRemOffsets => 'Standaarddagen voor herinneringen';

  @override
  String get setRemTime => 'Tijdstip van herinnering';

  @override
  String remOffsetsValue(String days) {
    return '$days dagen van tevoren';
  }

  @override
  String get remOffsetsSheetHint =>
      'Kies wanneer je een herinnering wilt voordat de garantie eindigt.';

  @override
  String get remOffsetOnDay => 'Op de laatste dag';

  @override
  String get remOffsetsUseDefault => 'Standaard gebruiken';

  @override
  String get remOffsetsNeedOne => 'Kies er minstens één';

  @override
  String get formRemSection => 'Herinneringen';

  @override
  String get formRemSwitch => 'Herinner me aan deze garantie';

  @override
  String formRemOffsets(String value) {
    return 'Herinner van tevoren: $value dagen';
  }

  @override
  String detailRemRow(int count) {
    return 'Herinneringen ($count aankomend)';
  }

  @override
  String get detailRemOff => 'Garantieherinneringen: uit';

  @override
  String get remBannerOff => 'Meldingen staan uit';

  @override
  String get remBannerEnable => 'Aanzetten';

  @override
  String get primerTitle => 'Word op tijd herinnerd';

  @override
  String get primerBody =>
      'Smart Warranty kan je een melding sturen voordat een garantie eindigt. Herinneringen blijven op dit apparaat.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty kan je een melding sturen wanneer het tijd is voor een herinnering. Herinneringen blijven op dit apparaat.';

  @override
  String get primerAllow => 'Toestaan';

  @override
  String get primerLater => 'Niet nu';

  @override
  String get notifHiddenCustomBody =>
      'Je hebt een herinnering. Open de app om te bekijken.';

  @override
  String get remAdd => 'Herinnering toevoegen';

  @override
  String get remDeletedSnack => 'Herinnering verwijderd';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '1 dag',
    );
    return 'Herhaalt elke $_temp0';
  }

  @override
  String get remFormNewTitle => 'Nieuwe herinnering';

  @override
  String get remFormEditTitle => 'Herinnering bewerken';

  @override
  String get remFieldItem => 'Item';

  @override
  String get remFieldTitle => 'Titel';

  @override
  String get remFieldDate => 'Datum';

  @override
  String get remFieldTime => 'Tijd';

  @override
  String get remFieldRepeat => 'Herhalen';

  @override
  String get remRepeatNone => 'Herhaalt niet';

  @override
  String get remRepeatEveryN => 'Aantal dagen';

  @override
  String get remRepeatDaysField => 'Dagen tussen herinneringen';

  @override
  String get remErrItem => 'Kies een item';

  @override
  String get remNoItemsTitle => 'Voeg eerst een item toe';

  @override
  String get remNoItemsBody =>
      'Een herinnering hoort bij een item. Voeg er een toe en stel dan de herinnering in.';

  @override
  String get remErrTitle => 'Voer een titel in';

  @override
  String get remErrTitleLong => 'Gebruik maximaal 80 tekens';

  @override
  String get remErrDate => 'Kies een datum';

  @override
  String get remErrPast => 'Kies vandaag of een latere datum';

  @override
  String get remErrRepeat => 'Gebruik een getal van 1 tot 365';

  @override
  String get scanReviewTitle => 'Gegevens controleren';

  @override
  String get scanDiscardTitle => 'Gescande gegevens verwerpen?';

  @override
  String get scanReading => 'Bon wordt gelezen…';

  @override
  String scanFoundCount(int count) {
    return '$count gegevens gevonden';
  }

  @override
  String get scanFromReceipt => 'Van de bon';

  @override
  String get scanTapToEnter => '—  (tik om in te voeren)';

  @override
  String scanReceiptSays(String value) {
    return 'Op de bon staat: $value';
  }

  @override
  String get scanUseValue => 'Gebruiken';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'De vorige keer voerde je $duration in voor $name';
  }

  @override
  String get scanNothingRead =>
      'Er kon geen tekst op de bon worden gelezen. Je kunt het nog steeds met de hand invoeren – de foto is bijgevoegd.';

  @override
  String get scanRetake => 'Opnieuw maken';

  @override
  String get scanMoreDetails => 'Meer gegevens';

  @override
  String get scanZoomReceipt => 'De foto van de bon vergroten';

  @override
  String get quickAddScanCode => 'Een code scannen';

  @override
  String get codeScanTitle => 'Een code scannen';

  @override
  String get codeScanHint => 'Richt de camera op een streepjescode of QR-code';

  @override
  String get codeManual => 'Code handmatig invoeren';

  @override
  String get codeManualLabel => 'Code';

  @override
  String get codeFlashTooltip => 'Flits';

  @override
  String get codeCameraError =>
      'De camera kon niet starten. Je kunt de code nog steeds handmatig invoeren.';

  @override
  String codeMatchTitle(String name) {
    return 'Je hebt $name al opgeslagen';
  }

  @override
  String get codeUseAsSerial => 'Gebruiken als serienummer?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'De code lijkt op een serienummer: $serial';
  }

  @override
  String get codeNotSerial => 'Nee';

  @override
  String get codePrimerBody =>
      'Toegang tot de camera toestaan om codes te scannen? Er verlaat niets je apparaat.';

  @override
  String get codeDeniedBody =>
      'Toegang tot de camera is niet verleend, dus codes kunnen niet worden gescand.';

  @override
  String get codeBlockedBody =>
      'Toegang tot de camera staat uit. Zet deze aan in de systeeminstellingen om codes te scannen.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'Volledige bescherming voor je spullen thuis';

  @override
  String get benefitItems => 'Onbeperkt aantal items';

  @override
  String get benefitPdf => 'PDF-rapporten voor verzekering';

  @override
  String get benefitBackup => 'Back-ups met foto’s en bonnen';

  @override
  String get benefitAppLock => 'App-vergrendeling';

  @override
  String get benefitOcr => 'Onbeperkt bonnen scannen';

  @override
  String get benefitAttachments => 'Onbeperkt aantal bestanden per item';

  @override
  String get benefitCsv => 'CSV-export';

  @override
  String get planYearly => 'Jaarabonnement';

  @override
  String get planMonthly => 'Maandabonnement';

  @override
  String get planLifetime => 'Eenmalig';

  @override
  String pricePerYear(String price) {
    return '$price/jaar';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/maand';
  }

  @override
  String paywallSave(int percent) {
    return 'Bespaar $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return '$days dagen gratis proberen';
  }

  @override
  String get paywallTrialGeneric => 'Gratis proefperiode';

  @override
  String paywallCtaTrialDays(int days) {
    return '$days dagen gratis proberen';
  }

  @override
  String get paywallCtaTrial => 'Gratis proberen';

  @override
  String get paywallCtaBuy => 'Kopen';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'Na $days dagen proefperiode automatisch verlengd voor $price tot je opzegt. Op elk moment opzegbaar via Google Play.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'Na de gratis proefperiode automatisch verlengd voor $price tot je opzegt. Op elk moment opzegbaar via Google Play.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. Wordt automatisch verlengd tot je opzegt. Op elk moment opzegbaar via Google Play.';
  }

  @override
  String get paywallLifetimeTerms =>
      'Eenmalige betaling, geen automatische verlenging.';

  @override
  String get paywallClose => 'Sluiten';

  @override
  String get paywallRestore => 'Aankopen herstellen';

  @override
  String get paywallTerms => 'Voorwaarden';

  @override
  String get paywallPrivacy => 'Privacy';

  @override
  String get paywallOfferingError =>
      'De abonnementen konden niet worden geladen.';

  @override
  String get paywallBuying => 'Je aankoop wordt verwerkt';

  @override
  String get paywallPending =>
      'Je aankoop is in behandeling. Premium wordt actief zodra deze is voltooid.';

  @override
  String get paywallFailed =>
      'De aankoop is niet gelukt. Probeer het later opnieuw.';

  @override
  String get paywallWelcomeTitle => 'Welkom bij Premium';

  @override
  String get paywallContinue => 'Doorgaan';

  @override
  String get restoreDone => 'Premium hersteld.';

  @override
  String get restoreNone => 'Geen aankoop gevonden om te herstellen.';

  @override
  String get restoreFailed =>
      'Herstellen mislukt. Je gegevens zijn niet gewijzigd.';

  @override
  String get purchaseRestoreFailed =>
      'Aankopen konden niet worden hersteld. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get restoreBackupAction => 'Back-up herstellen';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Premium bekijken';

  @override
  String itemsLimitTitle(int limit) {
    return 'Je hebt $limit/$limit gratis items gebruikt';
  }

  @override
  String get itemsLimitBody =>
      'Neem Premium om zoveel items toe te voegen als je wilt. De items die je hebt blijven zoals ze zijn.';

  @override
  String get settingsSecuritySection => 'Beveiliging';

  @override
  String get lockSettingTitle => 'App-vergrendeling';

  @override
  String get lockAutoLockTitle => 'Vergrendelen na';

  @override
  String get lockTimeoutImmediate => 'Onmiddellijk';

  @override
  String get lockTimeout1m => '1 minuut';

  @override
  String get lockTimeout5m => '5 minuten';

  @override
  String get lockScreenTitle => 'Smart Warranty is vergrendeld';

  @override
  String get lockScreenBody =>
      'Gebruik je vingerafdruk, gezicht of schermvergrendeling om te openen. De inhoud is verborgen in het scherm met recente apps.';

  @override
  String get lockUnlock => 'Ontgrendelen';

  @override
  String get lockAuthReasonUnlock => 'Smart Warranty ontgrendelen';

  @override
  String get lockAuthReasonEnable =>
      'Bevestig om app-vergrendeling aan te zetten';

  @override
  String get lockAuthReasonDisable =>
      'Bevestig om app-vergrendeling uit te zetten';

  @override
  String get lockEnableTitle => 'App-vergrendeling aanzetten';

  @override
  String get lockEnableBody =>
      'Zolang app-vergrendeling aan staat, tonen meldingen geen itemnamen. App-vergrendeling voorkomt alleen dat anderen de app openen; er komt geen extra versleuteling bij.';

  @override
  String get lockEnableConfirm => 'Aanzetten';

  @override
  String get lockNoScreenLockTitle => 'Stel eerst een schermvergrendeling in';

  @override
  String get lockNoScreenLockBody =>
      'App-vergrendeling gebruikt de schermvergrendeling van je telefoon. Stel er een in via de systeeminstellingen en probeer het opnieuw.';

  @override
  String get lockOpenSecuritySettings => 'Beveiligingsinstellingen openen';

  @override
  String get lockTurnedOffTitle => 'App-vergrendeling uitgeschakeld';

  @override
  String get lockTurnedOffBody =>
      'Je telefoon heeft geen schermvergrendeling meer, dus de app-vergrendeling is uitgeschakeld. Stel een schermvergrendeling in en zet de app-vergrendeling opnieuw aan in Instellingen.';

  @override
  String get settingsUpgradeShort => 'Upgraden';

  @override
  String get settingsManageShort => 'Beheren';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '$used/$limit gratis items gebruikt';
  }

  @override
  String get backupLastToday => 'Vandaag';

  @override
  String backupLastDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen geleden',
      one: '1 dag geleden',
    );
    return '$_temp0';
  }

  @override
  String get backupLastNever => 'Nooit';

  @override
  String get settingsPremiumActive => 'Premium is actief';

  @override
  String get settingsPremiumLifetime => 'Eenmalig';

  @override
  String settingsPremiumUntil(String date) {
    return 'Geldig tot $date';
  }

  @override
  String get settingsAppearanceSection => 'Weergave';

  @override
  String get settingsThemeTitle => 'Thema';

  @override
  String get themeSystem => 'Systeem';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get settingsComfortTitle => 'Comfortweergave';

  @override
  String get settingsComfortHint =>
      'Grotere tekst en knoppen, labels onder pictogrammen, eenvoudigere kaarten.';

  @override
  String get settingsDynamicColorTitle => 'Dynamische kleur';

  @override
  String get settingsDynamicColorHint =>
      'Gebruik de accentkleur van het systeem. Vereist Android 12 of hoger. De statuskleuren van de garantie blijven gelijk.';

  @override
  String get comfortPreviewItemName => 'Wasmachine';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Wasruimte';

  @override
  String get onboardingSkip => 'Overslaan';

  @override
  String get onboardingContinue => 'Doorgaan';

  @override
  String get onboardingStart => 'Aan de slag';

  @override
  String get onboardingStep1Title => 'Al je bonnen op één plek';

  @override
  String get onboardingStep1Body =>
      'Maak foto’s van bonnen en garantiekaarten en vind ze binnen 2 seconden terug';

  @override
  String get onboardingStep2Title => 'Mis nooit meer een garantiedatum';

  @override
  String get onboardingStep2Body =>
      'Herinneringen 30 dagen en 7 dagen van tevoren, en op de einddatum';

  @override
  String get onboardingStep3Title => 'Privé op je telefoon';

  @override
  String get onboardingStep3Body =>
      'Geen account nodig. Bonnen, serienummers en notities zijn versleuteld en blijven alleen op deze telefoon';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Stap $current van $total';
  }

  @override
  String get quickSetupTitle => 'Snelle installatie';

  @override
  String get quickSetupSubtitle => 'Kies een valuta en weergavestijl.';

  @override
  String get quickSetupCurrencyHint =>
      'Gebruikt voor nieuwe items en totalen. Gekozen op basis van je taal.';

  @override
  String get onboardingStep1Note =>
      'Geen account nodig · gegevens blijven op je telefoon';

  @override
  String get onboardingStep2Note =>
      'Je kunt de herinneringen altijd wijzigen in Instellingen';

  @override
  String get onboardingStep3Note =>
      'Vergrendel de app met vingerafdruk of gezicht';

  @override
  String get quickSetupBadge => 'Laatste stap';

  @override
  String get quickSetupNote => 'Je kunt dit later wijzigen in Instellingen';

  @override
  String get quickSetupPreview => 'Voorbeeld';

  @override
  String get settingsCurrencyTitle => 'Valuta';

  @override
  String get currencyPickerTitle => 'Valuta kiezen';

  @override
  String get currencySearchHint => 'Zoeken op valutacode';

  @override
  String get settingsBackupSection => 'Back-up en overdracht';

  @override
  String get settingsOrganizeSection => 'Ordenen';

  @override
  String get settingsBackupSub => 'Sla je spullen op in een bestand';

  @override
  String get settingsRestoreSub => 'Haal spullen terug uit een back-up';

  @override
  String get settingsImportSub => 'Voeg spullen toe uit een spreadsheet';

  @override
  String get settingsExportSub => 'Sla je lijst met spullen op als spreadsheet';

  @override
  String get backupTitle => 'Back-up maken';

  @override
  String get restoreTitle => 'Herstellen';

  @override
  String get backupStepContent => 'Inhoud';

  @override
  String get backupStepPassword => 'Wachtwoord';

  @override
  String get backupStepSave => 'Opslaan';

  @override
  String backupFreeWarning(int files) {
    return 'Deze back-up bevat $files foto’s en bonnen niet. Bonnen zijn je bewijs bij een garantieclaim. Premium maakt een back-up van alles.';
  }

  @override
  String get backupThumbsOnly => 'Alleen miniaturen bewaren';

  @override
  String get backupTooLarge =>
      'Deze back-up is groter dan 2 GB. Bewaar alleen miniaturen om hem kleiner te maken.';

  @override
  String get backupTooLargeThumbs =>
      'Deze back-up is nog steeds groter dan 2 GB, omdat bonnen en documenten hun origineel houden.';

  @override
  String get backupContinue => 'Doorgaan';

  @override
  String get backupPasswordLabel => 'Wachtwoord';

  @override
  String get backupPasswordConfirm => 'Wachtwoord bevestigen';

  @override
  String get backupPasswordShow => 'Wachtwoord tonen';

  @override
  String get backupPasswordHide => 'Wachtwoord verbergen';

  @override
  String get backupPasswordHelp => 'Minstens 8 tekens';

  @override
  String get backupPasswordTooShort => 'Gebruik minstens 8 tekens';

  @override
  String get backupPasswordMismatch => 'De wachtwoorden komen niet overeen';

  @override
  String get backupStrengthWeak => 'Zwak';

  @override
  String get backupStrengthFair => 'Redelijk';

  @override
  String get backupStrengthStrong => 'Sterk';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty kan dit wachtwoord niet herstellen. Bewaar het op een veilige plek.';

  @override
  String get backupPasswordSaved => 'Ik heb het wachtwoord veilig bewaard';

  @override
  String get backupNotEstimated => 'Niet geschat';

  @override
  String get backupMissingLength =>
      'Voer een wachtwoord van minstens 8 tekens in.';

  @override
  String get backupMissingConfirm => 'Voer hetzelfde wachtwoord nogmaals in.';

  @override
  String get backupMissingTick =>
      'Vink het vakje aan als u het wachtwoord hebt bewaard.';

  @override
  String get backupSaving => 'Back-up wordt gemaakt…';

  @override
  String backupProgress(int done, int total) {
    return '$done van $total';
  }

  @override
  String get backupPicking => 'Kies waar je het bestand wilt opslaan';

  @override
  String get backupNotSavedTitle => 'Nog niet opgeslagen';

  @override
  String get backupNotSavedBody =>
      'De back-up is klaar, maar je hebt nog niet gekozen waar je hem opslaat.';

  @override
  String get backupChooseLocation => 'Locatie kiezen';

  @override
  String get backupLeave => 'Verlaten';

  @override
  String backupDoneTitle(int items) {
    return 'Back-up van $items items gemaakt';
  }

  @override
  String get backupDoneTip =>
      'Bewaar het bestand ergens anders dan op deze telefoon, zoals Google Drive of een computer. Raak je de telefoon kwijt, dan kun je toch herstellen.';

  @override
  String backupDoneSkippedFields(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count velden konden niet worden gelezen en zijn leeg gelaten',
      one: '1 veld kon niet worden gelezen en is leeg gelaten',
    );
    return '$_temp0';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count bestanden konden niet worden gelezen en staan niet in de back-up',
      one: '1 bestand kon niet worden gelezen en staat niet in de back-up',
    );
    return '$_temp0';
  }

  @override
  String get backupDone => 'Klaar';

  @override
  String get backupFailedStorage => 'Niet genoeg vrije ruimte voor de back-up.';

  @override
  String get backupFailedGeneric => 'De back-up kon niet worden gemaakt.';

  @override
  String get backupTryAgain => 'Opnieuw proberen';

  @override
  String get backupStopTitle => 'Back-up stoppen?';

  @override
  String get backupStopBody => 'Het onvoltooide bestand wordt verwijderd.';

  @override
  String get backupStopConfirm => 'Stoppen';

  @override
  String get backupKeepGoing => 'Doorgaan';

  @override
  String get backupContentHeading => 'Wat wordt er bewaard?';

  @override
  String get backupStatItems => 'items';

  @override
  String get backupStatFiles => 'foto’s & documenten';

  @override
  String backupLastAt(String when) {
    return 'Laatste back-up: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'Kleiner bestand, ongeveer $size. Bonnen blijven volledig.';
  }

  @override
  String get backupEncryptedNote =>
      'Het back-upbestand wordt versleuteld met het wachtwoord dat je in de volgende stap instelt.';

  @override
  String get backupPasswordHeading => 'Stel een wachtwoord in voor de back-up';

  @override
  String get backupBack => 'Terug';

  @override
  String get backupDoneBody =>
      'Foto’s en bonnen zitten in het bestand, versleuteld met je wachtwoord.';

  @override
  String get backupDoneBodyNoFiles =>
      'Foto’s en bonnen zitten niet in dit bestand. Het is versleuteld met je wachtwoord.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items items · $files bestanden · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items items · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Kies het back-upbestand (.swbackup) dat je wilt herstellen.';

  @override
  String get restoreChooseFile => 'Bestand kiezen';

  @override
  String restorePasswordPrompt(String name) {
    return 'Voer het wachtwoord in voor $name';
  }

  @override
  String get restoreOpen => 'Openen';

  @override
  String get restoreWrongPassword => 'Onjuist wachtwoord';

  @override
  String get restoreErrCorrupted =>
      'Het back-upbestand is beschadigd of onvolledig. Er is niets gewijzigd op deze telefoon.';

  @override
  String get restoreErrNotBackup => 'Dit is geen back-up van Smart Warranty.';

  @override
  String get restoreErrNewer =>
      'Deze back-up is gemaakt met een nieuwere versie van de app. Werk de app bij en probeer het opnieuw.';

  @override
  String get restoreNoFiles => 'Deze back-up bevat geen foto’s of bonnen.';

  @override
  String get restoreThumbsOnly =>
      'Sommige foto\'s in deze back-up zijn alleen miniaturen.';

  @override
  String get restoreUpdateExisting =>
      'Items die ik al heb bijwerken als de back-up nieuwer is';

  @override
  String get restoreAction => 'Herstellen';

  @override
  String get restoring => 'Bezig met herstellen…';

  @override
  String get restoreKeepOpenNote =>
      'Houd de app geopend totdat het herstel klaar is.';

  @override
  String restoreDoneTitle(int added) {
    return '$added items hersteld';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '$count items die al aanwezig waren, zijn overgeslagen';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '$count items zijn bijgewerkt';
  }

  @override
  String restoreDoneFiles(int count) {
    return '$count bestanden konden niet worden hersteld';
  }

  @override
  String restoreDamaged(int count) {
    return '$count beschadigde records kunnen niet worden hersteld';
  }

  @override
  String get restoreFailedStorage =>
      'Niet genoeg vrije ruimte om te herstellen. Maak ruimte vrij op deze telefoon en probeer het opnieuw. Je gegevens zijn niet gewijzigd.';

  @override
  String get restoreRetryNote =>
      'Het laatste herstel is niet voltooid. Je gegevens zijn niet gewijzigd. Voer het wachtwoord in om het opnieuw te proberen.';

  @override
  String get restoreChooseOther => 'Ander bestand kiezen';

  @override
  String get backupBannerTitle => 'Maak een back-up van je items';

  @override
  String get backupBannerBody =>
      'Het is meer dan 30 dagen geleden. Sla een back-up op, zodat je bonnen niet verloren gaan als je telefoon kwijtraakt.';

  @override
  String get backupBannerAction => 'Back-up maken';

  @override
  String get backupBannerDismiss => 'Sluiten';

  @override
  String get csvImportTitle => 'CSV importeren';

  @override
  String get csvExportTitle => 'CSV exporteren';

  @override
  String get csvPickPrompt =>
      'Kies een CSV-bestand. Kolommen worden automatisch gekoppeld en je kunt ze daarna aanpassen.';

  @override
  String get csvPickAction => 'Bestand kiezen';

  @override
  String get csvErrTooLarge => 'Het bestand is groter dan 5 MB.';

  @override
  String get csvErrUnreadable => 'Het bestand kon niet worden gelezen.';

  @override
  String get csvErrEmpty => 'Het bestand bevat geen gegevensrijen.';

  @override
  String csvFileSummary(int rows, int columns) {
    String _temp0 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows rijen',
      one: '1 rij',
    );
    String _temp1 = intl.Intl.pluralLogic(
      columns,
      locale: localeName,
      other: '$columns kolommen',
      one: '1 kolom',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get csvAutoDetected => 'automatisch herkend';

  @override
  String get csvMapTitle => 'Koppel kolommen aan velden van Smart Warranty';

  @override
  String get csvMapSkip => 'Overslaan';

  @override
  String get csvMapUnrecognized => 'Niet herkend';

  @override
  String get csvMapFileColumn => 'Kolom in bestand';

  @override
  String get csvMapNameRequired => 'Koppel een kolom aan Naam om door te gaan';

  @override
  String get csvPreviewTitle => 'Voorbeeld van de eerste rij';

  @override
  String csvPreviewRow(int row) {
    return 'Rij $row';
  }

  @override
  String csvImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rijen importeren',
      one: '1 rij importeren',
    );
    return '$_temp0';
  }

  @override
  String get csvImportFailed => 'Importeren mislukt. Er is niets toegevoegd.';

  @override
  String csvOverLimitTitle(int count) {
    return 'Nog $count items vereisen Premium';
  }

  @override
  String get csvOverLimitBody =>
      'Het gratis abonnement biedt plaats aan 25 items. Upgrade om de rest toe te voegen.';

  @override
  String get csvViewErrors => 'Rijen met fouten bekijken';

  @override
  String get csvErrorsTitle => 'Rijen met fouten';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Rij $row: $reasons';
  }

  @override
  String get csvShareErrors => 'Delen';

  @override
  String get csvDone => 'Klaar';

  @override
  String get csvRowDateInvalid => 'De datum is ongeldig';

  @override
  String get csvRowPriceUnreadable => 'De prijs kan niet worden gelezen';

  @override
  String get csvRowMonthsUnreadable =>
      'De garantiemaanden kunnen niet worden gelezen';

  @override
  String get csvRowCategoryTooLong => 'De categorienaam is te lang';

  @override
  String get csvRowRoomTooLong => 'De kamernaam is te lang';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'Naam';

  @override
  String get csvFieldCategory => 'Categorie';

  @override
  String get csvFieldRoom => 'Kamer';

  @override
  String get csvFieldBrand => 'Merk';

  @override
  String get csvFieldModel => 'Model';

  @override
  String get csvFieldSerial => 'Serienummer';

  @override
  String get csvFieldBarcode => 'Streepjescode';

  @override
  String get csvFieldPurchaseDate => 'Aankoopdatum';

  @override
  String get csvFieldPrice => 'Prijs';

  @override
  String get csvFieldCurrency => 'Valuta';

  @override
  String get csvFieldRetailer => 'Winkel';

  @override
  String get csvFieldInvoiceNo => 'Factuurnummer';

  @override
  String get csvFieldWarrantyMonths => 'Garantiemaanden';

  @override
  String get csvFieldWarrantyEnd => 'Einde garantie';

  @override
  String get csvFieldStatus => 'Status';

  @override
  String get csvFieldNotes => 'Notities';

  @override
  String get csvExportDelimiter => 'Scheidingsteken';

  @override
  String get csvDelimComma => 'Komma ( , )';

  @override
  String get csvDelimSemicolon => 'Puntkomma ( ; )';

  @override
  String get csvExportHint =>
      'Gebruik een puntkomma als je spreadsheet alles in één kolom opent.';

  @override
  String get csvExportAction => 'Exporteren';

  @override
  String get csvExportFailed => 'Het bestand kon niet worden geëxporteerd.';

  @override
  String get settingsVersionTitle => 'Versie';

  @override
  String get diagnosticsTitle => 'Diagnose';

  @override
  String get diagnosticsScheduled => 'Geplande herinneringen';

  @override
  String get diagnosticsSchedulerError => 'Laatste planningsfout';

  @override
  String get diagnosticsAppError => 'Laatste app-fout';

  @override
  String get diagnosticsNone => 'Geen';

  @override
  String get diagnosticsDataSize => 'Gegevensgrootte';

  @override
  String get galleryTitle => 'Ontwerpgalerij';

  @override
  String get galleryItemFridge => 'Koelkast';

  @override
  String get galleryItemWasher => 'Wasmachine';

  @override
  String get galleryItemMicrowave => 'Magnetron';

  @override
  String get galleryItemFan => 'Staande ventilator';

  @override
  String get galleryRoom => 'Keuken';

  @override
  String get galleryPaywallTitle => 'Limiet van 25 items';

  @override
  String get galleryPaywallBody =>
      'Upgrade om er zoveel toe te voegen als je wilt.';

  @override
  String get galleryButtonSave => 'Opslaan';

  @override
  String get galleryButtonTonal => 'Tonaal';

  @override
  String get galleryButtonCancel => 'Annuleren';

  @override
  String get galleryButtonText => 'Tekst';

  @override
  String get galleryEmptyTitle => 'Nog geen items';

  @override
  String get galleryEmptyBody =>
      'Voeg je eerste item toe om de garantie bij te houden.';

  @override
  String get galleryEmptyAction => 'Item toevoegen';

  @override
  String get settingsSupportSection => 'Ondersteuning';

  @override
  String get feedbackTitle => 'Feedback sturen';

  @override
  String get feedbackSubtitle => 'Mail ons met de gegevens van je apparaat';

  @override
  String get feedbackPreviewTitle => 'Voorbeeld van je e-mail';

  @override
  String get feedbackPreviewNote =>
      'Je e-mail bevat alleen deze gegevens. Je items worden nooit meegestuurd.';

  @override
  String feedbackDevice(String value) {
    return 'Apparaat: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'Appversie: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'Taal: $value';
  }

  @override
  String get feedbackSend => 'Verzenden';

  @override
  String get feedbackSubject => 'Feedback over Smart Warranty';

  @override
  String feedbackNoMail(String email) {
    return 'Geen e-mailapp gevonden. Adres gekopieerd: $email';
  }

  @override
  String get rateTitle => 'De app beoordelen';

  @override
  String get shareTitle => 'Vertel het een vriend';

  @override
  String shareText(String url) {
    return 'Ik bewaar mijn garanties in Smart Warranty. Het is privé en werkt offline: $url';
  }

  @override
  String get settingsLegalSection => 'Juridisch';

  @override
  String get privacyPolicyTitle => 'Privacybeleid';

  @override
  String get termsTitle => 'Gebruiksvoorwaarden';

  @override
  String get licensesTitle => 'Open-sourcelicenties';

  @override
  String get settingsDangerSection => 'Gevarenzone';

  @override
  String get wipeTitle => 'Alle gegevens verwijderen';

  @override
  String get wipeSubtitle =>
      'Wis alle items, bestanden en instellingen op dit apparaat';

  @override
  String get wipeDialogTitle => 'Alle gegevens verwijderen?';

  @override
  String get wipeDialogBody =>
      'Alle items, foto’s, documenten, herinneringen en instellingen op dit apparaat worden gewist en kunnen niet worden hersteld. Back-upbestanden (.swbackup) en CSV-bestanden die je al hebt geëxporteerd blijven staan waar je ze hebt opgeslagen. Je Premium-abonnement hoort bij je Google Play-account en wordt niet aangetast.';

  @override
  String get wipeConfirmWord => 'WISSEN';

  @override
  String wipeTypePrompt(String word) {
    return 'Typ $word om te bevestigen';
  }

  @override
  String get wipeConfirmButton => 'Alles verwijderen';

  @override
  String get wipeRunning => 'Bezig met verwijderen…';

  @override
  String get wipeFailed => 'Niet alles kon worden gewist. Probeer het opnieuw.';

  @override
  String get wipeRetry => 'Opnieuw proberen';

  @override
  String get actionRetry => 'Opnieuw proberen';

  @override
  String get actionGoBack => 'Terug';

  @override
  String get unreadableTitle => 'Versleutelingssleutel kwijt';

  @override
  String get unreadableBody =>
      'Serienummers, factuurnummers, notities en bijlagen kunnen niet meer worden gelezen. Al het andere kan blijven.';

  @override
  String get unreadableAction => 'Sleutel opnieuw instellen';

  @override
  String get keyResetDialogTitle => 'Versleutelingssleutel opnieuw instellen?';

  @override
  String get keyResetDialogLost =>
      'Wordt verwijderd: serienummers, factuurnummers, notities, bijlagen en concepten.';

  @override
  String get keyResetDialogKept =>
      'Blijft bewaard: namen, merken, modellen, aankoopdatums, prijzen, garantiedatums, herinneringen, categorieën en kamers.';

  @override
  String get keyResetFailed =>
      'De sleutel kon niet opnieuw worden ingesteld. Probeer het opnieuw.';

  @override
  String get keyResetBannerTitle =>
      'Versleutelingssleutel is opnieuw ingesteld';

  @override
  String get keyResetBannerBody =>
      'Heb je een back-up? Herstel die dan om serienummers, notities en bijlagen terug te krijgen.';

  @override
  String restoreDoneRepaired(int count) {
    return '$count items hebben hun serienummers, notities en bestanden terug';
  }

  @override
  String get dbUnavailableTitle => 'Je gegevens kunnen niet worden geopend';

  @override
  String get dbUnavailableBody =>
      'Je gegevens staan nog op deze telefoon, maar de app kon ze niet openen. Start de app opnieuw om het nog eens te proberen.';

  @override
  String get dbUnavailableAction => 'App opnieuw starten';

  @override
  String get keystoreStuckBody =>
      'De app kan de versleutelingssleutel nog steeds niet lezen. Start je telefoon opnieuw en probeer het nog eens. Helpt dat niet, dan kun je de sleutel opnieuw instellen: serienummers, notities en bijlagen worden verwijderd, al het andere blijft bewaard.';

  @override
  String get dbMigrationFailedBody =>
      'Deze update kon je gegevens niet openen. Je gegevens staan nog veilig op deze telefoon. Werk de app opnieuw bij zodra er een oplossing is.';

  @override
  String dbCorruptBody(String date) {
    return 'Je gegevensbestand is beschadigd. Een kopie van $date, gemaakt vóór de laatste update, staat nog op deze telefoon.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Eerdere kopie herstellen';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'Kopie van $date herstellen?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'Items en bestanden die na $date zijn toegevoegd, gaan verloren. De app start daarna opnieuw.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Herstellen en opnieuw starten';

  @override
  String get dbCorruptNoCopyBody =>
      'Je gegevensbestand is beschadigd en kan niet worden geopend. Het blijft op deze telefoon. Als je een back-upbestand hebt, kun je daaruit herstellen.';

  @override
  String get dbBackupRestoreAction => 'Herstellen uit back-up';

  @override
  String get dbBackupRestoreTitle => 'Herstellen uit een back-up?';

  @override
  String get dbBackupRestoreBody =>
      'De beschadigde gegevens worden apart gezet, niet verwijderd. De app start opnieuw met lege gegevens en opent Herstellen, dat alleen terugzet wat je back-up bevat. Houd je .swbackup-bestand en het wachtwoord bij de hand. Instellingen zoals taal, weergave en app-vergrendeling moeten opnieuw worden ingesteld. Verlaat je Herstellen, dan begin je met lege gegevens.';

  @override
  String get dbBackupRestoreConfirm => 'Doorgaan en opnieuw starten';

  @override
  String get settingsLanguageTitle => 'Taal';

  @override
  String get settingsLanguageSystem => 'Systeemstandaard';

  @override
  String get supportTitle => 'Merkondersteuning';

  @override
  String get supportCall => 'Bellen voor garantie';

  @override
  String supportCallNumber(String phone) {
    return '$phone bellen';
  }

  @override
  String get supportWebsite => 'Website';

  @override
  String get supportEmailAction => 'E-mail sturen';

  @override
  String supportVerifiedOn(String date) {
    return 'Gecontroleerd op $date';
  }

  @override
  String supportSource(String date) {
    return 'Smart Warranty-supportoverzicht, bijgewerkt op $date';
  }

  @override
  String get supportStale =>
      'Kon geen nieuwere versie ophalen. Opgeslagen gegevens worden getoond.';

  @override
  String get supportNeedsBrand => 'Dit item heeft nog geen merk.';

  @override
  String supportNoBrand(String brand) {
    return 'Nog geen supportgegevens voor $brand.';
  }

  @override
  String get supportNotPublished => 'Nog geen supportoverzicht voor dit land.';

  @override
  String get supportOffline =>
      'Kon het supportoverzicht niet laden. Controleer de verbinding en probeer het opnieuw.';

  @override
  String get supportCountry => 'Land';

  @override
  String get supportCountryNeeded =>
      'Kies je land om merkondersteuning te zien.';

  @override
  String supportCountryChange(String country) {
    return '$country · Wijzigen';
  }

  @override
  String get supportEditBrand => 'Merk bewerken';

  @override
  String get supportCountrySearch => 'Land zoeken';

  @override
  String get supportChooseCountry => 'Land kiezen';

  @override
  String get restoreStepFile => 'Bestand';

  @override
  String get restoreStepReview => 'Controleren';

  @override
  String get restorePreviewNew => 'Nieuwe items';

  @override
  String get restorePreviewExisting => 'Al aanwezig';

  @override
  String get restorePreviewMissing => 'Ontbrekende of beschadigde bestanden';

  @override
  String get restorePreviewKept => 'Blijven ongewijzigd';

  @override
  String get restorePreviewUpdated => 'Bijgewerkt als de back-up nieuwer is';

  @override
  String get csvResultToAdd => 'Toe te voegen';

  @override
  String get csvDiscardTitle => 'Niet-opgeslagen gegevens verwijderen?';

  @override
  String get csvResultAdded => 'Toegevoegd';

  @override
  String get csvResultDuplicates => 'Dubbele';

  @override
  String get csvResultErrors => 'Fouten';

  @override
  String get csvExporting => 'Exporteren…';

  @override
  String get paywallLoading => 'Abonnementen laden…';

  @override
  String get lockTimeoutNeedsLock =>
      'Zet app-vergrendeling aan om deze tijd in te stellen';

  @override
  String get reportsEmptyTitle => 'Nog geen rapportgegevens';

  @override
  String get reportsEmptyBody =>
      'Voeg items met hun prijs toe om de totale waarde en het einde van garanties te zien.';

  @override
  String get csvPickHint =>
      'De naamkolom is verplicht. Je ziet een voorbeeld voordat er iets wordt opgeslagen.';

  @override
  String get wizardStepBasic => 'Basis';

  @override
  String get wizardNext => 'Volgende';

  @override
  String get wizardBasicHint =>
      'Een naam en de garantie zijn genoeg om op te slaan.';

  @override
  String get wizardAttachHint =>
      'Een foto van de bon maakt een garantieclaim makkelijker.';

  @override
  String get wizardOptionalHint => 'Optioneel. Je kunt dit later invullen.';

  @override
  String get detailSectionEmpty => 'Nog geen gegevens';

  @override
  String get detailSectionAdd => 'Toevoegen';

  @override
  String get codeOpenExisting => 'Bestaand item openen';

  @override
  String get codeKeepCode => 'Deze code toch gebruiken';

  @override
  String get noWarrantyTitle => 'Nog geen garantieperiode';

  @override
  String get noWarrantyBody => 'De app herinnert je niet aan dit item.';

  @override
  String get noWarrantySave => 'Toch opslaan';

  @override
  String get fieldResponsible => 'Verantwoordelijke';

  @override
  String get noResponsible => 'Niemand toegewezen';

  @override
  String get householdTitle => 'Huisgenoten';

  @override
  String get householdLocalNote =>
      'Alleen op deze telefoon opgeslagen, niet gesynchroniseerd.';

  @override
  String get householdEmpty => 'Nog geen huisgenoten';

  @override
  String get householdEmptyBody =>
      'Voeg de mensen in je huishouden toe, zodat je kunt aangeven wie voor welk item zorgt.';

  @override
  String get householdAdd => 'Lid toevoegen';

  @override
  String get newMemberTitle => 'Nieuwe huisgenoot';

  @override
  String get editMemberTitle => 'Huisgenoot bewerken';

  @override
  String get memberRoleLabel => 'Rol (optioneel)';

  @override
  String get errRoleTooLong => 'De rol mag maximaal 40 tekens zijn';

  @override
  String get csvRowMemberTooLong =>
      'De naam van de verantwoordelijke is te lang';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items hebben dan geen verantwoordelijke meer.',
      one: '1 item heeft dan geen verantwoordelijke meer.',
      zero: 'Er worden geen items geraakt.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Verlengde garantie toevoegen';

  @override
  String get coverageAddReturn => 'Retourtermijn toevoegen';

  @override
  String get coverageKindExtended => 'Verlengde garantie';

  @override
  String get coverageKindReturn => 'Retourtermijn';

  @override
  String get coverageNameLabel => 'Naam (optioneel)';

  @override
  String get coverageStartLabel => 'Startdatum';

  @override
  String get coverageEndLabel => 'Einddatum';

  @override
  String get coverageReturnEndLabel => 'Retourneren tot';

  @override
  String get coverageProviderLabel => 'Aanbieder (optioneel)';

  @override
  String get coverageCostLabel => 'Kosten (optioneel)';

  @override
  String coverageDaysChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String coverageMonthsChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maanden',
      one: '1 maand',
    );
    return '$_temp0';
  }

  @override
  String coverageUntil(String date) {
    return 'Tot $date';
  }

  @override
  String get coverageStateActive => 'Actief';

  @override
  String get coverageStateEnded => 'Verlopen';

  @override
  String get coverageStateUpcoming => 'Nog niet gestart';

  @override
  String get errCoverageEndRequired => 'Kies een einddatum';

  @override
  String get errCoverageEndBeforeStart =>
      'De einddatum ligt voor de startdatum';

  @override
  String errTooManyCoverages(int max) {
    return 'Maximaal $max dekkingen per item';
  }

  @override
  String get errReturnWindowDuplicate => 'Dit item heeft al een retourtermijn';

  @override
  String get detailSectionCoverage => 'Overige dekking';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Nog $days dagen om te retourneren',
      one: 'Nog 1 dag om te retourneren',
      zero: 'Laatste dag om te retourneren',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item kan tot $date worden geretourneerd.';
  }

  @override
  String get notifHiddenReturnBody =>
      'Een retourtermijn verloopt binnenkort. Open de app om te bekijken.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'Gedeelde bestanden';

  @override
  String sharedCount(int count) {
    return 'Bestanden: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'Overgeslagen bestanden: $count.';
  }

  @override
  String get sharedLimits =>
      'Maximaal 10 afbeeldingen of pdf’s per keer, 25 MB per stuk.';

  @override
  String get sharedCreate => 'Nieuw item maken';

  @override
  String get sharedAttach => 'Aan bestaand item toevoegen';

  @override
  String get sharedPickItem => 'Kies een item';

  @override
  String get sharedAttachAction => 'Toevoegen';

  @override
  String get sharedWaiting =>
      'Er wachten gedeelde bestanden. Ze verschijnen zodra u hier klaar bent.';

  @override
  String sharedAttached(String name, int count) {
    return 'Bestanden toegevoegd aan $name: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'Toegevoegde bestanden: $saved van $total';
  }

  @override
  String get sweepTitle => 'Kamer voor kamer toevoegen';

  @override
  String get sweepHint => 'Loop door je huis en fotografeer item na item';

  @override
  String get sweepPickRoom => 'In welke kamer ben je?';

  @override
  String get sweepNext => 'Volgend item';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items toegevoegd',
      one: '1 item toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count items hebben nog geen garantie. Voeg die toe om een herinnering te krijgen voordat die verloopt.',
      one: '1 item heeft nog geen garantie. Voeg die toe om een herinnering te krijgen voordat die verloopt.',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'Naar Home';

  @override
  String get sweepAnotherRoom => 'Nog een kamer toevoegen';

  @override
  String get sameReceiptTitle => 'Item van deze bon toevoegen';

  @override
  String sameReceiptPriceOf(String name) {
    return 'Prijs van $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'Dit is mogelijk het totaal van de bon. Wijzig het in de prijs van alleen dit item.';

  @override
  String get scanLabelAction => 'Apparaatlabel scannen';

  @override
  String get readAgainAction => 'Opnieuw lezen';

  @override
  String get readSheetTitle => 'Gevonden gegevens';

  @override
  String get readCheckHint =>
      'Vergelijk elke code met het origineel: 0 en O, 1 en I zijn makkelijk te verwarren.';

  @override
  String readCurrentValue(String value) {
    return 'Opgeslagen: $value';
  }

  @override
  String get readReceiptTotal => 'Totaal van de bon';

  @override
  String get readApply => 'Toepassen';

  @override
  String get readNothing =>
      'Er konden geen gegevens worden gelezen. Een scherpe foto van dichtbij werkt het best.';

  @override
  String get readNothingNew =>
      'Niets nieuws: deze gegevens zijn al opgeslagen.';

  @override
  String get missingLabel => 'Ontbreekt';

  @override
  String get missingWarranty => 'Zonder garantie';

  @override
  String get missingReceipt => 'Zonder bon';

  @override
  String get missingPhoto => 'Zonder foto';

  @override
  String get missingSerial => 'Zonder serienummer';

  @override
  String healthScore(int percent) {
    return 'Gegevens $percent% compleet';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items zonder garantie',
      one: '1 item zonder garantie',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items zonder bon',
      one: '1 item zonder bon',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items zonder foto',
      one: '1 item zonder foto',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'Uw maandoverzicht';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count garanties verlopen in de komende $days dagen',
      one: '1 garantie verloopt in de komende $days dagen',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items met onvolledige gegevens',
      one: '1 item met onvolledige gegevens',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => 'Al meer dan 30 dagen geen back-up';

  @override
  String get setDigest => 'Maandoverzicht';

  @override
  String get setDigestHint =>
      'Op de 1e, overgeslagen als er niets te melden is';

  @override
  String get checkupTitle => 'Controleren voordat de garantie eindigt';

  @override
  String get checkupOk => 'In orde';

  @override
  String get checkupProblem => 'Probleem';

  @override
  String get checkupAllGood => 'Alles in orde';

  @override
  String get checkupHint => 'Beantwoord alle punten om af te ronden.';

  @override
  String get checkupClaim => 'Garantie aanvragen';

  @override
  String get checkupContactSeller =>
      'Neem contact op met de winkel waar u het kocht en neem de aankooppapieren mee die u nog hebt.';

  @override
  String get checkupDisclaimer =>
      'Dit zijn suggesties voor uw eigen controle. Ze vervangen geen monteur en niet de garantievoorwaarden van de fabrikant. Maak het apparaat niet open.';

  @override
  String get checkupAllGoodSnack => 'Alles ziet er goed uit';

  @override
  String get notifActionCheck => 'Controleren';

  @override
  String get checkScreen =>
      'Het scherm heeft geen dode pixels, strepen of vlekken';

  @override
  String get checkTvSpeakers =>
      'De luidsprekers klinken helder, zonder gekraak';

  @override
  String get checkTvPorts => 'De HDMI- en USB-poorten herkennen apparaten';

  @override
  String get checkTvWifi => 'De wifi blijft verbonden';

  @override
  String get checkTvRemote => 'De afstandsbediening en knoppen werken';

  @override
  String get checkTouch => 'Het aanraakscherm reageert in elke hoek';

  @override
  String get checkBattery =>
      'De batterij loopt niet snel leeg en is niet opgezwollen';

  @override
  String get checkCharging => 'Het opladen verloopt stabiel';

  @override
  String get checkSoundAndCamera =>
      'De luidspreker, microfoon en camera werken';

  @override
  String get checkKeyboard => 'Het toetsenbord en touchpad werken';

  @override
  String get checkLaptopPorts => 'Opladen en alle poorten werken';

  @override
  String get checkLaptopHeat =>
      'De ventilator is stil en niets raakt oververhit';

  @override
  String get checkCooling => 'Het koelt snel en gelijkmatig';

  @override
  String get checkDripping => 'De binnenunit lekt geen water';

  @override
  String get checkNoise => 'Er zijn geen vreemde geluiden of trillingen';

  @override
  String get checkSmell => 'Er is geen vreemde geur';

  @override
  String get checkAcRemote => 'De afstandsbediening en alle standen werken';

  @override
  String get checkWashCycle =>
      'Wassen, spoelen en centrifugeren gaan door tot het einde';

  @override
  String get checkWaterLeak => 'Er lekt geen water';

  @override
  String get checkDoorSeal => 'De deur en het rubber sluiten goed';

  @override
  String get checkControls => 'De knoppen en het bedieningspaneel werken';

  @override
  String get checkFridgeCold => 'De koelkast en vriezer zijn koud genoeg';

  @override
  String get checkFrost => 'Er is geen ongewone water- of ijsvorming';

  @override
  String get checkLightAndPanel =>
      'De verlichting en het bedieningspaneel werken';

  @override
  String get checkLikeNew => 'Het werkt nog zo goed als nieuw';

  @override
  String get checkDamage => 'Niets is gebarsten, los of verbogen';

  @override
  String get checkMovingParts => 'Knoppen, sloten en bewegende delen werken';

  @override
  String get checkUnusualSigns =>
      'Er is geen vreemd geluid, vreemde geur of hitte';

  @override
  String get checkAccessories => 'De meegeleverde accessoires werken nog';

  @override
  String get claimTitle => 'Iets kapot?';

  @override
  String claimRow(String status) {
    return 'Garantieclaim: $status';
  }

  @override
  String get claimStatusDraft => 'Niet verzonden';

  @override
  String get claimStatusSubmitted => 'Verzonden';

  @override
  String get claimStatusResolved => 'Afgehandeld';

  @override
  String get claimStatusRejected => 'Afgewezen';

  @override
  String get claimCoverTitle => 'Valt het nog onder garantie?';

  @override
  String get claimCoverOwn => 'Gedekt door de eigen garantie';

  @override
  String claimReturnOpen(String date) {
    return 'Kan nog worden geretourneerd tot $date';
  }

  @override
  String get claimPapersTitle => 'Papieren';

  @override
  String get claimPaperHave => 'Aanwezig';

  @override
  String get claimPaperMissing => 'Ontbreekt';

  @override
  String get claimContactTitle => 'Contact';

  @override
  String claimContactSeller(String retailer) {
    return 'Gekocht bij $retailer';
  }

  @override
  String get claimFaultTitle => 'Wat is er mis';

  @override
  String get claimFaultHint => 'Beschrijf het defect en wanneer het optreedt';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Foto’s van het defect ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Foto toevoegen';

  @override
  String get kindFaultPhoto => 'Foto van het defect';

  @override
  String get claimRecordTitle => 'Claim vastleggen';

  @override
  String get claimFieldStatus => 'Status';

  @override
  String get claimFieldDate => 'Verzonden op';

  @override
  String get claimFieldReference => 'Zaaknummer';

  @override
  String get claimFollowUp => 'Herinner mij aan opvolging';

  @override
  String get claimFollowUpDate => 'Herinneringsdatum';

  @override
  String get claimFollowUpTitle => 'Garantieclaim opvolgen';

  @override
  String get claimMarkSent => 'Markeren als verzonden';

  @override
  String get claimSaved => 'Opgeslagen';

  @override
  String get claimClosedSnack => 'Claim gesloten';

  @override
  String get claimDelete => 'Claim verwijderen';

  @override
  String get claimDeleteConfirm =>
      'Deze claim en de foto’s van het defect verwijderen?';

  @override
  String claimCheckFailed(String text) {
    return 'Niet in orde: $text';
  }

  @override
  String get claimPackTitle => 'Dossier voor de garantieclaim';

  @override
  String get claimPackAction => 'Dossier exporteren';

  @override
  String get claimPackMainWarranty => 'Hoofdgarantie';

  @override
  String get claimPackWarning =>
      'Dit bestand bevat het serienummer, de bon en uw foto’s van het defect. Deel het alleen met de fabrikant of de winkel.';

  @override
  String get claimPackSave => 'Opslaan op apparaat';

  @override
  String get claimLookup => 'Garantie controleren op de site van de fabrikant';

  @override
  String get claimLookupHint => 'Uw serienummer wordt voor u gekopieerd';

  @override
  String get serviceTitle => 'Servicegeschiedenis';

  @override
  String serviceRow(int count) {
    return 'Servicegeschiedenis ($count)';
  }

  @override
  String get serviceEmptyTitle => 'Nog geen reparaties';

  @override
  String get serviceEmptyBody =>
      'Leg een reparatie vast om de datum, de kosten en de factuur bij dit item te bewaren.';

  @override
  String get repairTitle => 'Reparatie';

  @override
  String get repairAdd => 'Reparatie toevoegen';

  @override
  String get repairFieldDate => 'Reparatiedatum';

  @override
  String get repairFieldDescription => 'Wat er is gedaan';

  @override
  String get repairDescriptionHint => 'Bijvoorbeeld: voedingsprint vervangen';

  @override
  String get repairErrDescription => 'Beschrijf wat er is gedaan';

  @override
  String get repairMoreDetails => 'Details toevoegen';

  @override
  String get repairFieldProvider => 'Gerepareerd door';

  @override
  String get repairFieldCost => 'Kosten';

  @override
  String get repairFieldWarrantyEnd => 'Reparatiegarantie tot';

  @override
  String get repairErrWarrantyEnd => 'Mag niet vóór de reparatiedatum liggen';

  @override
  String repairWarrantyUntil(String date) {
    return 'Reparatiegarantie tot $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count van $max';
  }

  @override
  String get repairAddBill => 'Factuur toevoegen';

  @override
  String get repairSaved => 'Reparatie opgeslagen';

  @override
  String get repairDelete => 'Reparatie verwijderen';

  @override
  String get repairDeleteConfirm =>
      'Deze reparatie en de facturen ervan verwijderen?';

  @override
  String get claimRecordRepairTitle => 'Reparatie vastleggen?';

  @override
  String get claimRecordRepairBody =>
      'Bewaar de datum, de kosten en de factuur van deze reparatie bij het item.';

  @override
  String get claimRecordRepairSkip => 'Niet nu';

  @override
  String get notifRepairTitle => 'Reparatiegarantie loopt bijna af';

  @override
  String get notifRepairTitleToday => 'Reparatiegarantie loopt vandaag af';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: de reparatie is gedekt tot $date.';
  }

  @override
  String get repairRemindPro => 'Krijg een herinnering met Premium';

  @override
  String get benefitMaintenance => 'Onbeperkt onderhoudsplannen';

  @override
  String get maintTitle => 'Onderhoud';

  @override
  String maintRow(int count) {
    return 'Onderhoud ($count)';
  }

  @override
  String get maintSuggestRow => 'Bekijk wat regelmatig nodig is';

  @override
  String get maintSuggestHint => 'Suggesties – je kunt ze aanpassen';

  @override
  String get maintAdd => 'Toevoegen';

  @override
  String get maintAddOwn => 'Andere taak toevoegen';

  @override
  String maintAdded(String title) {
    return '$title toegevoegd';
  }

  @override
  String get maintEmptyTitle => 'Geen onderhoud gepland';

  @override
  String get maintEmptyBody =>
      'Voeg een terugkerende taak toe, zoals schoonmaken of controleren.';

  @override
  String get maintRecordDate => 'Datum uitgevoerd';

  @override
  String get maintRecordPlace => 'Uitgevoerd door';

  @override
  String get maintRecordDelete => 'Onderhoudsregistratie verwijderen';

  @override
  String get maintRecordDeleteConfirm =>
      'Deze onderhoudsregistratie verwijderen? Het plan blijft.';

  @override
  String get taskAcFilter => 'Luchtfilter schoonmaken';

  @override
  String get taskAcService => 'Volledige onderhoudsbeurt airco';

  @override
  String get taskWaterFilter => 'Waterfilter vervangen';

  @override
  String get taskWaterTank => 'Waterreservoir schoonmaken';

  @override
  String get taskWasherDrum => 'Trommel schoonmaken';

  @override
  String get taskWasherFilter => 'Afvoerfilter schoonmaken';

  @override
  String get taskFridgeSeal => 'Deurrubber schoonmaken';

  @override
  String get taskFridgeCoil => 'Condensor schoonmaken';

  @override
  String get taskTyres => 'Banden controleren';

  @override
  String get taskVehicleService => 'Periodieke onderhoudsbeurt voertuig';

  @override
  String get taskLaptopVents => 'Ventilatieopeningen schoonmaken';

  @override
  String get calendarAdd => 'Toevoegen aan agenda';

  @override
  String calendarEventTitle(String item) {
    return '$item: garantie eindigt';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => 'Automatische back-up werkt niet';

  @override
  String get notifAutoBackupBodyAction =>
      'Open de app om de back-upmap opnieuw te kiezen of het back-upwachtwoord in te voeren.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'Er kon 3 dagen geen back-up worden opgeslagen. Open de app om de back-upmap te controleren.';

  @override
  String get benefitAutoBackup =>
      'Automatische back-ups, meerdere versies bewaard';

  @override
  String get autoBackupTitle => 'Automatische back-up';

  @override
  String get autoBackupRowOff =>
      'Slaat zelf back-ups op in een map die je kiest';

  @override
  String get autoBackupRowPaused => 'Gepauzeerd';

  @override
  String get autoBackupRowNotWorking => 'Werkt niet';

  @override
  String get autoBackupIntro =>
      'Smart Warranty slaat dagelijks of wekelijks een versleutelde back-up op in een map die je kiest, wanneer je gegevens zijn veranderd. Zonder je wachtwoord kan niemand de bestanden openen.';

  @override
  String get autoBackupPausedTitle =>
      'Gepauzeerd nadat de versleutelingssleutel opnieuw is ingesteld';

  @override
  String get autoBackupPausedBody =>
      'De back-ups die al in de map staan, bevatten je foto’s en bonnen nog. Herstel er eerst een als je ze nodig hebt: nieuwe back-ups verdringen de oude.';

  @override
  String get autoBackupResume => 'Doorgaan met back-ups';

  @override
  String get autoBackupNoPremiumTitle =>
      'Gepauzeerd omdat Premium is afgelopen';

  @override
  String get autoBackupNoPremiumBody =>
      'Je map, je wachtwoord en de opgeslagen back-ups blijven bewaard. Automatische back-ups gaan weer verder zodra je Premium verlengt.';

  @override
  String get autoBackupFolderLostTitle => 'De back-upmap is niet bereikbaar';

  @override
  String get autoBackupFolderLostBody =>
      'De app heeft geen toegang meer tot de map, of de map is verwijderd. Kies opnieuw een map. Je wachtwoord blijft hetzelfde.';

  @override
  String get autoBackupKeyLostTitle => 'Stel het back-upwachtwoord opnieuw in';

  @override
  String get autoBackupKeyLostBody =>
      'Deze telefoon heeft de sleutel van je automatische back-ups niet meer. Stel het wachtwoord opnieuw in om door te gaan.';

  @override
  String get autoBackupFailingBody =>
      'Er kon al een aantal dagen geen back-up worden opgeslagen. Controleer of de map nog bestaat en vrije ruimte heeft, en maak dan nu een back-up.';

  @override
  String get autoBackupRetrying =>
      'De laatste back-up kon niet worden opgeslagen. De app probeert het vanzelf opnieuw.';

  @override
  String get autoBackupOnDeviceTitle =>
      'De back-ups staan op deze telefoon zelf';

  @override
  String get autoBackupOnDeviceBody =>
      'Raakt de telefoon kwijt of gaat hij kapot, dan ben je ze ook kwijt. Kies een map op een geheugenkaart, of een map die een andere app met de cloud synchroniseert, of sla af en toe ergens anders een back-up op.';

  @override
  String autoBackupVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count back-ups in de map',
      one: '1 back-up in de map',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupNow => 'Nu back-up maken';

  @override
  String get autoBackupRunning => 'Back-up wordt gemaakt…';

  @override
  String get autoBackupSaved => 'Back-up opgeslagen';

  @override
  String get autoBackupUpToDate => 'Al bijgewerkt';

  @override
  String get autoBackupBusy =>
      'Er loopt al een andere back-up of herstelactie. Probeer het zo meteen opnieuw.';

  @override
  String get autoBackupFailed => 'De back-up kon niet worden opgeslagen';

  @override
  String get autoBackupOptions => 'Schema en inhoud';

  @override
  String get autoBackupFrequency => 'Hoe vaak';

  @override
  String get autoBackupDaily => 'Dagelijks';

  @override
  String get autoBackupWeekly => 'Wekelijks';

  @override
  String get autoBackupKeep => 'Back-ups om te bewaren';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'Ongeveer $size per back-up × $count';
  }

  @override
  String get autoBackupFolderSection => 'Map en wachtwoord';

  @override
  String get autoBackupFolder => 'Map';

  @override
  String get autoBackupChangeFolderTitle => 'Map wijzigen?';

  @override
  String get autoBackupChangeFolderBody =>
      'De back-ups in de huidige map blijven daar staan. De app slaat een volledige back-up op in de nieuwe map.';

  @override
  String get autoBackupChooseFolder => 'Map kiezen';

  @override
  String get autoBackupCheckPassword => 'Wachtwoord controleren';

  @override
  String get autoBackupCheckRight => 'Het wachtwoord klopt';

  @override
  String get autoBackupCheckWrong => 'Dit is niet het back-upwachtwoord';

  @override
  String get autoBackupChangePassword => 'Wachtwoord wijzigen';

  @override
  String get autoBackupChangePasswordNote =>
      'Het nieuwe wachtwoord geldt voor de back-ups vanaf nu. De back-ups die al in de map staan, open je nog met het oude wachtwoord.';

  @override
  String get autoBackupPasswordChanged => 'Wachtwoord gewijzigd';

  @override
  String get autoBackupOffTitle => 'Automatische back-up uitzetten?';

  @override
  String get autoBackupOffBody =>
      'De opgeslagen back-ups blijven in de map staan. Om het weer aan te zetten, stel je opnieuw een wachtwoord in en kies je een map.';

  @override
  String get autoBackupOffConfirm => 'Uitzetten';

  @override
  String get autoBackupFolderHeading => 'Kies waar de back-ups komen';

  @override
  String get autoBackupFolderHintOwn =>
      'Maak of kies een eigen map, bijvoorbeeld Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'Kies een map op een geheugenkaart, of een map die een andere app met de cloud synchroniseert. Dan ben je veilig als de telefoon kwijtraakt.';

  @override
  String get backupBannerBodyOnDevice =>
      'De automatische back-ups staan op deze telefoon. Sla nog een back-up ergens anders op.';

  @override
  String get autoBackupNoticeBody =>
      'Er worden geen nieuwe back-ups opgeslagen tot je ernaar kijkt.';

  @override
  String get autoBackupInvite => 'Automatische back-up aanzetten';

  @override
  String get diagnosticsAutoBackupError => 'Fout bij automatische back-up';

  @override
  String get ownershipTitle => 'Bezitskosten';

  @override
  String get ownershipLocked => 'Zie met Premium wat je spullen echt kosten';

  @override
  String get ownershipOpen => 'Details bekijken';

  @override
  String get ownershipSpent => 'Totaal uitgegeven';

  @override
  String get ownershipPurchase => 'Aankoop';

  @override
  String ownershipPerYear(String amount) {
    return '$amount per jaar';
  }

  @override
  String get ownershipByYear => 'Uitgaven per jaar';

  @override
  String get ownershipByCategory => 'Uitgaven per categorie';

  @override
  String get ownershipNoDate => 'Zonder datum';

  @override
  String ownershipCovered(String percent) {
    return '$percent van de aankoopwaarde valt nog onder garantie';
  }

  @override
  String get ownershipItems => 'Items op kosten per jaar';

  @override
  String get ownershipEstimate => 'Geschatte huidige waarde';

  @override
  String get ownershipEstimateNote =>
      'Een schatting die de prijs gelijkmatig verlaagt over de levensduur van de categorie. Het is geen taxatie.';

  @override
  String ownershipUndated(String items) {
    return '$items zonder aankoopdatum niet geschat';
  }

  @override
  String get ownershipLifetimes => 'Levensduur van items';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jaar',
      one: '1 jaar',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'Reparaties hebben $percent van de aankoopprijs gekost. Vergelijk met de prijs van een nieuwe.';
  }

  @override
  String get benefitOwnership =>
      'Bezitskosten: reparaties, onderhoud en waarde';
}
