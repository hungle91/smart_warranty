// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeEmpty => 'Ancora nessun oggetto';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get categoriesAndRooms => 'Categorie e stanze';

  @override
  String get categoriesTab => 'Categorie';

  @override
  String get roomsTab => 'Stanze';

  @override
  String get unnamedItem => 'Senza nome';

  @override
  String get uncategorized => 'Senza categoria';

  @override
  String get createNew => 'Crea nuovo';

  @override
  String get searchHint => 'Cerca';

  @override
  String get noResults => 'Nessun risultato';

  @override
  String get actionRename => 'Rinomina';

  @override
  String get actionHide => 'Nascondi';

  @override
  String get actionUnhide => 'Mostra';

  @override
  String get actionDelete => 'Elimina';

  @override
  String get actionCancel => 'Annulla';

  @override
  String get actionSave => 'Salva';

  @override
  String get hiddenBadge => 'Nascosto';

  @override
  String get newCategoryTitle => 'Nuova categoria';

  @override
  String get newRoomTitle => 'Nuova stanza';

  @override
  String get renameTitle => 'Rinomina';

  @override
  String get nameLabel => 'Nome';

  @override
  String get errNameRequired => 'Il nome è obbligatorio';

  @override
  String get errNameTooLong => 'Il nome può avere al massimo 40 caratteri';

  @override
  String get errNameDuplicate => 'Questo nome è già in uso';

  @override
  String get errGeneric => 'Qualcosa è andato storto. Riprova.';

  @override
  String deleteTitle(String name) {
    return 'Eliminare \"$name\"?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oggetti verranno spostati in Senza categoria.',
      one: '1 oggetto verrà spostato in Senza categoria.',
      zero: 'Nessun oggetto interessato.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'TV';

  @override
  String get catMobile => 'Telefono';

  @override
  String get catLaptop => 'Computer';

  @override
  String get catAirConditioner => 'Condizionatore';

  @override
  String get catWashingMachine => 'Lavatrice';

  @override
  String get catRefrigerator => 'Frigorifero';

  @override
  String get catWaterPurifier => 'Depuratore d’acqua';

  @override
  String get catVehicle => 'Veicolo';

  @override
  String get catElectrical => 'Impianto elettrico / inverter';

  @override
  String get catFurniture => 'Mobili';

  @override
  String get catTools => 'Utensili';

  @override
  String get catJewelry => 'Gioielli';

  @override
  String get catOther => 'Altro';

  @override
  String get roomLiving => 'Soggiorno';

  @override
  String get roomBedroom => 'Camera da letto';

  @override
  String get roomKitchen => 'Cucina';

  @override
  String get roomBathroom => 'Bagno';

  @override
  String get roomOffice => 'Studio';

  @override
  String get roomGarage => 'Garage';

  @override
  String get roomBalcony => 'Balcone';

  @override
  String get itemFormNewTitle => 'Aggiungi oggetto';

  @override
  String get itemFormEditTitle => 'Modifica oggetto';

  @override
  String get closeTooltip => 'Chiudi';

  @override
  String get fieldName => 'Nome dell’oggetto';

  @override
  String get requiredMark => 'obbligatorio';

  @override
  String get fieldCategory => 'Categoria';

  @override
  String get fieldRoom => 'Stanza';

  @override
  String get sectionPurchase => 'Acquisto';

  @override
  String get fieldPurchaseDate => 'Data di acquisto';

  @override
  String get fieldPrice => 'Prezzo';

  @override
  String get fieldCurrency => 'Valuta';

  @override
  String get fieldRetailer => 'Negozio';

  @override
  String get sectionWarranty => 'Garanzia';

  @override
  String get modeMonths => 'Mesi';

  @override
  String get modeUntil => 'Data di scadenza';

  @override
  String get fieldMonths => 'Mesi';

  @override
  String get monthsSuffix => 'mesi';

  @override
  String get fieldExpiryDate => 'La garanzia scade il';

  @override
  String warrantyExpires(String date) {
    return 'Scade il: $date';
  }

  @override
  String get sectionProduct => 'Dettagli del prodotto';

  @override
  String get fieldBrand => 'Marca';

  @override
  String get fieldModel => 'Modello';

  @override
  String get fieldSerial => 'Numero di serie';

  @override
  String get fieldBarcode => 'Codice a barre';

  @override
  String get fieldInvoiceNo => 'Numero della fattura';

  @override
  String get fieldNotes => 'Note';

  @override
  String get clearDate => 'Cancella data';

  @override
  String get errItemNameTooLong => 'Il nome può avere al massimo 160 caratteri';

  @override
  String get errPurchaseInFuture => 'La data di acquisto non può essere futura';

  @override
  String get errNeedPurchaseDate =>
      'Serve la data di acquisto per calcolare la scadenza';

  @override
  String get errEndBeforePurchase =>
      'La scadenza non può precedere la data di acquisto';

  @override
  String get errPriceNegative => 'Il prezzo non può essere negativo';

  @override
  String get errPriceInvalid => 'Inserisci un importo valido';

  @override
  String get errMonthsRange => 'Inserisci da 0 a 600 mesi';

  @override
  String errFieldTooLong(int max) {
    return 'Troppo lungo (max $max caratteri)';
  }

  @override
  String get discardTitle => 'Scartare le modifiche?';

  @override
  String get discardKeepEditing => 'Continua a modificare';

  @override
  String get discardConfirm => 'Scarta';

  @override
  String get draftFoundTitle => 'Hai una bozza non salvata';

  @override
  String get draftRestore => 'Ripristina';

  @override
  String get saveErrNotFound => 'Questo oggetto non esiste più.';

  @override
  String get saveErrStale =>
      'Questo oggetto è stato modificato altrove. Torna indietro e aprilo di nuovo.';

  @override
  String get saveErrCrypto =>
      'Impossibile proteggere o leggere i dati cifrati.';

  @override
  String get saveErrStorage => 'Spazio di archiviazione insufficiente.';

  @override
  String get loadErrCrypto =>
      'Impossibile leggere i dati cifrati. Ripristina da un backup.';

  @override
  String get loadErrNotFound => 'Oggetto non trovato.';

  @override
  String get navReminders => 'Promemoria';

  @override
  String get navReports => 'Report';

  @override
  String get emptyHomeTitle => 'Inizia dall’oggetto più costoso';

  @override
  String get emptyHomeBody =>
      'Aggiungi il tuo primo oggetto e Smart Warranty seguirà la garanzia e ti avviserà prima della scadenza.';

  @override
  String get emptyHomeAction => 'Aggiungi oggetto';

  @override
  String get homeGreetingMorning => 'Buongiorno';

  @override
  String get homeGreetingNoon => 'Buon mezzogiorno';

  @override
  String get homeGreetingAfternoon => 'Buon pomeriggio';

  @override
  String get homeGreetingEvening => 'Buonasera';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Aggiungi un oggetto';

  @override
  String get quickAddScanReceipt => 'Scansiona una ricevuta';

  @override
  String get quickAddScanReceiptHint => 'Compila nome, data e prezzo';

  @override
  String get quickAddManual => 'Inserisci manualmente';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scansioni gratuite rimaste questo mese',
      one: '1 scansione gratuita rimasta questo mese',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone =>
      'Nessuna scansione gratuita rimasta questo mese';

  @override
  String quickAddOcrBadge(int count) {
    return 'Ancora $count';
  }

  @override
  String get quickAddManualHint => 'Basta scrivere il nome';

  @override
  String get quickAddPickPhoto => 'Foto';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr =>
      'Il file verrà allegato, non letto automaticamente';

  @override
  String get receiptTip =>
      'Appoggia la ricevuta su una superficie scura, con buona luce';

  @override
  String get cameraPrimerBody =>
      'Consentire l’accesso alla fotocamera per fotografare la ricevuta? La foto resta sul tuo dispositivo.';

  @override
  String get cameraDeniedBody =>
      'L’accesso alla fotocamera non è stato concesso. Puoi comunque scegliere una foto esistente.';

  @override
  String get cameraBlockedBody =>
      'L’accesso alla fotocamera è disattivato. Attivalo nelle impostazioni di sistema oppure scegli una foto esistente.';

  @override
  String get cameraAllow => 'Consenti';

  @override
  String get cameraChoosePhoto => 'Scegli foto';

  @override
  String get openSettings => 'Apri impostazioni';

  @override
  String get actionClose => 'Chiudi';

  @override
  String get fabAddItem => 'Aggiungi oggetto';

  @override
  String itemDeleted(String name) {
    return '$name eliminato';
  }

  @override
  String get actionUndo => 'Annulla';

  @override
  String get actionRestore => 'Ripristina';

  @override
  String get recentlyDeletedTitle => 'Eliminati di recente';

  @override
  String get recentlyDeletedEmpty => 'Niente di eliminato';

  @override
  String get recentlyDeletedNote =>
      'Gli oggetti eliminati vengono conservati per 30 giorni, così puoi ripristinarli.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mancano $count giorni',
      one: 'manca 1 giorno',
    );
    return 'Eliminato il $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '$name ripristinato';
  }

  @override
  String restoreItemSemantics(String name) {
    return 'Ripristina $name';
  }

  @override
  String get actionEdit => 'Modifica';

  @override
  String menuActionsFor(String name) {
    return 'Azioni per $name';
  }

  @override
  String get menuActions => 'Azioni';

  @override
  String get statusActive => 'In garanzia';

  @override
  String get statusExpiringSoon => 'In scadenza';

  @override
  String get statusExpired => 'Scaduta';

  @override
  String get statusNone => 'Nessuna informazione sulla garanzia';

  @override
  String get remainingLastDay => 'Oggi è l’ultimo giorno di garanzia';

  @override
  String get expiredYesterday => 'Scaduta ieri';

  @override
  String get warrantyNoInfo => 'Ancora nessuna informazione sulla garanzia';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi',
      one: '1 mese',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anni',
      one: '1 anno',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return 'Restano $text';
  }

  @override
  String expiredAgo(String text) {
    return 'Scaduta $text fa';
  }

  @override
  String get attachStripLabel => 'Allegati';

  @override
  String get attachAddPhoto => 'Foto';

  @override
  String get attachAddReceipt => 'Ricevuta';

  @override
  String get attachSheetTitle => 'Aggiungi un file';

  @override
  String get attachKindHeading => 'Tipo di file';

  @override
  String get kindPhoto => 'Foto';

  @override
  String get kindReceipt => 'Ricevuta';

  @override
  String get kindWarrantyCard => 'Tessera di garanzia';

  @override
  String get kindManual => 'Manuale';

  @override
  String get kindServiceBill => 'Fattura di assistenza';

  @override
  String get kindOther => 'Altro';

  @override
  String get attachSourceCamera => 'Scatta una foto';

  @override
  String get attachSourceGallery => 'Scegli una foto';

  @override
  String get attachSourcePdf => 'Scegli un PDF';

  @override
  String get attachRemove => 'Rimuovi file';

  @override
  String get attachProcessing => 'Elaborazione del file';

  @override
  String get actionProcessing => 'Elaborazione in corso';

  @override
  String get attachErrStorageFull =>
      'Archiviazione piena. Libera spazio e riprova.';

  @override
  String get attachErrTooLarge =>
      'Questo file è troppo grande (massimo 25 MB).';

  @override
  String get attachErrUnsupported =>
      'Sono supportati solo file JPEG, PNG, WebP e PDF.';

  @override
  String get attachErrCorrupt => 'Impossibile leggere questo file.';

  @override
  String get attachErrNotFound => 'File non trovato.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oggetto salvato, ma $count file non sono stati allegati.',
      one: 'Oggetto salvato, ma 1 file non è stato allegato.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Duplica';

  @override
  String get actionShareInfo => 'Condividi informazioni';

  @override
  String savedNamed(String name) {
    return '$name salvato';
  }

  @override
  String get itemDuplicated => 'Oggetto duplicato';

  @override
  String get openInvoice => 'Apri ricevuta';

  @override
  String get addWarrantyInfo => 'Aggiungi garanzia';

  @override
  String get detailSectionProduct => 'Prodotto';

  @override
  String get serialShow => 'Mostra';

  @override
  String get serialHide => 'Nascondi';

  @override
  String get serialCopy => 'Copia';

  @override
  String get serialCopied => 'Numero di serie copiato';

  @override
  String itemCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Foto e documenti ($count)';
  }

  @override
  String get viewerActionShare => 'Condividi';

  @override
  String get viewerActionChangeKind => 'Cambia tipo';

  @override
  String get viewerChangeKindTitle => 'Cambia tipo di file';

  @override
  String get viewerEncryptedNote =>
      'I file sono cifrati su questo dispositivo. Quando condividi, viene inviata una copia decifrata.';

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
    return 'Pagina $page di $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'Vengono mostrate solo le prime $count pagine';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, file $index di $total';
  }

  @override
  String get homeSearchHint => 'Cerca oggetti, marca, seriale…';

  @override
  String get clearSearch => 'Cancella ricerca';

  @override
  String get filterAll => 'Tutti';

  @override
  String get sortLabel => 'Ordina';

  @override
  String get sortExpiry => 'Prima in scadenza';

  @override
  String get sortName => 'Nome';

  @override
  String get sortPurchaseDate => 'Data di acquisto';

  @override
  String get sortPrice => 'Prezzo';

  @override
  String get noMatchesTitle => 'Nessun oggetto trovato';

  @override
  String get clearFilters => 'Cancella filtri';

  @override
  String get settingsExpiringTitle => 'Soglia per \"In scadenza\"';

  @override
  String get settingsExpiringHint =>
      'Gli oggetti con garanzia in scadenza entro questo numero di giorni risultano in scadenza.';

  @override
  String get attentionTitle => 'Richiede attenzione';

  @override
  String get overviewSubtitle => 'Tutte le tue garanzie in un unico posto';

  @override
  String get ringCaption => 'in garanzia';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent% degli oggetti con data in garanzia, $inWarranty su $tracked: $active ancora a lungo, $soon in scadenza, $expired scadute';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return 'In garanzia: $inWarranty su $tracked con data';
  }

  @override
  String get overviewLegendActive => 'Ancora a lungo';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, tocca per filtrare';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oggetti',
      one: '1 oggetto',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Valore totale degli oggetti acquistati';

  @override
  String get reportsAddPrice =>
      'Aggiungi un prezzo di acquisto per vedere il valore totale';

  @override
  String reportsActive(int count) {
    return '$count in garanzia';
  }

  @override
  String get reportsTimelineTitle =>
      'Garanzie in scadenza nei prossimi 12 mesi';

  @override
  String reportsTimelinePeak(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oggetti',
      one: '1 oggetto',
    );
    return 'Picco: $month, $_temp0';
  }

  @override
  String get reportsTimelineNone =>
      'Nessuna garanzia scade nei prossimi 12 mesi';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'Grafico a barre delle scadenze di garanzia nei prossimi 12 mesi. La tabella sotto elenca tutti i mesi.';

  @override
  String get reportsTableToggle => 'Vedi come tabella';

  @override
  String get reportsTableMonth => 'Mese';

  @override
  String get reportsTableCount => 'Oggetti in scadenza';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count oggetti';
  }

  @override
  String get reportsBreakdownTitle => 'Per stanza';

  @override
  String get benefitBreakdown =>
      'Ripartizione del valore per stanza e categoria';

  @override
  String get reportsBreakdownByCategory => 'Per categoria';

  @override
  String get reportsNoRoom => 'Nessuna stanza';

  @override
  String reportsBreakdownRest(int count) {
    return 'Altre ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return '$items in altre valute non inclusi';
  }

  @override
  String get reportsBreakdownLocked =>
      'Scopri quanto vale ogni stanza con Premium';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'Esporta report PDF per l’assicurazione';

  @override
  String get reportPdfTitle => 'Report delle garanzie per l’assicurazione';

  @override
  String reportPdfGenerated(String date) {
    return 'Generato il $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Proprietario: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Oggetti: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'In garanzia: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Valore totale: $amount';
  }

  @override
  String get reportPdfColumnItem => 'Oggetto';

  @override
  String get reportPdfColumnBrandModel => 'Marca / modello';

  @override
  String get reportPdfColumnSerial => 'Seriale';

  @override
  String get reportPdfColumnPurchased => 'Acquisto';

  @override
  String get reportPdfColumnPrice => 'Prezzo';

  @override
  String get reportPdfColumnStatus => 'Garanzia';

  @override
  String get reportPdfAppendix => 'Appendice: ricevute';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Ricevuta: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return '$count immagini non hanno potuto essere incluse in questo report';
  }

  @override
  String get reportPdfFooter => 'Prezzi come registrati dal proprietario';

  @override
  String reportPdfPage(String page, String total) {
    return 'Pagina $page / $total';
  }

  @override
  String get reportExportTitle => 'Report PDF per l’assicurazione';

  @override
  String get reportScopeTitle => 'Cosa includere';

  @override
  String get reportScopeStatus => 'Stato';

  @override
  String get reportScopePick => 'Scegli…';

  @override
  String get reportOptPhotos => 'Includi le foto degli oggetti';

  @override
  String get reportOptReceipts => 'Includi le ricevute nell’appendice';

  @override
  String get reportOptMask => 'Nascondi i numeri di serie';

  @override
  String get reportOptMaskHint =>
      'Vengono mostrati solo gli ultimi 4 caratteri';

  @override
  String get reportOptOwner => 'Nome del proprietario (facoltativo)';

  @override
  String get reportPreviewTitle => 'Anteprima della pagina 1';

  @override
  String get reportPreviewEmpty => 'Nessun oggetto in questo ambito';

  @override
  String get reportPreviewFailed => 'Impossibile mostrare l’anteprima';

  @override
  String get reportExportAction => 'Esporta e condividi';

  @override
  String reportGenerating(int done, int total) {
    return 'Creazione del PDF… $done/$total oggetti';
  }

  @override
  String get reportFontJapanese => 'giapponese';

  @override
  String get reportFontKorean => 'coreano';

  @override
  String get reportFontChineseSimplified => 'cinese semplificato';

  @override
  String get reportFontChineseTraditional => 'cinese tradizionale';

  @override
  String get reportFontNeededTitle => 'Scaricare un font?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'Questo report richiede il font $fonts ($size) per mostrare il testo. Viene scaricato una sola volta e conservato su questo dispositivo.';
  }

  @override
  String get reportFontDownload => 'Scarica';

  @override
  String reportFontDownloading(int percent) {
    return 'Download del font… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'Font non scaricato';

  @override
  String get reportFontFailedBody =>
      'Puoi esportare ora, ma alcuni caratteri potrebbero apparire come riquadri.';

  @override
  String get reportFontExportAnyway => 'Esporta comunque';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'Il font $fonts ($size) verrà scaricato quando esporti.';
  }

  @override
  String reportSkippedSnack(int count) {
    return '$count immagini non hanno potuto essere incluse nel report';
  }

  @override
  String get reportExportFailed => 'Impossibile creare il PDF';

  @override
  String get notifChannelWarranty => 'Promemoria di garanzia';

  @override
  String get notifChannelMaintenance => 'Manutenzione';

  @override
  String get notifChannelCustom => 'Promemoria personalizzati';

  @override
  String get notifTitleLastDay => 'Oggi è l’ultimo giorno di garanzia';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Mancano $days giorni alla fine della garanzia',
      one: 'Manca 1 giorno alla fine della garanzia',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'Garanzia in scadenza';

  @override
  String notifBodyLastDay(String item) {
    return '$item: controllalo oggi';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: controllalo e fai valere la garanzia, se serve';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: la garanzia termina il $date (mancano $days giorni). Vuoi controllarlo prima?';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count garanzie in scadenza';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: oggi';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: mancano $days giorni';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'Una garanzia sta per scadere. Apri l’app per vederla.';

  @override
  String get notifGroupHiddenBody => 'Apri l’app per vedere.';

  @override
  String get notifActionView => 'Vedi';

  @override
  String get notifActionSnoozeSevenDays => 'Posticipa di 7 giorni';

  @override
  String get notifActionSnoozeToLastDay => 'Posticipa all’ultimo giorno';

  @override
  String get notifActionDone => 'Fatto';

  @override
  String get notifActionMute => 'Non ricordarmelo più';

  @override
  String remSegUpcoming(int count) {
    return 'In arrivo ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'In ritardo ($count)';
  }

  @override
  String get remSegDone => 'Completati';

  @override
  String get remGroupToday => 'Oggi';

  @override
  String get remGroupThisWeek => 'Questa settimana';

  @override
  String get remGroupThisMonth => 'Questo mese';

  @override
  String get remGroupLater => 'Più avanti';

  @override
  String remNextDates(String dates) {
    return 'Promemoria successivi: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'Scadenza: $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Prossimo promemoria: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Promemoria inviato: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Segnato come fatto ($milestone)';
  }

  @override
  String get remActionDone => 'Fatto';

  @override
  String get remDoneSnack => 'Segnato come completato';

  @override
  String get remSnoozedSevenDays => 'Posticipato di 7 giorni';

  @override
  String get remSnoozedToLastDay => 'Posticipato all’ultimo giorno';

  @override
  String get remEmptyUpcoming => 'Nessun promemoria in arrivo';

  @override
  String get remEmptyUpcomingBody =>
      'Qui compaiono i promemoria di garanzia e personalizzati.';

  @override
  String get remEmptyOverdue => 'Nessun promemoria scaduto';

  @override
  String get remEmptyOverdueBody =>
      'Qui compaiono i promemoria scaduti non completati.';

  @override
  String get remEmptyDone => 'Nessun promemoria completato';

  @override
  String get remEmptyDoneBody =>
      'Qui compaiono i promemoria segnati come fatti.';

  @override
  String remBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count promemoria richiedono attenzione',
      one: '1 promemoria richiede attenzione',
    );
    return '$_temp0';
  }

  @override
  String get setRemSection => 'Promemoria';

  @override
  String get setRemEnabled => 'Promemoria di garanzia';

  @override
  String get setRemOffsets => 'Giorni di promemoria predefiniti';

  @override
  String get setRemTime => 'Orario del promemoria';

  @override
  String remOffsetsValue(String days) {
    return '$days giorni prima';
  }

  @override
  String get remOffsetsSheetHint =>
      'Scegli quando ricevere il promemoria prima della fine della garanzia.';

  @override
  String get remOffsetOnDay => 'Nell’ultimo giorno';

  @override
  String get remOffsetsUseDefault => 'Usa predefinito';

  @override
  String get remOffsetsNeedOne => 'Scegline almeno uno';

  @override
  String get formRemSection => 'Promemoria';

  @override
  String get formRemSwitch => 'Ricordami questa garanzia';

  @override
  String formRemOffsets(String value) {
    return 'Ricordamelo prima: $value giorni';
  }

  @override
  String detailRemRow(int count) {
    return 'Promemoria ($count in arrivo)';
  }

  @override
  String get detailRemOff => 'Promemoria di garanzia: disattivati';

  @override
  String get remBannerOff => 'Le notifiche sono disattivate';

  @override
  String get remBannerEnable => 'Attiva';

  @override
  String get primerTitle => 'Ricevi un avviso in tempo';

  @override
  String get primerBody =>
      'Smart Warranty può inviarti una notifica prima che una garanzia termini. I promemoria restano su questo dispositivo.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty può inviarti una notifica quando un promemoria è in scadenza. I promemoria restano su questo dispositivo.';

  @override
  String get primerAllow => 'Consenti';

  @override
  String get primerLater => 'Non ora';

  @override
  String get notifHiddenCustomBody =>
      'Hai un promemoria. Apri l’app per vederlo.';

  @override
  String get remAdd => 'Aggiungi promemoria';

  @override
  String get remDeletedSnack => 'Promemoria eliminato';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return 'Si ripete ogni $_temp0';
  }

  @override
  String get remFormNewTitle => 'Nuovo promemoria';

  @override
  String get remFormEditTitle => 'Modifica promemoria';

  @override
  String get remFieldItem => 'Oggetto';

  @override
  String get remFieldTitle => 'Titolo';

  @override
  String get remFieldDate => 'Data';

  @override
  String get remFieldTime => 'Ora';

  @override
  String get remFieldRepeat => 'Ripeti';

  @override
  String get remRepeatNone => 'Non si ripete';

  @override
  String get remRepeatEveryN => 'Intervallo in giorni';

  @override
  String get remRepeatDaysField => 'Giorni tra i promemoria';

  @override
  String get remErrItem => 'Scegli un oggetto';

  @override
  String get remNoItemsTitle => 'Aggiungi prima un oggetto';

  @override
  String get remNoItemsBody =>
      'Un promemoria appartiene a un oggetto. Aggiungine uno, poi imposta il promemoria.';

  @override
  String get remErrTitle => 'Inserisci un titolo';

  @override
  String get remErrTitleLong => 'Usa al massimo 80 caratteri';

  @override
  String get remErrDate => 'Scegli una data';

  @override
  String get remErrPast => 'Scegli oggi o una data successiva';

  @override
  String get remErrRepeat => 'Usa un numero da 1 a 365';

  @override
  String get scanReviewTitle => 'Controlla i dettagli';

  @override
  String get scanDiscardTitle => 'Scartare i dati scansionati?';

  @override
  String get scanReading => 'Lettura della ricevuta…';

  @override
  String scanFoundCount(int count) {
    return 'Trovati $count dettagli';
  }

  @override
  String get scanFromReceipt => 'Dalla ricevuta';

  @override
  String get scanTapToEnter => '—  (tocca per inserire)';

  @override
  String scanReceiptSays(String value) {
    return 'Sulla ricevuta: $value';
  }

  @override
  String get scanUseValue => 'Usa';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'L’ultima volta hai inserito $duration per $name';
  }

  @override
  String get scanNothingRead =>
      'Impossibile leggere del testo sulla ricevuta. Puoi comunque inserirlo a mano – la foto è allegata.';

  @override
  String get scanRetake => 'Rifai la foto';

  @override
  String get scanMoreDetails => 'Altri dettagli';

  @override
  String get scanZoomReceipt => 'Ingrandisci la foto della ricevuta';

  @override
  String get quickAddScanCode => 'Scansiona un codice';

  @override
  String get codeScanTitle => 'Scansiona un codice';

  @override
  String get codeScanHint => 'Inquadra un codice a barre o un codice QR';

  @override
  String get codeManual => 'Inserisci il codice manualmente';

  @override
  String get codeManualLabel => 'Codice';

  @override
  String get codeFlashTooltip => 'Flash';

  @override
  String get codeCameraError =>
      'Impossibile avviare la fotocamera. Puoi comunque inserire il codice a mano.';

  @override
  String codeMatchTitle(String name) {
    return 'Hai già salvato $name';
  }

  @override
  String get codeUseAsSerial => 'Usare come numero di serie?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'Il codice sembra un numero di serie: $serial';
  }

  @override
  String get codeNotSerial => 'No';

  @override
  String get codePrimerBody =>
      'Consentire l’accesso alla fotocamera per scansionare i codici? Nulla lascia il tuo dispositivo.';

  @override
  String get codeDeniedBody =>
      'L’accesso alla fotocamera non è stato concesso, quindi non è possibile scansionare i codici.';

  @override
  String get codeBlockedBody =>
      'L’accesso alla fotocamera è disattivato. Attivalo nelle impostazioni di sistema per scansionare i codici.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'Protezione completa per i tuoi beni di casa';

  @override
  String get benefitItems => 'Oggetti illimitati';

  @override
  String get benefitPdf => 'Report PDF per l’assicurazione';

  @override
  String get benefitBackup => 'Backup con foto e ricevute';

  @override
  String get benefitAppLock => 'Blocco dell’app';

  @override
  String get benefitOcr => 'Scansione illimitata delle ricevute';

  @override
  String get benefitAttachments => 'File illimitati per oggetto';

  @override
  String get benefitCsv => 'Esportazione CSV';

  @override
  String get planYearly => 'Piano annuale';

  @override
  String get planMonthly => 'Piano mensile';

  @override
  String get planLifetime => 'A vita';

  @override
  String pricePerYear(String price) {
    return '$price/anno';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/mese';
  }

  @override
  String paywallSave(int percent) {
    return 'Risparmia il $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return 'Prova gratuita di $days giorni';
  }

  @override
  String get paywallTrialGeneric => 'Prova gratuita';

  @override
  String paywallCtaTrialDays(int days) {
    return 'Prova gratis per $days giorni';
  }

  @override
  String get paywallCtaTrial => 'Prova gratis';

  @override
  String get paywallCtaBuy => 'Acquista';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'Dopo $days giorni di prova, si rinnova automaticamente a $price fino alla disdetta. Annulla in qualsiasi momento su Google Play.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'Dopo la prova gratuita, si rinnova automaticamente a $price fino alla disdetta. Annulla in qualsiasi momento su Google Play.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. Si rinnova automaticamente fino alla disdetta. Annulla in qualsiasi momento su Google Play.';
  }

  @override
  String get paywallLifetimeTerms =>
      'Pagamento unico, nessun rinnovo automatico.';

  @override
  String get paywallClose => 'Chiudi';

  @override
  String get paywallRestore => 'Ripristina acquisti';

  @override
  String get paywallTerms => 'Termini';

  @override
  String get paywallPrivacy => 'Privacy';

  @override
  String get paywallOfferingError => 'Impossibile caricare i piani.';

  @override
  String get paywallBuying => 'Elaborazione dell’acquisto';

  @override
  String get paywallPending =>
      'Il tuo acquisto è in sospeso. Premium si attiverà al suo completamento.';

  @override
  String get paywallFailed =>
      'L’acquisto non è andato a buon fine. Riprova più tardi.';

  @override
  String get paywallWelcomeTitle => 'Benvenuto in Premium';

  @override
  String get paywallContinue => 'Continua';

  @override
  String get restoreDone => 'Premium ripristinato.';

  @override
  String get restoreNone => 'Nessun acquisto da ripristinare.';

  @override
  String get restoreFailed =>
      'Il ripristino non è riuscito. I tuoi dati non sono stati modificati.';

  @override
  String get purchaseRestoreFailed =>
      'Impossibile ripristinare gli acquisti. Controlla la connessione e riprova.';

  @override
  String get restoreBackupAction => 'Ripristina un backup';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Scopri Premium';

  @override
  String itemsLimitTitle(int limit) {
    return 'Hai usato $limit/$limit oggetti gratuiti';
  }

  @override
  String get itemsLimitBody =>
      'Passa a Premium per aggiungere tutti gli oggetti che vuoi. Quelli che hai restano invariati.';

  @override
  String get settingsSecuritySection => 'Sicurezza';

  @override
  String get lockSettingTitle => 'Blocco dell’app';

  @override
  String get lockAutoLockTitle => 'Blocca dopo';

  @override
  String get lockTimeoutImmediate => 'Subito';

  @override
  String get lockTimeout1m => '1 minuto';

  @override
  String get lockTimeout5m => '5 minuti';

  @override
  String get lockScreenTitle => 'Smart Warranty è bloccata';

  @override
  String get lockScreenBody =>
      'Usa l’impronta, il volto o il blocco schermo per aprire. Il contenuto è nascosto nella schermata delle app recenti.';

  @override
  String get lockUnlock => 'Sblocca';

  @override
  String get lockAuthReasonUnlock => 'Sblocca Smart Warranty';

  @override
  String get lockAuthReasonEnable => 'Conferma per attivare il blocco dell’app';

  @override
  String get lockAuthReasonDisable =>
      'Conferma per disattivare il blocco dell’app';

  @override
  String get lockEnableTitle => 'Attiva il blocco dell’app';

  @override
  String get lockEnableBody =>
      'Con il blocco dell’app attivo, le notifiche non mostreranno i nomi degli oggetti. Il blocco impedisce solo ad altre persone di aprire l’app; non aggiunge cifratura.';

  @override
  String get lockEnableConfirm => 'Attiva';

  @override
  String get lockNoScreenLockTitle => 'Imposta prima un blocco schermo';

  @override
  String get lockNoScreenLockBody =>
      'Il blocco dell’app usa il blocco schermo del telefono. Impostane uno nelle impostazioni di sistema, poi riprova.';

  @override
  String get lockOpenSecuritySettings => 'Apri impostazioni di sicurezza';

  @override
  String get lockTurnedOffTitle => 'Blocco dell’app disattivato';

  @override
  String get lockTurnedOffBody =>
      'Il telefono non ha più un blocco schermo, quindi il blocco dell’app è stato disattivato. Imposta un blocco schermo, poi riattivalo nelle Impostazioni.';

  @override
  String get settingsUpgradeShort => 'Aggiorna';

  @override
  String get settingsManageShort => 'Gestisci';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '$used/$limit oggetti gratuiti usati';
  }

  @override
  String get backupLastToday => 'Oggi';

  @override
  String backupLastDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni fa',
      one: '1 giorno fa',
    );
    return '$_temp0';
  }

  @override
  String get backupLastNever => 'Mai';

  @override
  String get settingsPremiumActive => 'Premium è attivo';

  @override
  String get settingsPremiumLifetime => 'A vita';

  @override
  String settingsPremiumUntil(String date) {
    return 'Valido fino al $date';
  }

  @override
  String get settingsAppearanceSection => 'Aspetto';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get settingsComfortTitle => 'Visualizzazione comfort';

  @override
  String get settingsComfortHint =>
      'Testo e pulsanti più grandi, etichette sotto le icone, schede più semplici.';

  @override
  String get settingsDynamicColorTitle => 'Colore dinamico';

  @override
  String get settingsDynamicColorHint =>
      'Usa il colore di accento del sistema. Richiede Android 12 o successivo. I colori di stato della garanzia restano invariati.';

  @override
  String get comfortPreviewItemName => 'Lavatrice';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Lavanderia';

  @override
  String get onboardingSkip => 'Salta';

  @override
  String get onboardingContinue => 'Continua';

  @override
  String get onboardingStart => 'Inizia';

  @override
  String get onboardingStep1Title => 'Tutte le tue ricevute in un unico posto';

  @override
  String get onboardingStep1Body =>
      'Fotografa ricevute e tessere di garanzia e ritrovale in 2 secondi';

  @override
  String get onboardingStep2Title => 'Non perdere mai una scadenza di garanzia';

  @override
  String get onboardingStep2Body =>
      'Promemoria 30 giorni e 7 giorni prima, e il giorno della scadenza';

  @override
  String get onboardingStep3Title => 'Privato sul tuo telefono';

  @override
  String get onboardingStep3Body =>
      'Nessun account necessario. Ricevute, numeri di serie e note sono cifrati e restano solo su questo telefono';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Passo $current di $total';
  }

  @override
  String get quickSetupTitle => 'Configurazione rapida';

  @override
  String get quickSetupSubtitle =>
      'Scegli una valuta e uno stile di visualizzazione.';

  @override
  String get quickSetupCurrencyHint =>
      'Usata per i nuovi oggetti e i totali. Scelta in base alla tua lingua.';

  @override
  String get onboardingStep1Note =>
      'Nessun account necessario · i dati restano sul tuo telefono';

  @override
  String get onboardingStep2Note =>
      'Puoi cambiare gli avvisi quando vuoi in Impostazioni';

  @override
  String get onboardingStep3Note => 'Blocca l’app con impronta o volto';

  @override
  String get quickSetupBadge => 'Ultimo passo';

  @override
  String get quickSetupNote => 'Puoi cambiarlo più tardi in Impostazioni';

  @override
  String get quickSetupPreview => 'Anteprima';

  @override
  String get settingsCurrencyTitle => 'Valuta';

  @override
  String get currencyPickerTitle => 'Scegli la valuta';

  @override
  String get currencySearchHint => 'Cerca per codice valuta';

  @override
  String get settingsBackupSection => 'Backup e trasferimento';

  @override
  String get settingsOrganizeSection => 'Organizza';

  @override
  String get settingsBackupSub => 'Salva i tuoi oggetti in un file';

  @override
  String get settingsRestoreSub => 'Ripristina gli oggetti da un backup';

  @override
  String get settingsImportSub => 'Aggiungi oggetti da un foglio di calcolo';

  @override
  String get settingsExportSub =>
      'Salva l’elenco degli oggetti come foglio di calcolo';

  @override
  String get backupTitle => 'Backup';

  @override
  String get restoreTitle => 'Ripristina';

  @override
  String get backupStepContent => 'Contenuto';

  @override
  String get backupStepPassword => 'Password';

  @override
  String get backupStepSave => 'Salva';

  @override
  String backupFreeWarning(int files) {
    return 'Questo backup non includerà $files foto e ricevute. Le ricevute sono la tua prova quando fai valere una garanzia. Premium esegue il backup di tutto.';
  }

  @override
  String get backupThumbsOnly => 'Tieni solo le miniature';

  @override
  String get backupTooLarge =>
      'Questo backup supera 2 GB. Conserva solo le miniature per ridurlo.';

  @override
  String get backupTooLargeThumbs =>
      'Questo backup supera ancora i 2 GB perché ricevute e documenti restano originali.';

  @override
  String get backupContinue => 'Continua';

  @override
  String get backupPasswordLabel => 'Password';

  @override
  String get backupPasswordConfirm => 'Conferma password';

  @override
  String get backupPasswordShow => 'Mostra password';

  @override
  String get backupPasswordHide => 'Nascondi password';

  @override
  String get backupPasswordHelp => 'Almeno 8 caratteri';

  @override
  String get backupPasswordTooShort => 'Usa almeno 8 caratteri';

  @override
  String get backupPasswordMismatch => 'Le password non corrispondono';

  @override
  String get backupStrengthWeak => 'Debole';

  @override
  String get backupStrengthFair => 'Discreta';

  @override
  String get backupStrengthStrong => 'Forte';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty non può recuperare questa password. Conservala in un luogo sicuro.';

  @override
  String get backupPasswordSaved =>
      'Ho conservato la password in un posto sicuro';

  @override
  String get backupNotEstimated => 'Non stimato';

  @override
  String get backupMissingLength =>
      'Inserisci una password di almeno 8 caratteri.';

  @override
  String get backupMissingConfirm => 'Inserisci di nuovo la stessa password.';

  @override
  String get backupMissingTick =>
      'Spunta la casella dopo aver conservato la password.';

  @override
  String get backupSaving => 'Creazione del backup…';

  @override
  String backupProgress(int done, int total) {
    return '$done di $total';
  }

  @override
  String get backupPicking => 'Scegli dove salvare il file';

  @override
  String get backupNotSavedTitle => 'Non ancora salvato';

  @override
  String get backupNotSavedBody =>
      'Il backup è pronto, ma non hai ancora scelto dove salvarlo.';

  @override
  String get backupChooseLocation => 'Scegli posizione';

  @override
  String get backupLeave => 'Esci';

  @override
  String backupDoneTitle(int items) {
    return 'Backup di $items oggetti completato';
  }

  @override
  String get backupDoneTip =>
      'Conserva il file in un posto diverso da questo telefono, come Google Drive o un computer. Se perdi il telefono, potrai comunque ripristinare.';

  @override
  String backupDoneSkippedFields(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile leggere $count campi, lasciati vuoti',
      one: 'Impossibile leggere 1 campo, lasciato vuoto',
    );
    return '$_temp0';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile leggere $count file, non sono nel backup',
      one: 'Impossibile leggere 1 file, non è nel backup',
    );
    return '$_temp0';
  }

  @override
  String get backupDone => 'Fine';

  @override
  String get backupFailedStorage =>
      'Spazio libero insufficiente per il backup.';

  @override
  String get backupFailedGeneric => 'Impossibile creare il backup.';

  @override
  String get backupTryAgain => 'Riprova';

  @override
  String get backupStopTitle => 'Interrompere il backup?';

  @override
  String get backupStopBody => 'Il file incompleto verrà eliminato.';

  @override
  String get backupStopConfirm => 'Interrompi';

  @override
  String get backupKeepGoing => 'Continua';

  @override
  String get backupContentHeading => 'Cosa verrà salvato?';

  @override
  String get backupStatItems => 'oggetti';

  @override
  String get backupStatFiles => 'foto e documenti';

  @override
  String backupLastAt(String when) {
    return 'Ultimo backup: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'File più piccolo, circa $size. Le ricevute restano complete.';
  }

  @override
  String get backupEncryptedNote =>
      'Il file di backup è cifrato con la password che imposterai al passaggio successivo.';

  @override
  String get backupPasswordHeading => 'Imposta una password per il backup';

  @override
  String get backupBack => 'Indietro';

  @override
  String get backupDoneBody =>
      'Foto e ricevute sono nel file, cifrate con la tua password.';

  @override
  String get backupDoneBodyNoFiles =>
      'Foto e ricevute non sono in questo file. È cifrato con la tua password.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items oggetti · $files file · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items oggetti · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Scegli il file di backup (.swbackup) che vuoi ripristinare.';

  @override
  String get restoreChooseFile => 'Scegli file';

  @override
  String restorePasswordPrompt(String name) {
    return 'Inserisci la password per $name';
  }

  @override
  String get restoreOpen => 'Apri';

  @override
  String get restoreWrongPassword => 'Password errata';

  @override
  String get restoreErrCorrupted =>
      'Il file di backup è danneggiato o incompleto. Nulla è stato modificato su questo telefono.';

  @override
  String get restoreErrNotBackup => 'Questo non è un backup di Smart Warranty.';

  @override
  String get restoreErrNewer =>
      'Questo backup è stato creato da una versione più recente dell’app. Aggiorna l’app e riprova.';

  @override
  String get restoreNoFiles => 'Questo backup non contiene foto né ricevute.';

  @override
  String get restoreThumbsOnly =>
      'Alcune foto in questo backup sono solo miniature.';

  @override
  String get restoreUpdateExisting =>
      'Aggiorna gli oggetti che ho già se il backup è più recente';

  @override
  String get restoreAction => 'Ripristina';

  @override
  String get restoring => 'Ripristino in corso…';

  @override
  String get restoreKeepOpenNote =>
      'Tieni l’app aperta finché il ripristino non è completato.';

  @override
  String restoreDoneTitle(int added) {
    return '$added oggetti ripristinati';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '$count oggetti già presenti sono stati ignorati';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '$count oggetti sono stati aggiornati';
  }

  @override
  String restoreDoneFiles(int count) {
    return '$count file non hanno potuto essere ripristinati';
  }

  @override
  String restoreDamaged(int count) {
    return '$count record danneggiati non possono essere ripristinati';
  }

  @override
  String get restoreFailedStorage =>
      'Spazio libero insufficiente per il ripristino. Libera spazio su questo telefono, poi riprova. I tuoi dati non sono stati modificati.';

  @override
  String get restoreRetryNote =>
      'L’ultimo ripristino non è stato completato. I tuoi dati non sono stati modificati. Inserisci la password per riprovare.';

  @override
  String get restoreChooseOther => 'Scegli un altro file';

  @override
  String get backupBannerTitle => 'Fai il backup dei tuoi oggetti';

  @override
  String get backupBannerBody =>
      'Sono passati più di 30 giorni. Salva un backup, così se perdi il telefono non perdi anche le ricevute.';

  @override
  String get backupBannerAction => 'Esegui backup';

  @override
  String get backupBannerDismiss => 'Ignora';

  @override
  String get csvImportTitle => 'Importa CSV';

  @override
  String get csvExportTitle => 'Esporta CSV';

  @override
  String get csvPickPrompt =>
      'Scegli un file CSV. Le colonne vengono abbinate automaticamente e potrai modificarle nel passaggio successivo.';

  @override
  String get csvPickAction => 'Scegli file';

  @override
  String get csvErrTooLarge => 'Il file supera 5 MB.';

  @override
  String get csvErrUnreadable => 'Impossibile leggere il file.';

  @override
  String get csvErrEmpty => 'Il file non contiene righe di dati.';

  @override
  String csvFileSummary(int rows, int columns) {
    String _temp0 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows righe',
      one: '1 riga',
    );
    String _temp1 = intl.Intl.pluralLogic(
      columns,
      locale: localeName,
      other: '$columns colonne',
      one: '1 colonna',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get csvAutoDetected => 'rilevato automaticamente';

  @override
  String get csvMapTitle => 'Abbina le colonne ai campi di Smart Warranty';

  @override
  String get csvMapSkip => 'Salta';

  @override
  String get csvMapUnrecognized => 'Non riconosciuta';

  @override
  String get csvMapFileColumn => 'Colonna nel file';

  @override
  String get csvMapNameRequired => 'Abbina una colonna a Nome per continuare';

  @override
  String get csvPreviewTitle => 'Anteprima della prima riga';

  @override
  String csvPreviewRow(int row) {
    return 'Riga $row';
  }

  @override
  String csvImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importa $count righe',
      one: 'Importa 1 riga',
    );
    return '$_temp0';
  }

  @override
  String get csvImportFailed =>
      'Impossibile importare. Non è stato aggiunto nulla.';

  @override
  String csvOverLimitTitle(int count) {
    return 'Altri $count oggetti richiedono Premium';
  }

  @override
  String get csvOverLimitBody =>
      'Il piano gratuito contiene 25 oggetti. Passa a Premium per aggiungere gli altri.';

  @override
  String get csvViewErrors => 'Vedi righe con errori';

  @override
  String get csvErrorsTitle => 'Righe con errori';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Riga $row: $reasons';
  }

  @override
  String get csvShareErrors => 'Condividi';

  @override
  String get csvDone => 'Fine';

  @override
  String get csvRowDateInvalid => 'La data non è valida';

  @override
  String get csvRowPriceUnreadable => 'Impossibile leggere il prezzo';

  @override
  String get csvRowMonthsUnreadable => 'Impossibile leggere i mesi di garanzia';

  @override
  String get csvRowCategoryTooLong => 'Il nome della categoria è troppo lungo';

  @override
  String get csvRowRoomTooLong => 'Il nome della stanza è troppo lungo';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'Nome';

  @override
  String get csvFieldCategory => 'Categoria';

  @override
  String get csvFieldRoom => 'Stanza';

  @override
  String get csvFieldBrand => 'Marca';

  @override
  String get csvFieldModel => 'Modello';

  @override
  String get csvFieldSerial => 'Numero di serie';

  @override
  String get csvFieldBarcode => 'Codice a barre';

  @override
  String get csvFieldPurchaseDate => 'Data di acquisto';

  @override
  String get csvFieldPrice => 'Prezzo';

  @override
  String get csvFieldCurrency => 'Valuta';

  @override
  String get csvFieldRetailer => 'Negozio';

  @override
  String get csvFieldInvoiceNo => 'Numero della fattura';

  @override
  String get csvFieldWarrantyMonths => 'Mesi di garanzia';

  @override
  String get csvFieldWarrantyEnd => 'Fine garanzia';

  @override
  String get csvFieldStatus => 'Stato';

  @override
  String get csvFieldNotes => 'Note';

  @override
  String get csvExportDelimiter => 'Separatore';

  @override
  String get csvDelimComma => 'Virgola ( , )';

  @override
  String get csvDelimSemicolon => 'Punto e virgola ( ; )';

  @override
  String get csvExportHint =>
      'Usa il punto e virgola se il foglio di calcolo apre tutto in un’unica colonna.';

  @override
  String get csvExportAction => 'Esporta';

  @override
  String get csvExportFailed => 'Impossibile esportare il file.';

  @override
  String get settingsVersionTitle => 'Versione';

  @override
  String get diagnosticsTitle => 'Diagnostica';

  @override
  String get diagnosticsScheduled => 'Promemoria pianificati';

  @override
  String get diagnosticsSchedulerError =>
      'Ultimo errore dell’utilità di pianificazione';

  @override
  String get diagnosticsAppError => 'Ultimo errore dell’app';

  @override
  String get diagnosticsNone => 'Nessuno';

  @override
  String get diagnosticsDataSize => 'Dimensione dei dati';

  @override
  String get galleryTitle => 'Galleria del design';

  @override
  String get galleryItemFridge => 'Frigorifero';

  @override
  String get galleryItemWasher => 'Lavatrice';

  @override
  String get galleryItemMicrowave => 'Forno a microonde';

  @override
  String get galleryItemFan => 'Ventilatore a piantana';

  @override
  String get galleryRoom => 'Cucina';

  @override
  String get galleryPaywallTitle => 'Limite di 25 oggetti';

  @override
  String get galleryPaywallBody =>
      'Passa a Premium per aggiungerne quanti vuoi.';

  @override
  String get galleryButtonSave => 'Salva';

  @override
  String get galleryButtonTonal => 'Tonale';

  @override
  String get galleryButtonCancel => 'Annulla';

  @override
  String get galleryButtonText => 'Testo';

  @override
  String get galleryEmptyTitle => 'Ancora nessun oggetto';

  @override
  String get galleryEmptyBody =>
      'Aggiungi il tuo primo oggetto per seguirne la garanzia.';

  @override
  String get galleryEmptyAction => 'Aggiungi oggetto';

  @override
  String get settingsSupportSection => 'Assistenza';

  @override
  String get feedbackTitle => 'Invia feedback';

  @override
  String get feedbackSubtitle =>
      'Scrivici un’email con i dati del tuo dispositivo';

  @override
  String get feedbackPreviewTitle => 'Anteprima della tua email';

  @override
  String get feedbackPreviewNote =>
      'La tua email includerà solo queste informazioni. I tuoi oggetti non vengono mai inclusi.';

  @override
  String feedbackDevice(String value) {
    return 'Dispositivo: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'Versione dell’app: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'Lingua: $value';
  }

  @override
  String get feedbackSend => 'Invia';

  @override
  String get feedbackSubject => 'Feedback su Smart Warranty';

  @override
  String feedbackNoMail(String email) {
    return 'Nessuna app di posta trovata. Indirizzo copiato: $email';
  }

  @override
  String get rateTitle => 'Valuta l’app';

  @override
  String get shareTitle => 'Consiglia a un amico';

  @override
  String shareText(String url) {
    return 'Tengo le mie garanzie in Smart Warranty. È privata e funziona offline: $url';
  }

  @override
  String get settingsLegalSection => 'Note legali';

  @override
  String get privacyPolicyTitle => 'Informativa sulla privacy';

  @override
  String get termsTitle => 'Termini di servizio';

  @override
  String get licensesTitle => 'Licenze open source';

  @override
  String get settingsDangerSection => 'Zona pericolosa';

  @override
  String get wipeTitle => 'Elimina tutti i dati';

  @override
  String get wipeSubtitle =>
      'Cancella ogni oggetto, file e impostazione su questo dispositivo';

  @override
  String get wipeDialogTitle => 'Eliminare tutti i dati?';

  @override
  String get wipeDialogBody =>
      'Ogni oggetto, foto, documento, promemoria e impostazione su questo dispositivo verrà cancellato e non potrà essere recuperato. I file di backup (.swbackup) e CSV già esportati restano dove li hai salvati. Il tuo piano Premium appartiene al tuo account Google Play e non viene toccato.';

  @override
  String get wipeConfirmWord => 'ELIMINA';

  @override
  String wipeTypePrompt(String word) {
    return 'Scrivi $word per confermare';
  }

  @override
  String get wipeConfirmButton => 'Elimina tutto';

  @override
  String get wipeRunning => 'Eliminazione in corso…';

  @override
  String get wipeFailed => 'Impossibile cancellare tutto. Riprova.';

  @override
  String get wipeRetry => 'Riprova';

  @override
  String get actionRetry => 'Riprova';

  @override
  String get actionGoBack => 'Indietro';

  @override
  String get unreadableTitle => 'Chiave di crittografia persa';

  @override
  String get unreadableBody =>
      'Numeri di serie, numeri di fattura, note e allegati non sono più leggibili. Tutto il resto può essere conservato.';

  @override
  String get unreadableAction => 'Reimposta chiave';

  @override
  String get keyResetDialogTitle => 'Reimpostare la chiave di crittografia?';

  @override
  String get keyResetDialogLost =>
      'Verranno rimossi: numeri di serie, numeri di fattura, note, allegati e bozze.';

  @override
  String get keyResetDialogKept =>
      'Verranno conservati: nomi, marche, modelli, date di acquisto, prezzi, date di garanzia, promemoria, categorie e stanze.';

  @override
  String get keyResetFailed => 'Impossibile reimpostare la chiave. Riprova.';

  @override
  String get keyResetBannerTitle =>
      'La chiave di crittografia è stata reimpostata';

  @override
  String get keyResetBannerBody =>
      'Se hai un backup, ripristinalo per recuperare numeri di serie, note e allegati.';

  @override
  String restoreDoneRepaired(int count) {
    return '$count oggetti hanno recuperato numeri di serie, note e file';
  }

  @override
  String get dbUnavailableTitle => 'Impossibile aprire i tuoi dati';

  @override
  String get dbUnavailableBody =>
      'I tuoi dati sono ancora su questo telefono, ma l\'app non è riuscita ad aprirli. Riavvia l\'app per riprovare.';

  @override
  String get dbUnavailableAction => 'Riavvia l\'app';

  @override
  String get keystoreStuckBody =>
      'L\'app non riesce ancora a leggere la sua chiave di crittografia. Riavvia il telefono e riprova. Se non basta, puoi reimpostare la chiave: numeri di serie, note e allegati verranno rimossi, tutto il resto verrà mantenuto.';

  @override
  String get dbMigrationFailedBody =>
      'Questo aggiornamento non è riuscito ad aprire i tuoi dati. I tuoi dati sono ancora al sicuro su questo telefono. Aggiorna di nuovo l\'app quando sarà disponibile una correzione.';

  @override
  String dbCorruptBody(String date) {
    return 'Il file dei dati è danneggiato. Una copia del $date, creata prima dell\'ultimo aggiornamento, è ancora su questo telefono.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Ripristina copia precedente';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'Ripristinare la copia del $date?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'Gli articoli e i file aggiunti dopo il $date andranno persi. L\'app verrà poi riavviata.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Ripristina e riavvia';

  @override
  String get dbCorruptNoCopyBody =>
      'Il file dei dati è danneggiato e non può essere aperto. Resta su questo telefono. Se hai un file di backup, puoi ripristinare da quello.';

  @override
  String get dbBackupRestoreAction => 'Ripristina da un backup';

  @override
  String get dbBackupRestoreTitle => 'Ripristinare da un backup?';

  @override
  String get dbBackupRestoreBody =>
      'I dati danneggiati vengono messi da parte, non eliminati. L’app si riavvia con dati vuoti e apre Ripristina, che recupera solo ciò che contiene il backup. Tieni pronti il file .swbackup e la sua password. Impostazioni come lingua, aspetto e blocco app vanno reimpostate. Se esci da Ripristina, inizi con dati vuoti.';

  @override
  String get dbBackupRestoreConfirm => 'Continua e riavvia';

  @override
  String get settingsLanguageTitle => 'Lingua';

  @override
  String get settingsLanguageSystem => 'Predefinita di sistema';

  @override
  String get supportTitle => 'Assistenza del marchio';

  @override
  String get supportCall => 'Chiama per la garanzia';

  @override
  String supportCallNumber(String phone) {
    return 'Chiama il $phone';
  }

  @override
  String get supportWebsite => 'Sito web';

  @override
  String get supportEmailAction => 'Invia email';

  @override
  String supportVerifiedOn(String date) {
    return 'Verificato il $date';
  }

  @override
  String supportSource(String date) {
    return 'Elenco assistenza Smart Warranty, aggiornato il $date';
  }

  @override
  String get supportStale =>
      'Impossibile ottenere una versione più recente. Vengono mostrati i dati salvati.';

  @override
  String get supportNeedsBrand => 'Questo oggetto non ha ancora una marca.';

  @override
  String supportNoBrand(String brand) {
    return 'Nessun dato di assistenza per $brand.';
  }

  @override
  String get supportNotPublished =>
      'Nessun elenco di assistenza per questo paese.';

  @override
  String get supportOffline =>
      'Impossibile caricare l\'elenco di assistenza. Controlla la connessione e riprova.';

  @override
  String get supportCountry => 'Paese';

  @override
  String get supportCountryNeeded =>
      'Scegli il tuo paese per vedere l\'assistenza del marchio.';

  @override
  String supportCountryChange(String country) {
    return '$country · Cambia';
  }

  @override
  String get supportEditBrand => 'Modifica marca';

  @override
  String get supportCountrySearch => 'Cerca paese';

  @override
  String get supportChooseCountry => 'Scegli paese';

  @override
  String get restoreStepFile => 'File';

  @override
  String get restoreStepReview => 'Controllo';

  @override
  String get restorePreviewNew => 'Nuovi oggetti';

  @override
  String get restorePreviewExisting => 'Già presenti';

  @override
  String get restorePreviewMissing => 'File mancanti o danneggiati';

  @override
  String get restorePreviewKept => 'Restano invariati';

  @override
  String get restorePreviewUpdated => 'Aggiornati se il backup è più recente';

  @override
  String get csvResultToAdd => 'Da aggiungere';

  @override
  String get csvDiscardTitle => 'Eliminare i dati non salvati?';

  @override
  String get csvResultAdded => 'Aggiunti';

  @override
  String get csvResultDuplicates => 'Duplicati';

  @override
  String get csvResultErrors => 'Errori';

  @override
  String get csvExporting => 'Esportazione…';

  @override
  String get paywallLoading => 'Caricamento dei piani…';

  @override
  String get lockTimeoutNeedsLock =>
      'Attiva il blocco dell’app per impostare questo tempo';

  @override
  String get reportsEmptyTitle => 'Ancora nessun dato per i report';

  @override
  String get reportsEmptyBody =>
      'Aggiungi oggetti con il prezzo per vedere il valore totale e la scadenza delle garanzie.';

  @override
  String get csvPickHint =>
      'La colonna del nome è obbligatoria. Vedrai un’anteprima prima di salvare.';

  @override
  String get wizardStepBasic => 'Informazioni di base';

  @override
  String get wizardNext => 'Avanti';

  @override
  String get wizardBasicHint => 'Nome e garanzia bastano per salvare.';

  @override
  String get wizardAttachHint =>
      'Una foto dello scontrino semplifica la richiesta di garanzia.';

  @override
  String get wizardOptionalHint => 'Facoltativo. Puoi compilarlo più tardi.';

  @override
  String get detailSectionEmpty => 'Ancora nessuna informazione';

  @override
  String get detailSectionAdd => 'Aggiungi';

  @override
  String get codeOpenExisting => 'Apri l’oggetto esistente';

  @override
  String get codeKeepCode => 'Usa comunque questo codice';

  @override
  String get noWarrantyTitle => 'Nessun periodo di garanzia';

  @override
  String get noWarrantyBody =>
      'L’app non ti invierà promemoria per questo oggetto.';

  @override
  String get noWarrantySave => 'Salva comunque';

  @override
  String get fieldResponsible => 'Responsabile';

  @override
  String get noResponsible => 'Nessun responsabile';

  @override
  String get householdTitle => 'Membri della famiglia';

  @override
  String get householdLocalNote =>
      'Salvato solo su questo telefono, non sincronizzato.';

  @override
  String get householdEmpty => 'Ancora nessun membro';

  @override
  String get householdEmptyBody =>
      'Aggiungi le persone della famiglia per indicare chi si occupa di ogni oggetto.';

  @override
  String get householdAdd => 'Aggiungi membro';

  @override
  String get newMemberTitle => 'Nuovo membro';

  @override
  String get editMemberTitle => 'Modifica membro';

  @override
  String get memberRoleLabel => 'Ruolo (facoltativo)';

  @override
  String get errRoleTooLong => 'Il ruolo può avere al massimo 40 caratteri';

  @override
  String get csvRowMemberTooLong => 'Il nome del responsabile è troppo lungo';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oggetti resteranno senza responsabile.',
      one: '1 oggetto resterà senza responsabile.',
      zero: 'Nessun oggetto è interessato.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Aggiungi estensione di garanzia';

  @override
  String get coverageAddReturn => 'Aggiungi termine di reso';

  @override
  String get coverageKindExtended => 'Estensione di garanzia';

  @override
  String get coverageKindReturn => 'Termine di reso';

  @override
  String get coverageNameLabel => 'Nome (facoltativo)';

  @override
  String get coverageStartLabel => 'Data di inizio';

  @override
  String get coverageEndLabel => 'Data di fine';

  @override
  String get coverageReturnEndLabel => 'Reso entro il';

  @override
  String get coverageProviderLabel => 'Fornitore (facoltativo)';

  @override
  String get coverageCostLabel => 'Costo (facoltativo)';

  @override
  String coverageDaysChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String coverageMonthsChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi',
      one: '1 mese',
    );
    return '$_temp0';
  }

  @override
  String coverageUntil(String date) {
    return 'Fino al $date';
  }

  @override
  String get coverageStateActive => 'Attiva';

  @override
  String get coverageStateEnded => 'Scaduta';

  @override
  String get coverageStateUpcoming => 'Non ancora iniziata';

  @override
  String get errCoverageEndRequired => 'Scegli una data di fine';

  @override
  String get errCoverageEndBeforeStart =>
      'La data di fine precede quella di inizio';

  @override
  String errTooManyCoverages(int max) {
    return 'Massimo $max coperture per oggetto';
  }

  @override
  String get errReturnWindowDuplicate =>
      'Questo oggetto ha già un termine di reso';

  @override
  String get detailSectionCoverage => 'Altre coperture';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ancora $days giorni per il reso',
      one: 'Ancora 1 giorno per il reso',
      zero: 'Ultimo giorno per il reso',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item può essere reso fino al $date.';
  }

  @override
  String get notifHiddenReturnBody =>
      'Un termine di reso sta per scadere. Apri l’app per vederlo.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'File condivisi';

  @override
  String sharedCount(int count) {
    return 'File: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'File esclusi: $count.';
  }

  @override
  String get sharedLimits =>
      'Fino a 10 immagini o PDF per condivisione, 25 MB ciascuno.';

  @override
  String get sharedCreate => 'Crea un nuovo oggetto';

  @override
  String get sharedAttach => 'Allega a un oggetto esistente';

  @override
  String get sharedPickItem => 'Scegli un oggetto';

  @override
  String get sharedAttachAction => 'Allega';

  @override
  String get sharedWaiting =>
      'Ci sono file condivisi in attesa. Appariranno quando avrai finito qui.';

  @override
  String sharedAttached(String name, int count) {
    return 'File allegati a $name: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'File allegati: $saved di $total';
  }

  @override
  String get sweepTitle => 'Aggiungi stanza per stanza';

  @override
  String get sweepHint =>
      'Fai il giro della casa e fotografa un oggetto dopo l’altro';

  @override
  String get sweepPickRoom => 'In quale stanza ti trovi?';

  @override
  String get sweepNext => 'Oggetto successivo';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oggetti aggiunti',
      one: '1 oggetto aggiunto',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count oggetti non hanno ancora una garanzia. Aggiungila per ricevere un promemoria prima della scadenza.',
      one: '1 oggetto non ha ancora una garanzia. Aggiungila per ricevere un promemoria prima della scadenza.',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'Vai alla Home';

  @override
  String get sweepAnotherRoom => 'Aggiungi un’altra stanza';

  @override
  String get sameReceiptTitle => 'Aggiungi oggetto da questa ricevuta';

  @override
  String sameReceiptPriceOf(String name) {
    return 'Prezzo di $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'Potrebbe essere il totale della ricevuta. Inserisci il prezzo di questo solo oggetto.';

  @override
  String get scanLabelAction => 'Scansiona l\'etichetta del dispositivo';

  @override
  String get readAgainAction => 'Leggi di nuovo';

  @override
  String get readSheetTitle => 'Dati trovati';

  @override
  String get readCheckHint =>
      'Confronta ogni codice con l\'originale: 0 e O, 1 e I si confondono facilmente.';

  @override
  String readCurrentValue(String value) {
    return 'Salvato: $value';
  }

  @override
  String get readReceiptTotal => 'Totale della ricevuta';

  @override
  String get readApply => 'Applica';

  @override
  String get readNothing =>
      'Non è stato possibile leggere alcun dato. Una foto nitida e ravvicinata funziona meglio.';

  @override
  String get readNothingNew => 'Niente di nuovo: questi dati sono già salvati.';

  @override
  String get missingLabel => 'Mancante';

  @override
  String get missingWarranty => 'Senza garanzia';

  @override
  String get missingReceipt => 'Senza ricevuta';

  @override
  String get missingPhoto => 'Senza foto';

  @override
  String get missingSerial => 'Senza numero di serie';

  @override
  String healthScore(int percent) {
    return 'Dati completi al $percent%';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oggetti senza garanzia',
      one: '1 oggetto senza garanzia',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oggetti senza ricevuta',
      one: '1 oggetto senza ricevuta',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oggetti senza foto',
      one: '1 oggetto senza foto',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'Il tuo riepilogo mensile';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count garanzie scadono nei prossimi $days giorni',
      one: '1 garanzia scade nei prossimi $days giorni',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oggetti con dati incompleti',
      one: '1 oggetto con dati incompleti',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => 'Nessun backup da più di 30 giorni';

  @override
  String get setDigest => 'Riepilogo mensile';

  @override
  String get setDigestHint =>
      'Il giorno 1, saltato se non c’è nulla da segnalare';

  @override
  String get checkupTitle => 'Controlla prima che finisca la garanzia';

  @override
  String get checkupOk => 'A posto';

  @override
  String get checkupProblem => 'Problema';

  @override
  String get checkupAllGood => 'Tutto a posto';

  @override
  String get checkupHint => 'Rispondi a tutti i punti per terminare.';

  @override
  String get checkupClaim => 'Richiedi la garanzia';

  @override
  String get checkupContactSeller =>
      'Contatta il negozio dove l’hai acquistato e porta i documenti di acquisto che hai ancora.';

  @override
  String get checkupDisclaimer =>
      'Sono suggerimenti per un controllo personale. Non sostituiscono un tecnico né le condizioni di garanzia del produttore. Non aprire l’apparecchio.';

  @override
  String get checkupAllGoodSnack => 'Sembra tutto a posto';

  @override
  String get notifActionCheck => 'Controlla';

  @override
  String get checkScreen => 'Lo schermo non ha pixel spenti, righe o macchie';

  @override
  String get checkTvSpeakers =>
      'Gli altoparlanti sono chiari, senza gracchiare';

  @override
  String get checkTvPorts => 'Le porte HDMI e USB rilevano i dispositivi';

  @override
  String get checkTvWifi => 'Il Wi-Fi resta connesso';

  @override
  String get checkTvRemote => 'Il telecomando e i pulsanti funzionano';

  @override
  String get checkTouch => 'Il touch risponde in ogni angolo';

  @override
  String get checkBattery =>
      'La batteria non si scarica in fretta e non è gonfia';

  @override
  String get checkCharging => 'La ricarica è stabile';

  @override
  String get checkSoundAndCamera =>
      'Altoparlante, microfono e fotocamera funzionano';

  @override
  String get checkKeyboard => 'La tastiera e il touchpad funzionano';

  @override
  String get checkLaptopPorts => 'La ricarica e tutte le porte funzionano';

  @override
  String get checkLaptopHeat => 'La ventola è silenziosa e non si surriscalda';

  @override
  String get checkCooling => 'Raffredda in fretta e in modo uniforme';

  @override
  String get checkDripping => 'L’unità interna non gocciola';

  @override
  String get checkNoise => 'Non ci sono rumori o vibrazioni insoliti';

  @override
  String get checkSmell => 'Non ci sono odori insoliti';

  @override
  String get checkAcRemote => 'Il telecomando e tutte le modalità funzionano';

  @override
  String get checkWashCycle => 'Lava, risciacqua e centrifuga fino alla fine';

  @override
  String get checkWaterLeak => 'Non ci sono perdite d’acqua';

  @override
  String get checkDoorSeal => 'Lo sportello e la guarnizione chiudono bene';

  @override
  String get checkControls =>
      'I pulsanti e il pannello di controllo funzionano';

  @override
  String get checkFridgeCold =>
      'Frigorifero e congelatore sono abbastanza freddi';

  @override
  String get checkFrost => 'Non ci sono accumuli insoliti di acqua o brina';

  @override
  String get checkLightAndPanel =>
      'La luce e il pannello di controllo funzionano';

  @override
  String get checkLikeNew => 'Funziona bene come da nuovo';

  @override
  String get checkDamage => 'Niente è crepato, allentato o deformato';

  @override
  String get checkMovingParts =>
      'Pulsanti, serrature e parti mobili funzionano';

  @override
  String get checkUnusualSigns => 'Non ci sono rumori, odori o calore insoliti';

  @override
  String get checkAccessories => 'Gli accessori inclusi funzionano ancora';

  @override
  String get claimTitle => 'Qualcosa si è rotto?';

  @override
  String claimRow(String status) {
    return 'Richiesta di garanzia: $status';
  }

  @override
  String get claimStatusDraft => 'Non inviata';

  @override
  String get claimStatusSubmitted => 'Inviata';

  @override
  String get claimStatusResolved => 'Conclusa';

  @override
  String get claimStatusRejected => 'Respinta';

  @override
  String get claimCoverTitle => 'È ancora in garanzia?';

  @override
  String get claimCoverOwn => 'Coperto dalla propria garanzia';

  @override
  String claimReturnOpen(String date) {
    return 'Reso ancora possibile fino al $date';
  }

  @override
  String get claimPapersTitle => 'Documenti';

  @override
  String get claimPaperHave => 'Presente';

  @override
  String get claimPaperMissing => 'Mancante';

  @override
  String get claimContactTitle => 'Contatti';

  @override
  String claimContactSeller(String retailer) {
    return 'Acquistato da $retailer';
  }

  @override
  String get claimFaultTitle => 'Che cosa non va';

  @override
  String get claimFaultHint => 'Descriva il guasto e quando si verifica';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Foto del guasto ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Aggiungi una foto';

  @override
  String get kindFaultPhoto => 'Foto del guasto';

  @override
  String get claimRecordTitle => 'Registra la richiesta';

  @override
  String get claimFieldStatus => 'Stato';

  @override
  String get claimFieldDate => 'Data di invio';

  @override
  String get claimFieldReference => 'Numero di pratica';

  @override
  String get claimFollowUp => 'Ricordami di verificare';

  @override
  String get claimFollowUpDate => 'Data del promemoria';

  @override
  String get claimFollowUpTitle => 'Verificare la richiesta di garanzia';

  @override
  String get claimMarkSent => 'Segna come inviata';

  @override
  String get claimSaved => 'Salvato';

  @override
  String get claimClosedSnack => 'Richiesta chiusa';

  @override
  String get claimDelete => 'Elimina richiesta';

  @override
  String get claimDeleteConfirm =>
      'Eliminare questa richiesta e le foto del guasto?';

  @override
  String claimCheckFailed(String text) {
    return 'Non va bene: $text';
  }

  @override
  String get claimPackTitle => 'Fascicolo della richiesta di garanzia';

  @override
  String get claimPackAction => 'Esporta il fascicolo';

  @override
  String get claimPackMainWarranty => 'Garanzia principale';

  @override
  String get claimPackWarning =>
      'Questo file contiene il numero di serie, la ricevuta e le foto del guasto. Lo condivida solo con il produttore o il negozio.';

  @override
  String get claimPackSave => 'Salva sul dispositivo';

  @override
  String get claimLookup => 'Verifica la garanzia sul sito del produttore';

  @override
  String get claimLookupHint => 'Il numero di serie viene copiato per lei';

  @override
  String get serviceTitle => 'Cronologia assistenza';

  @override
  String serviceRow(int count) {
    return 'Cronologia assistenza ($count)';
  }

  @override
  String get serviceEmptyTitle => 'Ancora nessuna riparazione';

  @override
  String get serviceEmptyBody =>
      'Registra una riparazione per conservarne data, costo e fattura con questo oggetto.';

  @override
  String get repairTitle => 'Riparazione';

  @override
  String get repairAdd => 'Aggiungi una riparazione';

  @override
  String get repairFieldDate => 'Data della riparazione';

  @override
  String get repairFieldDescription => 'Cosa è stato fatto';

  @override
  String get repairDescriptionHint =>
      'Ad esempio: sostituita la scheda di alimentazione';

  @override
  String get repairErrDescription => 'Descrivi cosa è stato fatto';

  @override
  String get repairMoreDetails => 'Aggiungi dettagli';

  @override
  String get repairFieldProvider => 'Riparato da';

  @override
  String get repairFieldCost => 'Costo';

  @override
  String get repairFieldWarrantyEnd => 'Garanzia della riparazione fino al';

  @override
  String get repairErrWarrantyEnd =>
      'Deve essere uguale o successiva alla data della riparazione';

  @override
  String repairWarrantyUntil(String date) {
    return 'Garanzia della riparazione fino al $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count di $max';
  }

  @override
  String get repairAddBill => 'Aggiungi una fattura';

  @override
  String get repairSaved => 'Riparazione salvata';

  @override
  String get repairDelete => 'Elimina riparazione';

  @override
  String get repairDeleteConfirm =>
      'Eliminare questa riparazione e le sue fatture?';

  @override
  String get claimRecordRepairTitle => 'Registrare la riparazione?';

  @override
  String get claimRecordRepairBody =>
      'Conserva data, costo e fattura di questa riparazione con l\'oggetto.';

  @override
  String get claimRecordRepairSkip => 'Non ora';

  @override
  String get notifRepairTitle =>
      'La garanzia della riparazione sta per scadere';

  @override
  String get notifRepairTitleToday =>
      'La garanzia della riparazione scade oggi';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: la riparazione è coperta fino al $date.';
  }

  @override
  String get repairRemindPro => 'Ricevi un promemoria con Premium';

  @override
  String get benefitMaintenance => 'Piani di manutenzione illimitati';

  @override
  String get maintTitle => 'Manutenzione';

  @override
  String maintRow(int count) {
    return 'Manutenzione ($count)';
  }

  @override
  String get maintSuggestRow => 'Vedi cosa serve regolarmente';

  @override
  String get maintSuggestHint => 'Suggerimenti – puoi modificarli';

  @override
  String get maintAdd => 'Aggiungi';

  @override
  String get maintAddOwn => 'Aggiungi un’altra attività';

  @override
  String maintAdded(String title) {
    return '$title: aggiunto';
  }

  @override
  String get maintEmptyTitle => 'Nessuna manutenzione prevista';

  @override
  String get maintEmptyBody =>
      'Aggiungi un’attività che si ripete, come una pulizia o un controllo.';

  @override
  String get maintRecordDate => 'Data di esecuzione';

  @override
  String get maintRecordPlace => 'Eseguito da';

  @override
  String get maintRecordDelete => 'Elimina registrazione di manutenzione';

  @override
  String get maintRecordDeleteConfirm =>
      'Eliminare questa registrazione di manutenzione? Il piano resta.';

  @override
  String get taskAcFilter => 'Pulire il filtro dell’aria';

  @override
  String get taskAcService => 'Manutenzione completa del climatizzatore';

  @override
  String get taskWaterFilter => 'Sostituire il filtro dell’acqua';

  @override
  String get taskWaterTank => 'Pulire il serbatoio dell’acqua';

  @override
  String get taskWasherDrum => 'Pulire il cestello';

  @override
  String get taskWasherFilter => 'Pulire il filtro di scarico';

  @override
  String get taskFridgeSeal => 'Pulire la guarnizione della porta';

  @override
  String get taskFridgeCoil => 'Pulire il condensatore';

  @override
  String get taskTyres => 'Controllare gli pneumatici';

  @override
  String get taskVehicleService => 'Tagliando periodico del veicolo';

  @override
  String get taskLaptopVents => 'Pulire le prese d’aria';

  @override
  String get calendarAdd => 'Aggiungi al calendario';

  @override
  String calendarEventTitle(String item) {
    return '$item: fine della garanzia';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => 'Il backup automatico non funziona';

  @override
  String get notifAutoBackupBodyAction =>
      'Apri l’app per scegliere di nuovo la cartella di backup o inserire la password del backup.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'Da 3 giorni non è stato possibile salvare alcun backup. Apri l’app per controllare la cartella di backup.';

  @override
  String get benefitAutoBackup => 'Backup automatici, con più versioni';

  @override
  String get autoBackupTitle => 'Backup automatico';

  @override
  String get autoBackupRowOff =>
      'Salva i backup da solo in una cartella scelta da te';

  @override
  String get autoBackupRowPaused => 'In pausa';

  @override
  String get autoBackupRowNotWorking => 'Non funziona';

  @override
  String get autoBackupIntro =>
      'Smart Warranty salva un backup cifrato in una cartella scelta da te, ogni giorno o ogni settimana, quando i tuoi dati sono cambiati. Nessuno può aprire i file senza la tua password.';

  @override
  String get autoBackupPausedTitle =>
      'In pausa dopo la reimpostazione della chiave di crittografia';

  @override
  String get autoBackupPausedBody =>
      'I backup già presenti nella cartella contengono ancora le tue foto e ricevute. Se ti servono, ripristinane prima uno: i nuovi backup sostituiranno via via quelli vecchi.';

  @override
  String get autoBackupResume => 'Riprendi i backup';

  @override
  String get autoBackupNoPremiumTitle => 'In pausa perché Premium è terminato';

  @override
  String get autoBackupNoPremiumBody =>
      'La cartella, la password e i backup salvati vengono conservati. I backup automatici riprendono quando rinnovi Premium.';

  @override
  String get autoBackupFolderLostTitle =>
      'La cartella di backup non è raggiungibile';

  @override
  String get autoBackupFolderLostBody =>
      'L’app non ha più accesso alla cartella, oppure la cartella è stata rimossa. Scegli di nuovo una cartella. La tua password resta la stessa.';

  @override
  String get autoBackupKeyLostTitle =>
      'Imposta di nuovo la password del backup';

  @override
  String get autoBackupKeyLostBody =>
      'Questo telefono non conserva più la chiave dei tuoi backup automatici. Imposta di nuovo la password per continuare.';

  @override
  String get autoBackupFailingBody =>
      'Da diversi giorni non è stato possibile salvare alcun backup. Controlla che la cartella esista ancora e abbia spazio libero, poi esegui il backup ora.';

  @override
  String get autoBackupRetrying =>
      'Non è stato possibile salvare l’ultimo backup. L’app riproverà da sola.';

  @override
  String get autoBackupOnDeviceTitle =>
      'I backup sono su questo stesso telefono';

  @override
  String get autoBackupOnDeviceBody =>
      'Se il telefono si perde o si rompe, vanno persi con lui. Scegli una cartella su una scheda di memoria, o una che un’altra app sincronizza con il cloud, oppure salva ogni tanto un backup altrove.';

  @override
  String autoBackupVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count backup nella cartella',
      one: '1 backup nella cartella',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupNow => 'Esegui il backup ora';

  @override
  String get autoBackupRunning => 'Backup in corso…';

  @override
  String get autoBackupSaved => 'Backup salvato';

  @override
  String get autoBackupUpToDate => 'Già aggiornato';

  @override
  String get autoBackupBusy =>
      'È in corso un altro backup o ripristino. Riprova tra un momento.';

  @override
  String get autoBackupFailed => 'Non è stato possibile salvare il backup';

  @override
  String get autoBackupOptions => 'Pianificazione e contenuto';

  @override
  String get autoBackupFrequency => 'Frequenza';

  @override
  String get autoBackupDaily => 'Ogni giorno';

  @override
  String get autoBackupWeekly => 'Ogni settimana';

  @override
  String get autoBackupKeep => 'Backup da conservare';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'Circa $size per backup × $count';
  }

  @override
  String get autoBackupFolderSection => 'Cartella e password';

  @override
  String get autoBackupFolder => 'Cartella';

  @override
  String get autoBackupChangeFolderTitle => 'Cambiare cartella?';

  @override
  String get autoBackupChangeFolderBody =>
      'I backup nella cartella attuale restano lì. L’app salva un backup completo nella nuova cartella.';

  @override
  String get autoBackupChooseFolder => 'Scegli una cartella';

  @override
  String get autoBackupCheckPassword => 'Verifica la password';

  @override
  String get autoBackupCheckRight => 'La password è corretta';

  @override
  String get autoBackupCheckWrong => 'Questa non è la password del backup';

  @override
  String get autoBackupChangePassword => 'Cambia la password';

  @override
  String get autoBackupChangePasswordNote =>
      'La nuova password vale per i backup fatti da ora in poi. Quelli già presenti nella cartella si aprono ancora con la vecchia password.';

  @override
  String get autoBackupPasswordChanged => 'Password cambiata';

  @override
  String get autoBackupOffTitle => 'Disattivare il backup automatico?';

  @override
  String get autoBackupOffBody =>
      'I backup salvati restano nella cartella. Per riattivarlo dovrai impostare di nuovo una password e scegliere una cartella.';

  @override
  String get autoBackupOffConfirm => 'Disattiva';

  @override
  String get autoBackupFolderHeading => 'Scegli dove vanno i backup';

  @override
  String get autoBackupFolderHintOwn =>
      'Crea o scegli una cartella dedicata, per esempio Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'Per stare al sicuro se perdi il telefono, scegli una cartella su una scheda di memoria, o una che un’altra app sincronizza con il cloud.';

  @override
  String get backupBannerBodyOnDevice =>
      'I backup automatici sono salvati su questo telefono. Salva un altro backup altrove.';

  @override
  String get autoBackupNoticeBody =>
      'Non vengono salvati nuovi backup finché non dai un’occhiata.';

  @override
  String get autoBackupInvite => 'Attiva il backup automatico';

  @override
  String get diagnosticsAutoBackupError => 'Errore del backup automatico';

  @override
  String get ownershipTitle => 'Costo di possesso';

  @override
  String get ownershipLocked =>
      'Scopri quanto ti costano davvero le tue cose con Premium';

  @override
  String get ownershipOpen => 'Vedi i dettagli';

  @override
  String get ownershipSpent => 'Spesa totale';

  @override
  String get ownershipPurchase => 'Acquisto';

  @override
  String ownershipPerYear(String amount) {
    return '$amount all’anno';
  }

  @override
  String get ownershipByYear => 'Spesa per anno';

  @override
  String get ownershipByCategory => 'Spesa per categoria';

  @override
  String get ownershipNoDate => 'Senza data';

  @override
  String ownershipCovered(String percent) {
    return 'Il $percent del valore di acquisto è ancora in garanzia';
  }

  @override
  String get ownershipItems => 'Oggetti per costo annuo';

  @override
  String get ownershipEstimate => 'Valore attuale stimato';

  @override
  String get ownershipEstimateNote =>
      'Una stima che riduce il prezzo in modo uniforme lungo la durata della sua categoria. Non è una perizia.';

  @override
  String ownershipUndated(String items) {
    return 'Non stimato: $items senza data di acquisto';
  }

  @override
  String get ownershipLifetimes => 'Durata degli oggetti';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anni',
      one: '1 anno',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'Le riparazioni sono costate il $percent del prezzo di acquisto. Confronta con il prezzo di uno nuovo.';
  }

  @override
  String get benefitOwnership =>
      'Costo di possesso: riparazioni, manutenzione e valore';
}
