// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Start';

  @override
  String get homeEmpty => 'Brak przedmiotów';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get categoriesAndRooms => 'Kategorie i pokoje';

  @override
  String get categoriesTab => 'Kategorie';

  @override
  String get roomsTab => 'Pokoje';

  @override
  String get unnamedItem => 'Bez nazwy';

  @override
  String get uncategorized => 'Bez kategorii';

  @override
  String get createNew => 'Utwórz';

  @override
  String get searchHint => 'Szukaj';

  @override
  String get noResults => 'Brak wyników';

  @override
  String get actionRename => 'Zmień nazwę';

  @override
  String get actionHide => 'Ukryj';

  @override
  String get actionUnhide => 'Pokaż';

  @override
  String get actionDelete => 'Usuń';

  @override
  String get actionCancel => 'Anuluj';

  @override
  String get actionSave => 'Zapisz';

  @override
  String get hiddenBadge => 'Ukryte';

  @override
  String get newCategoryTitle => 'Nowa kategoria';

  @override
  String get newRoomTitle => 'Nowy pokój';

  @override
  String get renameTitle => 'Zmień nazwę';

  @override
  String get nameLabel => 'Nazwa';

  @override
  String get errNameRequired => 'Podaj nazwę';

  @override
  String get errNameTooLong => 'Nazwa może mieć maksymalnie 40 znaków';

  @override
  String get errNameDuplicate => 'Ta nazwa jest już używana';

  @override
  String get errGeneric => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String deleteTitle(String name) {
    return 'Usunąć „$name”?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przedmiotu zostanie przeniesionych do „Bez kategorii”.',
      many: '$count przedmiotów zostanie przeniesionych do „Bez kategorii”.',
      few: '$count przedmioty zostaną przeniesione do „Bez kategorii”.',
      one: '$count przedmiot zostanie przeniesiony do „Bez kategorii”.',
      zero: 'Żaden przedmiot nie zostanie zmieniony.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'Telewizor';

  @override
  String get catMobile => 'Telefon';

  @override
  String get catLaptop => 'Komputer';

  @override
  String get catAirConditioner => 'Klimatyzator';

  @override
  String get catWashingMachine => 'Pralka';

  @override
  String get catRefrigerator => 'Lodówka';

  @override
  String get catWaterPurifier => 'Oczyszczacz wody';

  @override
  String get catVehicle => 'Pojazd';

  @override
  String get catElectrical => 'Elektryka / falownik';

  @override
  String get catFurniture => 'Meble';

  @override
  String get catTools => 'Narzędzia';

  @override
  String get catJewelry => 'Biżuteria';

  @override
  String get catOther => 'Inne';

  @override
  String get roomLiving => 'Salon';

  @override
  String get roomBedroom => 'Sypialnia';

  @override
  String get roomKitchen => 'Kuchnia';

  @override
  String get roomBathroom => 'Łazienka';

  @override
  String get roomOffice => 'Gabinet domowy';

  @override
  String get roomGarage => 'Garaż';

  @override
  String get roomBalcony => 'Balkon';

  @override
  String get itemFormNewTitle => 'Dodaj przedmiot';

  @override
  String get itemFormEditTitle => 'Edytuj przedmiot';

  @override
  String get closeTooltip => 'Zamknij';

  @override
  String get fieldName => 'Nazwa przedmiotu';

  @override
  String get requiredMark => 'wymagane';

  @override
  String get fieldCategory => 'Kategoria';

  @override
  String get fieldRoom => 'Pokój';

  @override
  String get sectionPurchase => 'Zakup';

  @override
  String get fieldPurchaseDate => 'Data zakupu';

  @override
  String get fieldPrice => 'Cena';

  @override
  String get fieldCurrency => 'Waluta';

  @override
  String get fieldRetailer => 'Sprzedawca';

  @override
  String get sectionWarranty => 'Gwarancja';

  @override
  String get modeMonths => 'Miesiące';

  @override
  String get modeUntil => 'Data końca';

  @override
  String get fieldMonths => 'Miesiące';

  @override
  String get monthsSuffix => 'mies.';

  @override
  String get fieldExpiryDate => 'Gwarancja wygasa';

  @override
  String warrantyExpires(String date) {
    return 'Wygasa: $date';
  }

  @override
  String get sectionProduct => 'Dane produktu';

  @override
  String get fieldBrand => 'Marka';

  @override
  String get fieldModel => 'Model';

  @override
  String get fieldSerial => 'Numer seryjny';

  @override
  String get fieldBarcode => 'Kod kreskowy';

  @override
  String get fieldInvoiceNo => 'Numer dokumentu';

  @override
  String get fieldNotes => 'Notatki';

  @override
  String get clearDate => 'Wyczyść datę';

  @override
  String get errItemNameTooLong => 'Nazwa może mieć maksymalnie 160 znaków';

  @override
  String get errPurchaseInFuture => 'Data zakupu nie może być w przyszłości';

  @override
  String get errNeedPurchaseDate =>
      'Do obliczenia daty końca potrzebna jest data zakupu';

  @override
  String get errEndBeforePurchase =>
      'Koniec gwarancji nie może być przed datą zakupu';

  @override
  String get errPriceNegative => 'Cena nie może być ujemna';

  @override
  String get errPriceInvalid => 'Wpisz prawidłową kwotę';

  @override
  String get errMonthsRange => 'Wpisz od 0 do 600 miesięcy';

  @override
  String errFieldTooLong(int max) {
    return 'Za długie (maks. $max znaków)';
  }

  @override
  String get discardTitle => 'Odrzucić zmiany?';

  @override
  String get discardKeepEditing => 'Edytuj dalej';

  @override
  String get discardConfirm => 'Odrzuć';

  @override
  String get draftFoundTitle => 'Masz niezapisany szkic';

  @override
  String get draftRestore => 'Przywróć';

  @override
  String get saveErrNotFound => 'Ten przedmiot już nie istnieje.';

  @override
  String get saveErrStale =>
      'Ten przedmiot został zmieniony gdzie indziej. Wróć i otwórz go ponownie.';

  @override
  String get saveErrCrypto =>
      'Nie udało się zabezpieczyć ani odczytać zaszyfrowanych danych.';

  @override
  String get saveErrStorage => 'Za mało miejsca w pamięci.';

  @override
  String get loadErrCrypto =>
      'Nie można odczytać zaszyfrowanych danych. Przywróć je z kopii zapasowej.';

  @override
  String get loadErrNotFound => 'Nie znaleziono przedmiotu.';

  @override
  String get navReminders => 'Przypomnienia';

  @override
  String get navReports => 'Raporty';

  @override
  String get emptyHomeTitle => 'Zacznij od najdroższego przedmiotu';

  @override
  String get emptyHomeBody =>
      'Dodaj pierwszy przedmiot, a Smart Warranty będzie śledzić gwarancję i przypomni o niej przed końcem.';

  @override
  String get emptyHomeAction => 'Dodaj przedmiot';

  @override
  String get homeGreetingMorning => 'Dzień dobry';

  @override
  String get homeGreetingNoon => 'Dzień dobry';

  @override
  String get homeGreetingAfternoon => 'Miłego popołudnia';

  @override
  String get homeGreetingEvening => 'Dobry wieczór';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Dodaj przedmiot';

  @override
  String get quickAddScanReceipt => 'Skanuj paragon';

  @override
  String get quickAddScanReceiptHint => 'Uzupełni nazwę, datę i cenę';

  @override
  String get quickAddManual => 'Wpisz ręcznie';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'W tym miesiącu zostało $count bezpłatnego skanowania',
      many: 'W tym miesiącu zostało $count bezpłatnych skanowań',
      few: 'W tym miesiącu zostały $count bezpłatne skanowania',
      one: 'W tym miesiącu zostało $count bezpłatne skanowanie',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone =>
      'W tym miesiącu nie zostało już bezpłatnych skanowań';

  @override
  String quickAddOcrBadge(int count) {
    return 'Zostało $count';
  }

  @override
  String get quickAddManualHint => 'Wpisz tylko nazwę';

  @override
  String get quickAddPickPhoto => 'Zdjęcie';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr =>
      'Plik zostanie dołączony, bez automatycznego odczytu';

  @override
  String get receiptTip =>
      'Połóż paragon na ciemnej powierzchni przy dobrym oświetleniu';

  @override
  String get cameraPrimerBody =>
      'Zezwolić na dostęp do aparatu, aby sfotografować paragon? Zdjęcie zostaje na Twoim urządzeniu.';

  @override
  String get cameraDeniedBody =>
      'Nie przyznano dostępu do aparatu. Nadal możesz wybrać istniejące zdjęcie.';

  @override
  String get cameraBlockedBody =>
      'Dostęp do aparatu jest wyłączony. Włącz go w ustawieniach systemu lub wybierz istniejące zdjęcie.';

  @override
  String get cameraAllow => 'Zezwól';

  @override
  String get cameraChoosePhoto => 'Wybierz zdjęcie';

  @override
  String get openSettings => 'Otwórz ustawienia';

  @override
  String get actionClose => 'Zamknij';

  @override
  String get fabAddItem => 'Dodaj przedmiot';

  @override
  String itemDeleted(String name) {
    return 'Usunięto: $name';
  }

  @override
  String get actionUndo => 'Cofnij';

  @override
  String get actionRestore => 'Przywróć';

  @override
  String get recentlyDeletedTitle => 'Ostatnio usunięte';

  @override
  String get recentlyDeletedEmpty => 'Nic nie usunięto';

  @override
  String get recentlyDeletedNote =>
      'Usunięte przedmioty są przechowywane przez 30 dni, więc możesz je przywrócić.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zostało $count dnia',
      many: 'zostało $count dni',
      few: 'zostały $count dni',
      one: 'został $count dzień',
    );
    return 'Usunięto $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return 'Przywrócono: $name';
  }

  @override
  String restoreItemSemantics(String name) {
    return 'Przywróć: $name';
  }

  @override
  String get actionEdit => 'Edytuj';

  @override
  String menuActionsFor(String name) {
    return 'Działania: $name';
  }

  @override
  String get menuActions => 'Działania';

  @override
  String get statusActive => 'Na gwarancji';

  @override
  String get statusExpiringSoon => 'Wkrótce wygasa';

  @override
  String get statusExpired => 'Wygasła';

  @override
  String get statusNone => 'Brak danych o gwarancji';

  @override
  String get remainingLastDay => 'Dziś ostatni dzień gwarancji';

  @override
  String get expiredYesterday => 'Wygasła wczoraj';

  @override
  String get warrantyNoInfo => 'Brak jeszcze danych o gwarancji';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miesiąca',
      many: '$count miesięcy',
      few: '$count miesiące',
      one: '$count miesiąc',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roku',
      many: '$count lat',
      few: '$count lata',
      one: '$count rok',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return 'Pozostało: $text';
  }

  @override
  String expiredAgo(String text) {
    return 'Wygasła $text temu';
  }

  @override
  String get attachStripLabel => 'Załączniki';

  @override
  String get attachAddPhoto => 'Zdjęcie';

  @override
  String get attachAddReceipt => 'Paragon';

  @override
  String get attachSheetTitle => 'Dodaj plik';

  @override
  String get attachKindHeading => 'Typ pliku';

  @override
  String get kindPhoto => 'Zdjęcie';

  @override
  String get kindReceipt => 'Paragon';

  @override
  String get kindWarrantyCard => 'Karta gwarancyjna';

  @override
  String get kindManual => 'Instrukcja';

  @override
  String get kindServiceBill => 'Rachunek za serwis';

  @override
  String get kindOther => 'Inne';

  @override
  String get attachSourceCamera => 'Zrób zdjęcie';

  @override
  String get attachSourceGallery => 'Wybierz zdjęcie';

  @override
  String get attachSourcePdf => 'Wybierz PDF';

  @override
  String get attachRemove => 'Usuń plik';

  @override
  String get attachProcessing => 'Przetwarzanie pliku';

  @override
  String get actionProcessing => 'Przetwarzanie';

  @override
  String get attachErrStorageFull =>
      'Pamięć jest pełna. Zwolnij miejsce i spróbuj ponownie.';

  @override
  String get attachErrTooLarge => 'Ten plik jest za duży (maksymalnie 25 MB).';

  @override
  String get attachErrUnsupported =>
      'Obsługiwane są tylko pliki JPEG, PNG, WebP i PDF.';

  @override
  String get attachErrCorrupt => 'Nie udało się odczytać tego pliku.';

  @override
  String get attachErrNotFound => 'Nie znaleziono pliku.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Przedmiot zapisano, ale nie udało się dołączyć $count pliku.',
      many: 'Przedmiot zapisano, ale nie udało się dołączyć $count plików.',
      few: 'Przedmiot zapisano, ale nie udało się dołączyć $count plików.',
      one: 'Przedmiot zapisano, ale nie udało się dołączyć $count pliku.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Duplikuj';

  @override
  String get actionShareInfo => 'Udostępnij dane';

  @override
  String savedNamed(String name) {
    return 'Zapisano: $name';
  }

  @override
  String get itemDuplicated => 'Przedmiot zduplikowano';

  @override
  String get openInvoice => 'Otwórz paragon';

  @override
  String get addWarrantyInfo => 'Dodaj gwarancję';

  @override
  String get detailSectionProduct => 'Produkt';

  @override
  String get serialShow => 'Pokaż';

  @override
  String get serialHide => 'Ukryj';

  @override
  String get serialCopy => 'Kopiuj';

  @override
  String get serialCopied => 'Skopiowano numer seryjny';

  @override
  String itemCopyName(String name) {
    return '$name (kopia)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Zdjęcia i dokumenty ($count)';
  }

  @override
  String get viewerActionShare => 'Udostępnij';

  @override
  String get viewerActionChangeKind => 'Zmień typ';

  @override
  String get viewerChangeKindTitle => 'Zmień typ pliku';

  @override
  String get viewerEncryptedNote =>
      'Pliki są szyfrowane na tym urządzeniu. Podczas udostępniania wysyłana jest odszyfrowana kopia.';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'Strona $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'Strona $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return 'Strona $page z $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'Pokazano tylko pierwsze strony: $count';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, plik $index z $total';
  }

  @override
  String get homeSearchHint => 'Szukaj przedmiotu, marki, numeru seryjnego…';

  @override
  String get clearSearch => 'Wyczyść wyszukiwanie';

  @override
  String get filterAll => 'Wszystkie';

  @override
  String get sortLabel => 'Sortuj';

  @override
  String get sortExpiry => 'Najpierw wygasające';

  @override
  String get sortName => 'Nazwa';

  @override
  String get sortPurchaseDate => 'Data zakupu';

  @override
  String get sortPrice => 'Cena';

  @override
  String get noMatchesTitle => 'Nie znaleziono przedmiotów';

  @override
  String get clearFilters => 'Wyczyść filtry';

  @override
  String get settingsExpiringTitle => 'Próg dla „Wkrótce wygasa”';

  @override
  String get settingsExpiringHint =>
      'Przedmioty, których gwarancja kończy się w ciągu tylu dni, są uznawane za wkrótce wygasające.';

  @override
  String get attentionTitle => 'Wymaga uwagi';

  @override
  String get overviewSubtitle => 'Wszystkie Twoje gwarancje w jednym miejscu';

  @override
  String get ringCaption => 'na gwarancji';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent% przedmiotów z datą na gwarancji, $inWarranty z $tracked: $active jeszcze długo, $soon wkrótce wygasa, $expired wygasło';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return 'Na gwarancji: $inWarranty z $tracked z datą';
  }

  @override
  String get overviewLegendActive => 'Jeszcze długo';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, dotknij, aby filtrować';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przedmiotu',
      many: '$count przedmiotów',
      few: '$count przedmioty',
      one: '$count przedmiot',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Łączna wartość kupionych rzeczy';

  @override
  String get reportsAddPrice =>
      'Dodaj cenę zakupu, aby zobaczyć łączną wartość';

  @override
  String reportsActive(int count) {
    return 'Na gwarancji: $count';
  }

  @override
  String get reportsTimelineTitle =>
      'Gwarancje kończące się w ciągu 12 miesięcy';

  @override
  String reportsTimelinePeak(String month, int count) {
    return 'Najwięcej: $month, liczba: $count';
  }

  @override
  String get reportsTimelineNone =>
      'Żadna gwarancja nie kończy się w ciągu 12 miesięcy';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'Wykres słupkowy wygasania gwarancji w kolejnych 12 miesiącach. Tabela poniżej zawiera wszystkie miesiące.';

  @override
  String get reportsTableToggle => 'Pokaż jako tabelę';

  @override
  String get reportsTableMonth => 'Miesiąc';

  @override
  String get reportsTableCount => 'Wygasające przedmioty';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: przedmiotów — $count';
  }

  @override
  String get reportsBreakdownTitle => 'Według pokoju';

  @override
  String get benefitBreakdown => 'Podział wartości według pokoju i kategorii';

  @override
  String get reportsBreakdownByCategory => 'Według kategorii';

  @override
  String get reportsNoRoom => 'Bez pokoju';

  @override
  String reportsBreakdownRest(int count) {
    return 'Inne ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return 'Nie uwzględniono: $items w innych walutach';
  }

  @override
  String get reportsBreakdownLocked =>
      'Zobacz wartość każdego pokoju w Premium';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'Eksportuj raport PDF dla ubezpieczyciela';

  @override
  String get reportPdfTitle => 'Raport gwarancji dla ubezpieczyciela';

  @override
  String reportPdfGenerated(String date) {
    return 'Wygenerowano: $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Właściciel: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Przedmioty: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'Na gwarancji: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Łączna wartość: $amount';
  }

  @override
  String get reportPdfColumnItem => 'Przedmiot';

  @override
  String get reportPdfColumnBrandModel => 'Marka / model';

  @override
  String get reportPdfColumnSerial => 'Nr seryjny';

  @override
  String get reportPdfColumnPurchased => 'Zakup';

  @override
  String get reportPdfColumnPrice => 'Cena';

  @override
  String get reportPdfColumnStatus => 'Gwarancja';

  @override
  String get reportPdfAppendix => 'Załącznik: paragony';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Paragon: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return 'Nie udało się dołączyć do raportu obrazów: $count';
  }

  @override
  String get reportPdfFooter => 'Ceny zgodnie z zapisem właściciela';

  @override
  String reportPdfPage(String page, String total) {
    return 'Strona $page / $total';
  }

  @override
  String get reportExportTitle => 'Raport PDF dla ubezpieczyciela';

  @override
  String get reportScopeTitle => 'Co uwzględnić';

  @override
  String get reportScopeStatus => 'Status';

  @override
  String get reportScopePick => 'Wybierz…';

  @override
  String get reportOptPhotos => 'Dołącz zdjęcia przedmiotów';

  @override
  String get reportOptReceipts => 'Dołącz paragony w załączniku';

  @override
  String get reportOptMask => 'Ukryj numery seryjne';

  @override
  String get reportOptMaskHint => 'Widoczne są tylko ostatnie 4 znaki';

  @override
  String get reportOptOwner => 'Imię i nazwisko właściciela (opcjonalnie)';

  @override
  String get reportPreviewTitle => 'Podgląd strony 1';

  @override
  String get reportPreviewEmpty => 'Brak przedmiotów w tym zakresie';

  @override
  String get reportPreviewFailed => 'Nie udało się wyświetlić podglądu';

  @override
  String get reportExportAction => 'Eksportuj i udostępnij';

  @override
  String reportGenerating(int done, int total) {
    return 'Tworzenie PDF… przedmioty: $done/$total';
  }

  @override
  String get reportFontJapanese => 'japoński';

  @override
  String get reportFontKorean => 'koreański';

  @override
  String get reportFontChineseSimplified => 'chiński uproszczony';

  @override
  String get reportFontChineseTraditional => 'chiński tradycyjny';

  @override
  String get reportFontNeededTitle => 'Pobrać czcionkę?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'Ten raport wymaga czcionki $fonts ($size), aby wyświetlić tekst. Jest pobierana raz i przechowywana na tym urządzeniu.';
  }

  @override
  String get reportFontDownload => 'Pobierz';

  @override
  String reportFontDownloading(int percent) {
    return 'Pobieranie czcionki… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'Nie pobrano czcionki';

  @override
  String get reportFontFailedBody =>
      'Możesz wyeksportować teraz, ale niektóre znaki mogą wyświetlać się jako kwadraty.';

  @override
  String get reportFontExportAnyway => 'Eksportuj mimo to';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'Czcionka $fonts ($size) zostanie pobrana podczas eksportu.';
  }

  @override
  String reportSkippedSnack(int count) {
    return 'Nie udało się dołączyć do raportu obrazów: $count';
  }

  @override
  String get reportExportFailed => 'Nie udało się utworzyć PDF';

  @override
  String get notifChannelWarranty => 'Przypomnienia o gwarancji';

  @override
  String get notifChannelMaintenance => 'Konserwacja';

  @override
  String get notifChannelCustom => 'Własne przypomnienia';

  @override
  String get notifTitleLastDay => 'Dziś ostatni dzień gwarancji';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zostało $days dnia gwarancji',
      many: 'Zostało $days dni gwarancji',
      few: 'Zostały $days dni gwarancji',
      one: 'Został $days dzień gwarancji',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'Gwarancja wkrótce się kończy';

  @override
  String notifBodyLastDay(String item) {
    return '$item: sprawdź jeszcze dziś';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: sprawdź przedmiot i w razie potrzeby skorzystaj z gwarancji';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: gwarancja kończy się $date (pozostało dni: $days). Sprawdzić przed tym terminem?';
  }

  @override
  String notifGroupTitle(int count) {
    return 'Gwarancje wkrótce się kończą: $count';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: dziś';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: pozostało dni — $days';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'Gwarancja wkrótce się kończy. Otwórz aplikację, aby zobaczyć.';

  @override
  String get notifGroupHiddenBody => 'Otwórz aplikację, aby zobaczyć.';

  @override
  String get notifActionView => 'Zobacz';

  @override
  String get notifActionSnoozeSevenDays => 'Odłóż o 7 dni';

  @override
  String get notifActionSnoozeToLastDay => 'Odłóż do ostatniego dnia';

  @override
  String get notifActionDone => 'Gotowe';

  @override
  String get notifActionMute => 'Nie przypominaj';

  @override
  String remSegUpcoming(int count) {
    return 'Nadchodzące ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'Zaległe ($count)';
  }

  @override
  String get remSegDone => 'Wykonane';

  @override
  String get remGroupToday => 'Dziś';

  @override
  String get remGroupThisWeek => 'W tym tygodniu';

  @override
  String get remGroupThisMonth => 'W tym miesiącu';

  @override
  String get remGroupLater => 'Później';

  @override
  String remNextDates(String dates) {
    return 'Kolejne przypomnienia: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'Koniec: $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Następne przypomnienie: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Przypomniano: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Oznaczono jako zrobione ($milestone)';
  }

  @override
  String get remActionDone => 'Gotowe';

  @override
  String get remDoneSnack => 'Oznaczono jako wykonane';

  @override
  String get remSnoozedSevenDays => 'Odłożono o 7 dni';

  @override
  String get remSnoozedToLastDay => 'Odłożono do ostatniego dnia';

  @override
  String get remEmptyUpcoming => 'Brak nadchodzących przypomnień';

  @override
  String get remEmptyUpcomingBody =>
      'Tu pojawią się przypomnienia o gwarancji i własne.';

  @override
  String get remEmptyOverdue => 'Brak zaległych przypomnień';

  @override
  String get remEmptyOverdueBody =>
      'Tu pojawią się przypomnienia po terminie, które nie zostały wykonane.';

  @override
  String get remEmptyDone => 'Brak wykonanych przypomnień';

  @override
  String get remEmptyDoneBody =>
      'Tu pojawią się przypomnienia oznaczone jako wykonane.';

  @override
  String remBadgeLabel(int count) {
    return 'Przypomnienia wymagające uwagi: $count';
  }

  @override
  String get setRemSection => 'Przypomnienia';

  @override
  String get setRemEnabled => 'Przypomnienia o gwarancji';

  @override
  String get setRemOffsets => 'Domyślne dni przypomnień';

  @override
  String get setRemTime => 'Godzina przypomnienia';

  @override
  String remOffsetsValue(String days) {
    return '$days dni wcześniej';
  }

  @override
  String get remOffsetsSheetHint =>
      'Wybierz, kiedy przypominać przed końcem gwarancji.';

  @override
  String get remOffsetOnDay => 'W ostatnim dniu';

  @override
  String get remOffsetsUseDefault => 'Użyj domyślnych';

  @override
  String get remOffsetsNeedOne => 'Wybierz co najmniej jedną opcję';

  @override
  String get formRemSection => 'Przypomnienia';

  @override
  String get formRemSwitch => 'Przypominaj o tej gwarancji';

  @override
  String formRemOffsets(String value) {
    return 'Przypomnij wcześniej: $value dni';
  }

  @override
  String detailRemRow(int count) {
    return 'Przypomnienia (nadchodzących: $count)';
  }

  @override
  String get detailRemOff => 'Przypomnienia o gwarancji: wyłączone';

  @override
  String get remBannerOff => 'Powiadomienia są wyłączone';

  @override
  String get remBannerEnable => 'Włącz';

  @override
  String get primerTitle => 'Otrzymuj przypomnienia na czas';

  @override
  String get primerBody =>
      'Smart Warranty może powiadomić Cię przed końcem gwarancji. Przypomnienia pozostają na tym urządzeniu.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty może powiadomić Cię, gdy nadejdzie termin przypomnienia. Przypomnienia pozostają na tym urządzeniu.';

  @override
  String get primerAllow => 'Zezwól';

  @override
  String get primerLater => 'Nie teraz';

  @override
  String get notifHiddenCustomBody =>
      'Masz przypomnienie. Otwórz aplikację, aby zobaczyć.';

  @override
  String get remAdd => 'Dodaj przypomnienie';

  @override
  String get remDeletedSnack => 'Usunięto przypomnienie';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Powtarza się co $days dnia',
      many: 'Powtarza się co $days dni',
      few: 'Powtarza się co $days dni',
      one: 'Powtarza się co $days dzień',
    );
    return '$_temp0';
  }

  @override
  String get remFormNewTitle => 'Nowe przypomnienie';

  @override
  String get remFormEditTitle => 'Edytuj przypomnienie';

  @override
  String get remFieldItem => 'Przedmiot';

  @override
  String get remFieldTitle => 'Tytuł';

  @override
  String get remFieldDate => 'Data';

  @override
  String get remFieldTime => 'Godzina';

  @override
  String get remFieldRepeat => 'Powtarzanie';

  @override
  String get remRepeatNone => 'Nie powtarzaj';

  @override
  String get remRepeatEveryN => 'Co kilka dni';

  @override
  String get remRepeatDaysField => 'Dni między przypomnieniami';

  @override
  String get remErrItem => 'Wybierz przedmiot';

  @override
  String get remNoItemsTitle => 'Najpierw dodaj rzecz';

  @override
  String get remNoItemsBody =>
      'Przypomnienie dotyczy rzeczy. Dodaj ją, a potem ustaw przypomnienie.';

  @override
  String get remErrTitle => 'Wpisz tytuł';

  @override
  String get remErrTitleLong => 'Maksymalnie 80 znaków';

  @override
  String get remErrDate => 'Wybierz datę';

  @override
  String get remErrPast => 'Wybierz dzisiejszą lub późniejszą datę';

  @override
  String get remErrRepeat => 'Wpisz liczbę od 1 do 365';

  @override
  String get scanReviewTitle => 'Sprawdź dane';

  @override
  String get scanDiscardTitle => 'Odrzucić zeskanowane dane?';

  @override
  String get scanReading => 'Odczytywanie paragonu…';

  @override
  String scanFoundCount(int count) {
    return 'Znaleziono danych: $count';
  }

  @override
  String get scanFromReceipt => 'Z paragonu';

  @override
  String get scanTapToEnter => '—  (dotknij, aby wpisać)';

  @override
  String scanReceiptSays(String value) {
    return 'Na paragonie: $value';
  }

  @override
  String get scanUseValue => 'Użyj';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'Ostatnio wpisano $duration dla $name';
  }

  @override
  String get scanNothingRead =>
      'Nie udało się odczytać tekstu z paragonu. Możesz wpisać dane ręcznie, zdjęcie jest dołączone.';

  @override
  String get scanRetake => 'Zrób ponownie';

  @override
  String get scanMoreDetails => 'Więcej szczegółów';

  @override
  String get scanZoomReceipt => 'Powiększ zdjęcie paragonu';

  @override
  String get quickAddScanCode => 'Skanuj kod';

  @override
  String get codeScanTitle => 'Skanuj kod';

  @override
  String get codeScanHint => 'Skieruj aparat na kod kreskowy lub kod QR';

  @override
  String get codeManual => 'Wpisz kod ręcznie';

  @override
  String get codeManualLabel => 'Kod';

  @override
  String get codeFlashTooltip => 'Lampa błyskowa';

  @override
  String get codeCameraError =>
      'Nie udało się uruchomić aparatu. Nadal możesz wpisać kod ręcznie.';

  @override
  String codeMatchTitle(String name) {
    return 'Masz już zapisane: $name';
  }

  @override
  String get codeUseAsSerial => 'Użyć jako numeru seryjnego?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'Kod wygląda jak numer seryjny: $serial';
  }

  @override
  String get codeNotSerial => 'Nie';

  @override
  String get codePrimerBody =>
      'Zezwolić na dostęp do aparatu, aby skanować kody? Nic nie opuszcza Twojego urządzenia.';

  @override
  String get codeDeniedBody =>
      'Nie przyznano dostępu do aparatu, więc nie można skanować kodów.';

  @override
  String get codeBlockedBody =>
      'Dostęp do aparatu jest wyłączony. Włącz go w ustawieniach systemu, aby skanować kody.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'Pełna ochrona Twoich rzeczy w domu';

  @override
  String get benefitItems => 'Nieograniczona liczba przedmiotów';

  @override
  String get benefitPdf => 'Raporty PDF dla ubezpieczyciela';

  @override
  String get benefitBackup => 'Kopie zapasowe ze zdjęciami i paragonami';

  @override
  String get benefitAppLock => 'Blokada aplikacji';

  @override
  String get benefitOcr => 'Nieograniczone skanowanie paragonów';

  @override
  String get benefitAttachments => 'Nieograniczona liczba plików na przedmiot';

  @override
  String get benefitCsv => 'Eksport do CSV';

  @override
  String get planYearly => 'Plan roczny';

  @override
  String get planMonthly => 'Plan miesięczny';

  @override
  String get planLifetime => 'Na zawsze';

  @override
  String pricePerYear(String price) {
    return '$price/rok';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/mies.';
  }

  @override
  String paywallSave(int percent) {
    return 'Oszczędzasz $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return 'Bezpłatny okres próbny: $days dni';
  }

  @override
  String get paywallTrialGeneric => 'Bezpłatny okres próbny';

  @override
  String paywallCtaTrialDays(int days) {
    return 'Wypróbuj bezpłatnie ($days dni)';
  }

  @override
  String get paywallCtaTrial => 'Wypróbuj bezpłatnie';

  @override
  String get paywallCtaBuy => 'Kup';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'Po $days dniach okresu próbnego subskrypcja odnawia się automatycznie za $price, dopóki nie zrezygnujesz. Możesz zrezygnować w dowolnej chwili w Google Play.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'Po okresie próbnym subskrypcja odnawia się automatycznie za $price, dopóki nie zrezygnujesz. Możesz zrezygnować w dowolnej chwili w Google Play.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. Odnawia się automatycznie, dopóki nie zrezygnujesz. Możesz zrezygnować w dowolnej chwili w Google Play.';
  }

  @override
  String get paywallLifetimeTerms =>
      'Płatność jednorazowa, bez automatycznego odnawiania.';

  @override
  String get paywallClose => 'Zamknij';

  @override
  String get paywallRestore => 'Przywróć zakupy';

  @override
  String get paywallTerms => 'Regulamin';

  @override
  String get paywallPrivacy => 'Prywatność';

  @override
  String get paywallOfferingError => 'Nie udało się wczytać planów.';

  @override
  String get paywallBuying => 'Przetwarzanie zakupu';

  @override
  String get paywallPending =>
      'Zakup oczekuje na realizację. Premium włączy się po jego zakończeniu.';

  @override
  String get paywallFailed =>
      'Zakup się nie powiódł. Spróbuj ponownie później.';

  @override
  String get paywallWelcomeTitle => 'Witamy w Premium';

  @override
  String get paywallContinue => 'Dalej';

  @override
  String get restoreDone => 'Przywrócono Premium.';

  @override
  String get restoreNone => 'Nie znaleziono zakupu do przywrócenia.';

  @override
  String get restoreFailed =>
      'Przywracanie się nie powiodło. Twoje dane nie zostały zmienione.';

  @override
  String get purchaseRestoreFailed =>
      'Nie udało się przywrócić zakupów. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get restoreBackupAction => 'Przywróć kopię zapasową';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Zobacz Premium';

  @override
  String itemsLimitTitle(int limit) {
    return 'Wykorzystano bezpłatne przedmioty: $limit/$limit';
  }

  @override
  String get itemsLimitBody =>
      'Przejdź na Premium, aby dodawać dowolną liczbę przedmiotów. Dotychczasowe pozostaną bez zmian.';

  @override
  String get settingsSecuritySection => 'Bezpieczeństwo';

  @override
  String get lockSettingTitle => 'Blokada aplikacji';

  @override
  String get lockAutoLockTitle => 'Blokuj po';

  @override
  String get lockTimeoutImmediate => 'Natychmiast';

  @override
  String get lockTimeout1m => '1 minucie';

  @override
  String get lockTimeout5m => '5 minutach';

  @override
  String get lockScreenTitle => 'Smart Warranty jest zablokowany';

  @override
  String get lockScreenBody =>
      'Użyj odcisku palca, twarzy lub blokady ekranu, aby otworzyć. Zawartość jest ukryta na ekranie ostatnich aplikacji.';

  @override
  String get lockUnlock => 'Odblokuj';

  @override
  String get lockAuthReasonUnlock => 'Odblokuj Smart Warranty';

  @override
  String get lockAuthReasonEnable => 'Potwierdź, aby włączyć blokadę aplikacji';

  @override
  String get lockAuthReasonDisable =>
      'Potwierdź, aby wyłączyć blokadę aplikacji';

  @override
  String get lockEnableTitle => 'Włącz blokadę aplikacji';

  @override
  String get lockEnableBody =>
      'Gdy blokada jest włączona, powiadomienia nie pokazują nazw przedmiotów. Blokada jedynie uniemożliwia innym osobom otwarcie aplikacji i nie dodaje szyfrowania.';

  @override
  String get lockEnableConfirm => 'Włącz';

  @override
  String get lockNoScreenLockTitle => 'Najpierw ustaw blokadę ekranu';

  @override
  String get lockNoScreenLockBody =>
      'Blokada aplikacji korzysta z blokady ekranu telefonu. Ustaw ją w ustawieniach systemu i spróbuj ponownie.';

  @override
  String get lockOpenSecuritySettings => 'Otwórz ustawienia zabezpieczeń';

  @override
  String get lockTurnedOffTitle => 'Blokada aplikacji wyłączona';

  @override
  String get lockTurnedOffBody =>
      'Telefon nie ma już blokady ekranu, więc blokada aplikacji została wyłączona. Ustaw blokadę ekranu, a potem włącz blokadę aplikacji ponownie w Ustawieniach.';

  @override
  String get settingsUpgradeShort => 'Ulepsz';

  @override
  String get settingsManageShort => 'Zarządzaj';

  @override
  String settingsFreeUsage(int used, int limit) {
    return 'Wykorzystano $used/$limit darmowych rzeczy';
  }

  @override
  String get backupLastToday => 'Dzisiaj';

  @override
  String backupLastDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia temu',
      many: '$count dni temu',
      few: '$count dni temu',
      one: '1 dzień temu',
    );
    return '$_temp0';
  }

  @override
  String get backupLastNever => 'Nigdy';

  @override
  String get settingsPremiumActive => 'Premium jest aktywne';

  @override
  String get settingsPremiumLifetime => 'Na zawsze';

  @override
  String settingsPremiumUntil(String date) {
    return 'Ważne do $date';
  }

  @override
  String get settingsAppearanceSection => 'Wygląd';

  @override
  String get settingsThemeTitle => 'Motyw';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get settingsComfortTitle => 'Widok komfortowy';

  @override
  String get settingsComfortHint =>
      'Większy tekst i przyciski, podpisy pod ikonami, prostsze karty.';

  @override
  String get settingsDynamicColorTitle => 'Kolory dynamiczne';

  @override
  String get settingsDynamicColorHint =>
      'Używaj koloru akcentu systemu. Wymaga Androida 12 lub nowszego. Kolory statusów gwarancji pozostają bez zmian.';

  @override
  String get comfortPreviewItemName => 'Pralka';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Pralnia';

  @override
  String get onboardingSkip => 'Pomiń';

  @override
  String get onboardingContinue => 'Dalej';

  @override
  String get onboardingStart => 'Zaczynamy';

  @override
  String get onboardingStep1Title => 'Wszystkie paragony w jednym miejscu';

  @override
  String get onboardingStep1Body =>
      'Fotografuj paragony i karty gwarancyjne i znajduj je w 2 sekundy';

  @override
  String get onboardingStep2Title => 'Nie przegap końca gwarancji';

  @override
  String get onboardingStep2Body =>
      'Przypomnienia na 30 i 7 dni przed oraz w dniu końca';

  @override
  String get onboardingStep3Title => 'Prywatnie na Twoim telefonie';

  @override
  String get onboardingStep3Body =>
      'Konto nie jest potrzebne. Paragony, numery seryjne i notatki są szyfrowane i zostają tylko na tym telefonie';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Krok $current z $total';
  }

  @override
  String get quickSetupTitle => 'Szybka konfiguracja';

  @override
  String get quickSetupSubtitle => 'Wybierz walutę i styl wyświetlania.';

  @override
  String get quickSetupCurrencyHint =>
      'Używana dla nowych pozycji i sum. Wybrana na podstawie Twojego języka.';

  @override
  String get onboardingStep1Note =>
      'Konto nie jest potrzebne · dane zostają na Twoim telefonie';

  @override
  String get onboardingStep2Note =>
      'Terminy przypomnień możesz zmienić w Ustawieniach';

  @override
  String get onboardingStep3Note =>
      'Zablokuj aplikację odciskiem palca lub twarzą';

  @override
  String get quickSetupBadge => 'Ostatni krok';

  @override
  String get quickSetupNote => 'Możesz to zmienić później w Ustawieniach';

  @override
  String get quickSetupPreview => 'Podgląd';

  @override
  String get settingsCurrencyTitle => 'Waluta';

  @override
  String get currencyPickerTitle => 'Wybierz walutę';

  @override
  String get currencySearchHint => 'Szukaj według kodu waluty';

  @override
  String get settingsBackupSection => 'Kopia i przenoszenie';

  @override
  String get settingsOrganizeSection => 'Porządkowanie';

  @override
  String get settingsBackupSub => 'Zapisz swoje rzeczy do pliku';

  @override
  String get settingsRestoreSub => 'Przywróć rzeczy z kopii zapasowej';

  @override
  String get settingsImportSub => 'Dodaj rzeczy z arkusza kalkulacyjnego';

  @override
  String get settingsExportSub =>
      'Zapisz listę rzeczy jako arkusz kalkulacyjny';

  @override
  String get backupTitle => 'Kopia zapasowa';

  @override
  String get restoreTitle => 'Przywracanie';

  @override
  String get backupStepContent => 'Zawartość';

  @override
  String get backupStepPassword => 'Hasło';

  @override
  String get backupStepSave => 'Zapis';

  @override
  String backupFreeWarning(int files) {
    return 'Ta kopia nie obejmie zdjęć i paragonów: $files. Paragony to Twój dowód przy zgłoszeniu gwarancyjnym. Premium tworzy kopię wszystkiego.';
  }

  @override
  String get backupThumbsOnly => 'Zachowaj tylko miniatury';

  @override
  String get backupTooLarge =>
      'Ta kopia ma ponad 2 GB. Zachowaj tylko miniatury, aby była mniejsza.';

  @override
  String get backupTooLargeThumbs =>
      'Ta kopia nadal przekracza 2 GB, bo paragony i dokumenty zachowują oryginały.';

  @override
  String get backupContinue => 'Dalej';

  @override
  String get backupPasswordLabel => 'Hasło';

  @override
  String get backupPasswordConfirm => 'Potwierdź hasło';

  @override
  String get backupPasswordShow => 'Pokaż hasło';

  @override
  String get backupPasswordHide => 'Ukryj hasło';

  @override
  String get backupPasswordHelp => 'Co najmniej 8 znaków';

  @override
  String get backupPasswordTooShort => 'Użyj co najmniej 8 znaków';

  @override
  String get backupPasswordMismatch => 'Hasła nie są takie same';

  @override
  String get backupStrengthWeak => 'Słabe';

  @override
  String get backupStrengthFair => 'Średnie';

  @override
  String get backupStrengthStrong => 'Silne';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty nie może odzyskać tego hasła. Zachowaj je w bezpiecznym miejscu.';

  @override
  String get backupPasswordSaved => 'Zapisałem hasło w bezpiecznym miejscu';

  @override
  String get backupNotEstimated => 'Nie oszacowano';

  @override
  String get backupMissingLength =>
      'Wpisz hasło o długości co najmniej 8 znaków.';

  @override
  String get backupMissingConfirm => 'Wpisz ponownie to samo hasło.';

  @override
  String get backupMissingTick => 'Zaznacz pole po zapisaniu hasła.';

  @override
  String get backupSaving => 'Tworzenie kopii zapasowej…';

  @override
  String backupProgress(int done, int total) {
    return '$done z $total';
  }

  @override
  String get backupPicking => 'Wybierz, gdzie zapisać plik';

  @override
  String get backupNotSavedTitle => 'Jeszcze nie zapisano';

  @override
  String get backupNotSavedBody =>
      'Kopia zapasowa jest gotowa, ale nie wybrano miejsca jej zapisu.';

  @override
  String get backupChooseLocation => 'Wybierz lokalizację';

  @override
  String get backupLeave => 'Wyjdź';

  @override
  String backupDoneTitle(int items) {
    return 'Zapisano przedmiotów: $items';
  }

  @override
  String get backupDoneTip =>
      'Przechowuj plik poza tym telefonem, np. na Dysku Google lub komputerze. Jeśli zgubisz telefon, nadal przywrócisz dane.';

  @override
  String backupDoneSkippedFields(int count) {
    return 'Nie udało się odczytać pól, pozostawiono je puste: $count';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    return 'Nie udało się odczytać plików, nie ma ich w kopii zapasowej: $count';
  }

  @override
  String get backupDone => 'Gotowe';

  @override
  String get backupFailedStorage =>
      'Za mało wolnego miejsca na kopię zapasową.';

  @override
  String get backupFailedGeneric => 'Nie udało się utworzyć kopii zapasowej.';

  @override
  String get backupTryAgain => 'Spróbuj ponownie';

  @override
  String get backupStopTitle => 'Zatrzymać tworzenie kopii?';

  @override
  String get backupStopBody => 'Niedokończony plik zostanie usunięty.';

  @override
  String get backupStopConfirm => 'Zatrzymaj';

  @override
  String get backupKeepGoing => 'Kontynuuj';

  @override
  String get backupContentHeading => 'Co zostanie zapisane?';

  @override
  String get backupStatItems => 'przedmioty';

  @override
  String get backupStatFiles => 'zdjęcia i dokumenty';

  @override
  String backupLastAt(String when) {
    return 'Ostatnia kopia: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'Mniejszy plik, około $size. Paragony zostają w pełnej wersji.';
  }

  @override
  String get backupEncryptedNote =>
      'Plik kopii jest szyfrowany hasłem, które ustawisz w następnym kroku.';

  @override
  String get backupPasswordHeading => 'Ustaw hasło do kopii zapasowej';

  @override
  String get backupBack => 'Wstecz';

  @override
  String get backupDoneBody =>
      'Zdjęcia i paragony są w pliku, zaszyfrowane Twoim hasłem.';

  @override
  String get backupDoneBodyNoFiles =>
      'Ten plik nie zawiera zdjęć ani paragonów. Jest zaszyfrowany Twoim hasłem.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return 'Przedmioty: $items · pliki: $files · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return 'Przedmioty: $items · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Wybierz plik kopii zapasowej (.swbackup), który chcesz przywrócić.';

  @override
  String get restoreChooseFile => 'Wybierz plik';

  @override
  String restorePasswordPrompt(String name) {
    return 'Wpisz hasło do pliku $name';
  }

  @override
  String get restoreOpen => 'Otwórz';

  @override
  String get restoreWrongPassword => 'Nieprawidłowe hasło';

  @override
  String get restoreErrCorrupted =>
      'Plik kopii zapasowej jest uszkodzony lub niekompletny. Nic na tym telefonie nie zostało zmienione.';

  @override
  String get restoreErrNotBackup =>
      'To nie jest kopia zapasowa Smart Warranty.';

  @override
  String get restoreErrNewer =>
      'Ta kopia została utworzona w nowszej wersji aplikacji. Zaktualizuj aplikację i spróbuj ponownie.';

  @override
  String get restoreNoFiles => 'Ta kopia nie zawiera zdjęć ani paragonów.';

  @override
  String get restoreThumbsOnly =>
      'Niektóre zdjęcia w tej kopii to tylko miniatury.';

  @override
  String get restoreUpdateExisting =>
      'Zaktualizuj posiadane przedmioty, jeśli kopia jest nowsza';

  @override
  String get restoreAction => 'Przywróć';

  @override
  String get restoring => 'Przywracanie…';

  @override
  String get restoreKeepOpenNote =>
      'Nie zamykaj aplikacji, dopóki przywracanie się nie zakończy.';

  @override
  String restoreDoneTitle(int added) {
    return 'Przywrócono przedmiotów: $added';
  }

  @override
  String restoreDoneSkipped(int count) {
    return 'Pominięto przedmioty, które już są: $count';
  }

  @override
  String restoreDoneReplaced(int count) {
    return 'Zaktualizowano przedmiotów: $count';
  }

  @override
  String restoreDoneFiles(int count) {
    return 'Nie udało się przywrócić plików: $count';
  }

  @override
  String restoreDamaged(int count) {
    return 'Nie można przywrócić uszkodzonych rekordów: $count';
  }

  @override
  String get restoreFailedStorage =>
      'Za mało wolnego miejsca na przywrócenie. Zwolnij miejsce na tym telefonie i spróbuj ponownie. Twoje dane nie zostały zmienione.';

  @override
  String get restoreRetryNote =>
      'Ostatnie przywracanie nie zostało ukończone. Twoje dane nie zostały zmienione. Wpisz hasło, aby spróbować ponownie.';

  @override
  String get restoreChooseOther => 'Wybierz inny plik';

  @override
  String get backupBannerTitle => 'Zrób kopię zapasową przedmiotów';

  @override
  String get backupBannerBody =>
      'Minęło ponad 30 dni. Zapisz kopię zapasową, aby utrata telefonu nie oznaczała utraty paragonów.';

  @override
  String get backupBannerAction => 'Utwórz kopię';

  @override
  String get backupBannerDismiss => 'Odrzuć';

  @override
  String get csvImportTitle => 'Import CSV';

  @override
  String get csvExportTitle => 'Eksport CSV';

  @override
  String get csvPickPrompt =>
      'Wybierz plik CSV. Kolumny zostaną dopasowane automatycznie, a potem możesz je poprawić.';

  @override
  String get csvPickAction => 'Wybierz plik';

  @override
  String get csvErrTooLarge => 'Plik jest większy niż 5 MB.';

  @override
  String get csvErrUnreadable => 'Nie udało się odczytać pliku.';

  @override
  String get csvErrEmpty => 'W pliku nie ma wierszy z danymi.';

  @override
  String csvFileSummary(int rows, int columns) {
    return 'Wiersze: $rows · kolumny: $columns';
  }

  @override
  String get csvAutoDetected => 'rozpoznano automatycznie';

  @override
  String get csvMapTitle => 'Dopasuj kolumny do pól Smart Warranty';

  @override
  String get csvMapSkip => 'Pomiń';

  @override
  String get csvMapUnrecognized => 'Nie rozpoznano';

  @override
  String get csvMapFileColumn => 'Kolumna w pliku';

  @override
  String get csvMapNameRequired =>
      'Dopasuj kolumnę do pola Nazwa, aby kontynuować';

  @override
  String get csvPreviewTitle => 'Podgląd pierwszego wiersza';

  @override
  String csvPreviewRow(int row) {
    return 'Wiersz $row';
  }

  @override
  String csvImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importuj $count wierszy',
      few: 'Importuj $count wiersze',
      one: 'Importuj $count wiersz',
    );
    return '$_temp0';
  }

  @override
  String get csvImportFailed => 'Nie udało się zaimportować. Nic nie dodano.';

  @override
  String csvOverLimitTitle(int count) {
    return 'Kolejne przedmioty ($count) wymagają Premium';
  }

  @override
  String get csvOverLimitBody =>
      'Plan bezpłatny mieści 25 przedmiotów. Przejdź na Premium, aby dodać resztę.';

  @override
  String get csvViewErrors => 'Pokaż wiersze z błędami';

  @override
  String get csvErrorsTitle => 'Wiersze z błędami';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Wiersz $row: $reasons';
  }

  @override
  String get csvShareErrors => 'Udostępnij';

  @override
  String get csvDone => 'Gotowe';

  @override
  String get csvRowDateInvalid => 'Nieprawidłowa data';

  @override
  String get csvRowPriceUnreadable => 'Nie można odczytać ceny';

  @override
  String get csvRowMonthsUnreadable =>
      'Nie można odczytać liczby miesięcy gwarancji';

  @override
  String get csvRowCategoryTooLong => 'Nazwa kategorii jest za długa';

  @override
  String get csvRowRoomTooLong => 'Nazwa pokoju jest za długa';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'Nazwa';

  @override
  String get csvFieldCategory => 'Kategoria';

  @override
  String get csvFieldRoom => 'Pokój';

  @override
  String get csvFieldBrand => 'Marka';

  @override
  String get csvFieldModel => 'Model';

  @override
  String get csvFieldSerial => 'Numer seryjny';

  @override
  String get csvFieldBarcode => 'Kod kreskowy';

  @override
  String get csvFieldPurchaseDate => 'Data zakupu';

  @override
  String get csvFieldPrice => 'Cena';

  @override
  String get csvFieldCurrency => 'Waluta';

  @override
  String get csvFieldRetailer => 'Sprzedawca';

  @override
  String get csvFieldInvoiceNo => 'Numer dokumentu';

  @override
  String get csvFieldWarrantyMonths => 'Gwarancja (mies.)';

  @override
  String get csvFieldWarrantyEnd => 'Koniec gwarancji';

  @override
  String get csvFieldStatus => 'Status';

  @override
  String get csvFieldNotes => 'Notatki';

  @override
  String get csvExportDelimiter => 'Separator';

  @override
  String get csvDelimComma => 'Przecinek ( , )';

  @override
  String get csvDelimSemicolon => 'Średnik ( ; )';

  @override
  String get csvExportHint =>
      'Użyj średnika, jeśli arkusz otwiera wszystko w jednej kolumnie.';

  @override
  String get csvExportAction => 'Eksportuj';

  @override
  String get csvExportFailed => 'Nie udało się wyeksportować pliku.';

  @override
  String get settingsVersionTitle => 'Wersja';

  @override
  String get diagnosticsTitle => 'Diagnostyka';

  @override
  String get diagnosticsScheduled => 'Zaplanowane przypomnienia';

  @override
  String get diagnosticsSchedulerError => 'Ostatni błąd harmonogramu';

  @override
  String get diagnosticsAppError => 'Ostatni błąd aplikacji';

  @override
  String get diagnosticsNone => 'Brak';

  @override
  String get diagnosticsDataSize => 'Rozmiar danych';

  @override
  String get galleryTitle => 'Galeria projektu';

  @override
  String get galleryItemFridge => 'Lodówka';

  @override
  String get galleryItemWasher => 'Pralka';

  @override
  String get galleryItemMicrowave => 'Kuchenka mikrofalowa';

  @override
  String get galleryItemFan => 'Wentylator stojący';

  @override
  String get galleryRoom => 'Kuchnia';

  @override
  String get galleryPaywallTitle => 'Limit 25 przedmiotów';

  @override
  String get galleryPaywallBody =>
      'Przejdź na Premium, aby dodawać dowolną liczbę.';

  @override
  String get galleryButtonSave => 'Zapisz';

  @override
  String get galleryButtonTonal => 'Tonalny';

  @override
  String get galleryButtonCancel => 'Anuluj';

  @override
  String get galleryButtonText => 'Tekstowy';

  @override
  String get galleryEmptyTitle => 'Brak przedmiotów';

  @override
  String get galleryEmptyBody =>
      'Dodaj pierwszy przedmiot, aby śledzić jego gwarancję.';

  @override
  String get galleryEmptyAction => 'Dodaj przedmiot';

  @override
  String get settingsSupportSection => 'Pomoc';

  @override
  String get feedbackTitle => 'Wyślij opinię';

  @override
  String get feedbackSubtitle => 'Napisz do nas, dołączając dane urządzenia';

  @override
  String get feedbackPreviewTitle => 'Podgląd wiadomości';

  @override
  String get feedbackPreviewNote =>
      'Wiadomość zawiera tylko te informacje. Twoje przedmioty nigdy nie są dołączane.';

  @override
  String feedbackDevice(String value) {
    return 'Urządzenie: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'Wersja aplikacji: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'Język: $value';
  }

  @override
  String get feedbackSend => 'Wyślij';

  @override
  String get feedbackSubject => 'Opinia o Smart Warranty';

  @override
  String feedbackNoMail(String email) {
    return 'Nie znaleziono aplikacji poczty. Adres skopiowano: $email';
  }

  @override
  String get rateTitle => 'Oceń aplikację';

  @override
  String get shareTitle => 'Poleć znajomemu';

  @override
  String shareText(String url) {
    return 'Trzymam gwarancje w Smart Warranty. Jest prywatna i działa offline: $url';
  }

  @override
  String get settingsLegalSection => 'Informacje prawne';

  @override
  String get privacyPolicyTitle => 'Polityka prywatności';

  @override
  String get termsTitle => 'Warunki korzystania';

  @override
  String get licensesTitle => 'Licencje open source';

  @override
  String get settingsDangerSection => 'Strefa zagrożenia';

  @override
  String get wipeTitle => 'Usuń wszystkie dane';

  @override
  String get wipeSubtitle =>
      'Wymaż wszystkie przedmioty, pliki i ustawienia na tym urządzeniu';

  @override
  String get wipeDialogTitle => 'Usunąć wszystkie dane?';

  @override
  String get wipeDialogBody =>
      'Wszystkie przedmioty, zdjęcia, dokumenty, przypomnienia i ustawienia na tym urządzeniu zostaną wymazane bez możliwości odzyskania. Pliki kopii zapasowych (.swbackup) i CSV, które już wyeksportowano, pozostaną tam, gdzie je zapisano. Plan Premium jest powiązany z kontem Google Play i nie zostanie naruszony.';

  @override
  String get wipeConfirmWord => 'USUŃ';

  @override
  String wipeTypePrompt(String word) {
    return 'Wpisz $word, aby potwierdzić';
  }

  @override
  String get wipeConfirmButton => 'Usuń wszystko';

  @override
  String get wipeRunning => 'Usuwanie…';

  @override
  String get wipeFailed =>
      'Nie udało się wymazać wszystkiego. Spróbuj ponownie.';

  @override
  String get wipeRetry => 'Spróbuj ponownie';

  @override
  String get actionRetry => 'Spróbuj ponownie';

  @override
  String get actionGoBack => 'Wróć';

  @override
  String get unreadableTitle => 'Utracono klucz szyfrowania';

  @override
  String get unreadableBody =>
      'Numerów seryjnych, numerów faktur, notatek i załączników nie można już odczytać. Wszystko inne można zachować.';

  @override
  String get unreadableAction => 'Zresetuj klucz';

  @override
  String get keyResetDialogTitle => 'Zresetować klucz szyfrowania?';

  @override
  String get keyResetDialogLost =>
      'Zostaną usunięte: numery seryjne, numery faktur, notatki, załączniki i wersje robocze.';

  @override
  String get keyResetDialogKept =>
      'Zostaną zachowane: nazwy, marki, modele, daty zakupu, ceny, daty gwarancji, przypomnienia, kategorie i pokoje.';

  @override
  String get keyResetFailed =>
      'Nie udało się zresetować klucza. Spróbuj ponownie.';

  @override
  String get keyResetBannerTitle => 'Klucz szyfrowania został zresetowany';

  @override
  String get keyResetBannerBody =>
      'Jeśli masz kopię zapasową, przywróć ją, aby odzyskać numery seryjne, notatki i załączniki.';

  @override
  String restoreDoneRepaired(int count) {
    return 'Przedmioty z odzyskanymi numerami seryjnymi, notatkami i plikami: $count';
  }

  @override
  String get dbUnavailableTitle => 'Nie można otworzyć danych';

  @override
  String get dbUnavailableBody =>
      'Twoje dane nadal są na tym telefonie, ale aplikacja nie mogła ich otworzyć. Uruchom aplikację ponownie, aby spróbować jeszcze raz.';

  @override
  String get dbUnavailableAction => 'Uruchom ponownie';

  @override
  String get keystoreStuckBody =>
      'Aplikacja nadal nie może odczytać klucza szyfrowania. Uruchom ponownie telefon i spróbuj jeszcze raz. Jeśli to nie pomoże, możesz zresetować klucz: numery seryjne, notatki i załączniki zostaną usunięte, a cała reszta zostanie zachowana.';

  @override
  String get dbMigrationFailedBody =>
      'Ta aktualizacja nie mogła otworzyć Twoich danych. Twoje dane są nadal bezpieczne na tym telefonie. Zaktualizuj aplikację ponownie, gdy pojawi się poprawka.';

  @override
  String dbCorruptBody(String date) {
    return 'Plik danych jest uszkodzony. Kopia z $date, utworzona przed ostatnią aktualizacją, nadal jest na tym telefonie.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Przywróć wcześniejszą kopię';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'Przywrócić kopię z $date?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'Przedmioty i pliki dodane po $date zostaną utracone. Aplikacja uruchomi się potem ponownie.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Przywróć i uruchom ponownie';

  @override
  String get dbCorruptNoCopyBody =>
      'Plik danych jest uszkodzony i nie można go otworzyć. Pozostaje na tym telefonie. Jeśli masz plik kopii zapasowej, możesz z niego przywrócić dane.';

  @override
  String get dbBackupRestoreAction => 'Przywróć z kopii zapasowej';

  @override
  String get dbBackupRestoreTitle => 'Przywrócić z kopii zapasowej?';

  @override
  String get dbBackupRestoreBody =>
      'Uszkodzone dane zostaną odłożone, nie usunięte. Aplikacja uruchomi się ponownie z pustymi danymi i otworzy Przywracanie, które odzyska tylko to, co zawiera kopia. Przygotuj plik .swbackup i jego hasło. Ustawienia takie jak język, wygląd i blokada aplikacji trzeba ustawić ponownie. Jeśli opuścisz Przywracanie, zaczniesz z pustymi danymi.';

  @override
  String get dbBackupRestoreConfirm => 'Kontynuuj i uruchom ponownie';

  @override
  String get settingsLanguageTitle => 'Język';

  @override
  String get settingsLanguageSystem => 'Domyślny systemowy';

  @override
  String get supportTitle => 'Wsparcie producenta';

  @override
  String get supportCall => 'Zadzwoń w sprawie gwarancji';

  @override
  String supportCallNumber(String phone) {
    return 'Zadzwoń pod $phone';
  }

  @override
  String get supportWebsite => 'Strona internetowa';

  @override
  String get supportEmailAction => 'Wyślij e-mail';

  @override
  String supportVerifiedOn(String date) {
    return 'Zweryfikowano $date';
  }

  @override
  String supportSource(String date) {
    return 'Katalog wsparcia Smart Warranty, zaktualizowano $date';
  }

  @override
  String get supportStale =>
      'Nie udało się pobrać nowszej wersji. Wyświetlane są zapisane dane.';

  @override
  String get supportNeedsBrand => 'Ten przedmiot nie ma jeszcze marki.';

  @override
  String supportNoBrand(String brand) {
    return 'Brak danych wsparcia dla $brand.';
  }

  @override
  String get supportNotPublished => 'Brak katalogu wsparcia dla tego kraju.';

  @override
  String get supportOffline =>
      'Nie udało się wczytać katalogu wsparcia. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get supportCountry => 'Kraj';

  @override
  String get supportCountryNeeded =>
      'Wybierz kraj, aby zobaczyć wsparcie producenta.';

  @override
  String supportCountryChange(String country) {
    return '$country · Zmień';
  }

  @override
  String get supportEditBrand => 'Edytuj markę';

  @override
  String get supportCountrySearch => 'Szukaj kraju';

  @override
  String get supportChooseCountry => 'Wybierz kraj';

  @override
  String get restoreStepFile => 'Plik';

  @override
  String get restoreStepReview => 'Przegląd';

  @override
  String get restorePreviewNew => 'Nowe przedmioty';

  @override
  String get restorePreviewExisting => 'Już istnieją';

  @override
  String get restorePreviewMissing => 'Brakujące lub uszkodzone pliki';

  @override
  String get restorePreviewKept => 'Pozostają bez zmian';

  @override
  String get restorePreviewUpdated => 'Aktualizowane, jeśli kopia jest nowsza';

  @override
  String get csvResultToAdd => 'Do dodania';

  @override
  String get csvDiscardTitle => 'Odrzucić niezapisane dane?';

  @override
  String get csvResultAdded => 'Dodane';

  @override
  String get csvResultDuplicates => 'Duplikaty';

  @override
  String get csvResultErrors => 'Błędy';

  @override
  String get csvExporting => 'Eksportowanie…';

  @override
  String get paywallLoading => 'Wczytywanie planów…';

  @override
  String get lockTimeoutNeedsLock =>
      'Włącz blokadę aplikacji, aby ustawić ten czas';

  @override
  String get reportsEmptyTitle => 'Brak danych do raportów';

  @override
  String get reportsEmptyBody =>
      'Dodaj przedmioty i ich ceny, aby zobaczyć łączną wartość i terminy końca gwarancji.';

  @override
  String get csvPickHint =>
      'Kolumna z nazwą jest wymagana. Przed zapisaniem zobaczysz podgląd.';

  @override
  String get wizardStepBasic => 'Podstawowe';

  @override
  String get wizardNext => 'Dalej';

  @override
  String get wizardBasicHint => 'Do zapisania wystarczą nazwa i gwarancja.';

  @override
  String get wizardAttachHint =>
      'Zdjęcie paragonu ułatwia reklamację gwarancyjną.';

  @override
  String get wizardOptionalHint => 'Opcjonalne. Możesz uzupełnić to później.';

  @override
  String get detailSectionEmpty => 'Brak informacji';

  @override
  String get detailSectionAdd => 'Dodaj';

  @override
  String get codeOpenExisting => 'Otwórz zapisany przedmiot';

  @override
  String get codeKeepCode => 'Mimo to użyj tego kodu';

  @override
  String get noWarrantyTitle => 'Brak okresu gwarancji';

  @override
  String get noWarrantyBody => 'Aplikacja nie przypomni Ci o tym przedmiocie.';

  @override
  String get noWarrantySave => 'Zapisz mimo to';

  @override
  String get fieldResponsible => 'Osoba odpowiedzialna';

  @override
  String get noResponsible => 'Nie przypisano';

  @override
  String get householdTitle => 'Domownicy';

  @override
  String get householdLocalNote =>
      'Zapisane tylko na tym telefonie, bez synchronizacji.';

  @override
  String get householdEmpty => 'Nie ma jeszcze domowników';

  @override
  String get householdEmptyBody =>
      'Dodaj domowników, aby wskazać, kto opiekuje się daną rzeczą.';

  @override
  String get householdAdd => 'Dodaj członka';

  @override
  String get newMemberTitle => 'Nowy domownik';

  @override
  String get editMemberTitle => 'Edytuj domownika';

  @override
  String get memberRoleLabel => 'Rola (opcjonalnie)';

  @override
  String get errRoleTooLong => 'Rola może mieć najwyżej 40 znaków';

  @override
  String get csvRowMemberTooLong => 'Nazwa osoby odpowiedzialnej jest za długa';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przedmiotu straci osobę odpowiedzialną.',
      many: '$count przedmiotów straci osobę odpowiedzialną.',
      few: '$count przedmioty stracą osobę odpowiedzialną.',
      one: '$count przedmiot straci osobę odpowiedzialną.',
      zero: 'Żaden przedmiot nie zostanie zmieniony.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Dodaj przedłużoną gwarancję';

  @override
  String get coverageAddReturn => 'Dodaj termin zwrotu';

  @override
  String get coverageKindExtended => 'Przedłużona gwarancja';

  @override
  String get coverageKindReturn => 'Termin zwrotu';

  @override
  String get coverageNameLabel => 'Nazwa (opcjonalnie)';

  @override
  String get coverageStartLabel => 'Data rozpoczęcia';

  @override
  String get coverageEndLabel => 'Data zakończenia';

  @override
  String get coverageReturnEndLabel => 'Zwrot do dnia';

  @override
  String get coverageProviderLabel => 'Dostawca (opcjonalnie)';

  @override
  String get coverageCostLabel => 'Koszt (opcjonalnie)';

  @override
  String coverageDaysChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return '$_temp0';
  }

  @override
  String coverageMonthsChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miesiąca',
      many: '$count miesięcy',
      few: '$count miesiące',
      one: '$count miesiąc',
    );
    return '$_temp0';
  }

  @override
  String coverageUntil(String date) {
    return 'Do $date';
  }

  @override
  String get coverageStateActive => 'Aktywna';

  @override
  String get coverageStateEnded => 'Zakończona';

  @override
  String get coverageStateUpcoming => 'Jeszcze nie rozpoczęta';

  @override
  String get errCoverageEndRequired => 'Wybierz datę zakończenia';

  @override
  String get errCoverageEndBeforeStart =>
      'Data zakończenia jest wcześniejsza niż data rozpoczęcia';

  @override
  String errTooManyCoverages(int max) {
    return 'Maksymalnie $max ochron na przedmiot';
  }

  @override
  String get errReturnWindowDuplicate => 'Ten przedmiot ma już termin zwrotu';

  @override
  String get detailSectionCoverage => 'Inna ochrona';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zostało $days dnia na zwrot',
      many: 'Zostało $days dni na zwrot',
      few: 'Zostały $days dni na zwrot',
      one: 'Został $days dzień na zwrot',
      zero: 'Ostatni dzień na zwrot',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item można zwrócić do $date.';
  }

  @override
  String get notifHiddenReturnBody =>
      'Termin zwrotu wkrótce się kończy. Otwórz aplikację, aby zobaczyć.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'Udostępnione pliki';

  @override
  String sharedCount(int count) {
    return 'Pliki: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'Pominięte pliki: $count.';
  }

  @override
  String get sharedLimits =>
      'Maksymalnie 10 obrazów lub plików PDF naraz, każdy do 25 MB.';

  @override
  String get sharedCreate => 'Utwórz nowy przedmiot';

  @override
  String get sharedAttach => 'Dołącz do istniejącego przedmiotu';

  @override
  String get sharedPickItem => 'Wybierz przedmiot';

  @override
  String get sharedAttachAction => 'Dołącz';

  @override
  String get sharedWaiting =>
      'Udostępnione pliki czekają. Pojawią się, gdy skończysz tutaj.';

  @override
  String sharedAttached(String name, int count) {
    return 'Pliki dołączone do $name: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'Dołączone pliki: $saved z $total';
  }

  @override
  String get sweepTitle => 'Dodawaj pokój po pokoju';

  @override
  String get sweepHint => 'Obejdź dom i fotografuj przedmioty jeden po drugim';

  @override
  String get sweepPickRoom => 'W którym pokoju jesteś?';

  @override
  String get sweepNext => 'Następny przedmiot';

  @override
  String sweepAdded(int count) {
    return 'Dodane przedmioty: $count';
  }

  @override
  String sweepMissing(int count) {
    return 'Przedmioty bez gwarancji: $count. Uzupełnij ją, aby dostać przypomnienie przed jej końcem.';
  }

  @override
  String get sweepHome => 'Przejdź do ekranu Start';

  @override
  String get sweepAnotherRoom => 'Dodaj kolejny pokój';

  @override
  String get sameReceiptTitle => 'Dodaj przedmiot z tego paragonu';

  @override
  String sameReceiptPriceOf(String name) {
    return 'Cena: $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'To może być suma z paragonu. Zmień ją na cenę samego przedmiotu.';

  @override
  String get scanLabelAction => 'Skanuj etykietę urządzenia';

  @override
  String get readAgainAction => 'Odczytaj ponownie';

  @override
  String get readSheetTitle => 'Znalezione dane';

  @override
  String get readCheckHint =>
      'Porównaj każdy kod z oryginałem: 0 i O oraz 1 i I łatwo pomylić.';

  @override
  String readCurrentValue(String value) {
    return 'Zapisane: $value';
  }

  @override
  String get readReceiptTotal => 'Suma z paragonu';

  @override
  String get readApply => 'Zastosuj';

  @override
  String get readNothing =>
      'Nie udało się odczytać żadnych danych. Najlepiej działa ostre zdjęcie z bliska.';

  @override
  String get readNothingNew => 'Nic nowego: te dane są już zapisane.';

  @override
  String get missingLabel => 'Brakuje';

  @override
  String get missingWarranty => 'Bez gwarancji';

  @override
  String get missingReceipt => 'Bez paragonu';

  @override
  String get missingPhoto => 'Bez zdjęcia';

  @override
  String get missingSerial => 'Bez numeru seryjnego';

  @override
  String healthScore(int percent) {
    return 'Dane kompletne w $percent%';
  }

  @override
  String healthNoWarranty(int count) {
    return 'Przedmioty bez gwarancji: $count';
  }

  @override
  String healthNoReceipt(int count) {
    return 'Przedmioty bez paragonu: $count';
  }

  @override
  String healthNoPhoto(int count) {
    return 'Przedmioty bez zdjęcia: $count';
  }

  @override
  String get digestTitle => 'Podsumowanie miesiąca';

  @override
  String digestExpiring(int count, int days) {
    return 'Gwarancje kończące się w ciągu $days dni: $count';
  }

  @override
  String digestIncomplete(int count) {
    return 'Przedmioty z niepełnymi danymi: $count';
  }

  @override
  String get digestBackup => 'Brak kopii zapasowej od ponad 30 dni';

  @override
  String get setDigest => 'Podsumowanie miesięczne';

  @override
  String get setDigestHint =>
      '1. dnia miesiąca, pomijane, gdy nie ma o czym informować';

  @override
  String get checkupTitle => 'Sprawdź przed końcem gwarancji';

  @override
  String get checkupOk => 'W porządku';

  @override
  String get checkupProblem => 'Problem';

  @override
  String get checkupAllGood => 'Wszystko w porządku';

  @override
  String get checkupHint => 'Odpowiedz na wszystkie punkty, aby zakończyć.';

  @override
  String get checkupClaim => 'Skorzystaj z gwarancji';

  @override
  String get checkupContactSeller =>
      'Skontaktuj się ze sklepem, w którym kupiono przedmiot, i zabierz posiadane dokumenty zakupu.';

  @override
  String get checkupDisclaimer =>
      'To wskazówki do samodzielnego sprawdzenia. Nie zastępują serwisanta ani warunków gwarancji producenta. Nie otwieraj urządzenia.';

  @override
  String get checkupAllGoodSnack => 'Wszystko wygląda dobrze';

  @override
  String get notifActionCheck => 'Sprawdź';

  @override
  String get checkScreen => 'Ekran nie ma martwych pikseli, linii ani plam';

  @override
  String get checkTvSpeakers => 'Głośniki grają czysto, bez trzasków';

  @override
  String get checkTvPorts => 'Porty HDMI i USB wykrywają urządzenia';

  @override
  String get checkTvWifi => 'Wi-Fi nie traci połączenia';

  @override
  String get checkTvRemote => 'Pilot i przyciski działają';

  @override
  String get checkTouch => 'Dotyk reaguje w każdym rogu';

  @override
  String get checkBattery =>
      'Bateria nie rozładowuje się szybko i nie jest spuchnięta';

  @override
  String get checkCharging => 'Ładowanie przebiega stabilnie';

  @override
  String get checkSoundAndCamera => 'Głośnik, mikrofon i aparat działają';

  @override
  String get checkKeyboard => 'Klawiatura i touchpad działają';

  @override
  String get checkLaptopPorts => 'Ładowanie i wszystkie porty działają';

  @override
  String get checkLaptopHeat =>
      'Wentylator jest cichy, a sprzęt się nie przegrzewa';

  @override
  String get checkCooling => 'Chłodzi szybko i równomiernie';

  @override
  String get checkDripping => 'Z jednostki wewnętrznej nie kapie woda';

  @override
  String get checkNoise => 'Nie ma nietypowych dźwięków ani drgań';

  @override
  String get checkSmell => 'Nie ma nietypowego zapachu';

  @override
  String get checkAcRemote => 'Pilot i wszystkie tryby działają';

  @override
  String get checkWashCycle =>
      'Pranie, płukanie i wirowanie przebiegają do końca';

  @override
  String get checkWaterLeak => 'Nie ma wycieku wody';

  @override
  String get checkDoorSeal => 'Drzwi i uszczelka dobrze się domykają';

  @override
  String get checkControls => 'Przyciski i panel sterowania działają';

  @override
  String get checkFridgeCold => 'Lodówka i zamrażarka są wystarczająco zimne';

  @override
  String get checkFrost => 'Nie zbiera się nadmiernie woda ani szron';

  @override
  String get checkLightAndPanel => 'Oświetlenie i panel sterowania działają';

  @override
  String get checkLikeNew => 'Działa tak dobrze, jak nowy przedmiot';

  @override
  String get checkDamage => 'Nic nie jest pęknięte, luźne ani wygięte';

  @override
  String get checkMovingParts => 'Przyciski, zamki i ruchome części działają';

  @override
  String get checkUnusualSigns =>
      'Nie ma nietypowych dźwięków, zapachu ani ciepła';

  @override
  String get checkAccessories => 'Dołączone akcesoria nadal działają';

  @override
  String get claimTitle => 'Coś się zepsuło?';

  @override
  String claimRow(String status) {
    return 'Zgłoszenie gwarancyjne: $status';
  }

  @override
  String get claimStatusDraft => 'Niewysłane';

  @override
  String get claimStatusSubmitted => 'Wysłane';

  @override
  String get claimStatusResolved => 'Zakończone';

  @override
  String get claimStatusRejected => 'Odrzucone';

  @override
  String get claimCoverTitle => 'Czy gwarancja jeszcze obowiązuje?';

  @override
  String get claimCoverOwn => 'Objęte własną gwarancją';

  @override
  String claimReturnOpen(String date) {
    return 'Zwrot możliwy do $date';
  }

  @override
  String get claimPapersTitle => 'Dokumenty';

  @override
  String get claimPaperHave => 'Jest';

  @override
  String get claimPaperMissing => 'Brak';

  @override
  String get claimContactTitle => 'Kontakt';

  @override
  String claimContactSeller(String retailer) {
    return 'Kupiono w $retailer';
  }

  @override
  String get claimFaultTitle => 'Co nie działa';

  @override
  String get claimFaultHint => 'Opisz usterkę i kiedy występuje';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Zdjęcia usterki ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Dodaj zdjęcie';

  @override
  String get kindFaultPhoto => 'Zdjęcie usterki';

  @override
  String get claimRecordTitle => 'Zapisz zgłoszenie';

  @override
  String get claimFieldStatus => 'Status';

  @override
  String get claimFieldDate => 'Data wysłania';

  @override
  String get claimFieldReference => 'Numer zgłoszenia';

  @override
  String get claimFollowUp => 'Przypomnij mi o sprawdzeniu';

  @override
  String get claimFollowUpDate => 'Data przypomnienia';

  @override
  String get claimFollowUpTitle => 'Sprawdzić zgłoszenie gwarancyjne';

  @override
  String get claimMarkSent => 'Oznacz jako wysłane';

  @override
  String get claimSaved => 'Zapisano';

  @override
  String get claimClosedSnack => 'Zgłoszenie zamknięte';

  @override
  String get claimDelete => 'Usuń zgłoszenie';

  @override
  String get claimDeleteConfirm => 'Usunąć to zgłoszenie i zdjęcia usterki?';

  @override
  String claimCheckFailed(String text) {
    return 'Nie w porządku: $text';
  }

  @override
  String get claimPackTitle => 'Dokumenty zgłoszenia gwarancyjnego';

  @override
  String get claimPackAction => 'Eksportuj dokumenty';

  @override
  String get claimPackMainWarranty => 'Gwarancja główna';

  @override
  String get claimPackWarning =>
      'Ten plik zawiera numer seryjny, paragon i zdjęcia usterki. Udostępniaj go tylko producentowi lub sklepowi.';

  @override
  String get claimPackSave => 'Zapisz na urządzeniu';

  @override
  String get claimLookup => 'Sprawdź gwarancję na stronie producenta';

  @override
  String get claimLookupHint => 'Numer seryjny zostanie skopiowany';

  @override
  String get serviceTitle => 'Historia serwisowa';

  @override
  String serviceRow(int count) {
    return 'Historia serwisowa ($count)';
  }

  @override
  String get serviceEmptyTitle => 'Brak napraw';

  @override
  String get serviceEmptyBody =>
      'Zapisz naprawę, aby zachować jej datę, koszt i rachunek przy tym przedmiocie.';

  @override
  String get repairTitle => 'Naprawa';

  @override
  String get repairAdd => 'Dodaj naprawę';

  @override
  String get repairFieldDate => 'Data naprawy';

  @override
  String get repairFieldDescription => 'Co zrobiono';

  @override
  String get repairDescriptionHint => 'Na przykład: wymieniono płytę zasilacza';

  @override
  String get repairErrDescription => 'Opisz, co zrobiono';

  @override
  String get repairMoreDetails => 'Dodaj szczegóły';

  @override
  String get repairFieldProvider => 'Naprawił';

  @override
  String get repairFieldCost => 'Koszt';

  @override
  String get repairFieldWarrantyEnd => 'Gwarancja na naprawę do';

  @override
  String get repairErrWarrantyEnd =>
      'Nie może być wcześniejsza niż data naprawy';

  @override
  String repairWarrantyUntil(String date) {
    return 'Gwarancja na naprawę do $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count z $max';
  }

  @override
  String get repairAddBill => 'Dodaj rachunek';

  @override
  String get repairSaved => 'Zapisano naprawę';

  @override
  String get repairDelete => 'Usuń naprawę';

  @override
  String get repairDeleteConfirm => 'Usunąć tę naprawę i jej rachunki?';

  @override
  String get claimRecordRepairTitle => 'Zapisać naprawę?';

  @override
  String get claimRecordRepairBody =>
      'Zachowaj datę, koszt i rachunek tej naprawy przy przedmiocie.';

  @override
  String get claimRecordRepairSkip => 'Nie teraz';

  @override
  String get notifRepairTitle => 'Gwarancja na naprawę wkrótce się kończy';

  @override
  String get notifRepairTitleToday => 'Gwarancja na naprawę kończy się dziś';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: naprawa jest objęta gwarancją do $date.';
  }

  @override
  String get repairRemindPro => 'Włącz przypomnienia w Premium';

  @override
  String get benefitMaintenance => 'Nieograniczone plany konserwacji';

  @override
  String get maintTitle => 'Konserwacja';

  @override
  String maintRow(int count) {
    return 'Konserwacja ($count)';
  }

  @override
  String get maintSuggestRow => 'Zobacz, co trzeba robić regularnie';

  @override
  String get maintSuggestHint => 'Sugestie – możesz je zmienić';

  @override
  String get maintAdd => 'Dodaj';

  @override
  String get maintAddOwn => 'Dodaj inne zadanie';

  @override
  String maintAdded(String title) {
    return 'Dodano: $title';
  }

  @override
  String get maintEmptyTitle => 'Brak zaplanowanej konserwacji';

  @override
  String get maintEmptyBody =>
      'Dodaj powtarzające się zadanie, na przykład czyszczenie lub kontrolę.';

  @override
  String get maintRecordDate => 'Data wykonania';

  @override
  String get maintRecordPlace => 'Wykonawca';

  @override
  String get maintRecordDelete => 'Usuń wpis o konserwacji';

  @override
  String get maintRecordDeleteConfirm =>
      'Usunąć ten wpis o konserwacji? Plan pozostanie.';

  @override
  String get taskAcFilter => 'Wyczyść filtr powietrza';

  @override
  String get taskAcService => 'Pełny serwis klimatyzatora';

  @override
  String get taskWaterFilter => 'Wymień filtr wody';

  @override
  String get taskWaterTank => 'Wyczyść zbiornik na wodę';

  @override
  String get taskWasherDrum => 'Wyczyść bęben';

  @override
  String get taskWasherFilter => 'Wyczyść filtr odpływowy';

  @override
  String get taskFridgeSeal => 'Wyczyść uszczelkę drzwi';

  @override
  String get taskFridgeCoil => 'Wyczyść skraplacz';

  @override
  String get taskTyres => 'Sprawdź opony';

  @override
  String get taskVehicleService => 'Okresowy przegląd pojazdu';

  @override
  String get taskLaptopVents => 'Wyczyść otwory wentylacyjne';

  @override
  String get calendarAdd => 'Dodaj do kalendarza';

  @override
  String calendarEventTitle(String item) {
    return '$item: koniec gwarancji';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => 'Automatyczna kopia zapasowa nie działa';

  @override
  String get notifAutoBackupBodyAction =>
      'Otwórz aplikację, aby ponownie wybrać folder kopii zapasowych lub wpisać hasło kopii zapasowej.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'Od 3 dni nie udało się zapisać żadnej kopii zapasowej. Otwórz aplikację, aby sprawdzić folder kopii zapasowych.';

  @override
  String get benefitAutoBackup => 'Automatyczne kopie zapasowe, kilka wersji';

  @override
  String get autoBackupTitle => 'Automatyczna kopia zapasowa';

  @override
  String get autoBackupRowOff => 'Sama zapisuje kopie w wybranym folderze';

  @override
  String get autoBackupRowPaused => 'Wstrzymana';

  @override
  String get autoBackupRowNotWorking => 'Nie działa';

  @override
  String get autoBackupIntro =>
      'Smart Warranty zapisuje zaszyfrowaną kopię zapasową w wybranym folderze, codziennie lub co tydzień, gdy dane się zmieniły. Bez Twojego hasła nikt nie otworzy tych plików.';

  @override
  String get autoBackupPausedTitle =>
      'Wstrzymana po zresetowaniu klucza szyfrowania';

  @override
  String get autoBackupPausedBody =>
      'Kopie, które są już w folderze, nadal zawierają Twoje zdjęcia i paragony. Jeśli ich potrzebujesz, najpierw przywróć jedną z nich: nowe kopie będą wypierać stare.';

  @override
  String get autoBackupResume => 'Wznów tworzenie kopii';

  @override
  String get autoBackupNoPremiumTitle => 'Wstrzymana, bo Premium wygasło';

  @override
  String get autoBackupNoPremiumBody =>
      'Folder, hasło i zapisane kopie zostają zachowane. Automatyczne kopie ruszą ponownie, gdy odnowisz Premium.';

  @override
  String get autoBackupFolderLostTitle =>
      'Brak dostępu do folderu kopii zapasowych';

  @override
  String get autoBackupFolderLostBody =>
      'Aplikacja nie ma już dostępu do folderu albo folder został usunięty. Wybierz folder ponownie. Hasło pozostaje to samo.';

  @override
  String get autoBackupKeyLostTitle => 'Ustaw ponownie hasło kopii zapasowej';

  @override
  String get autoBackupKeyLostBody =>
      'Ten telefon nie przechowuje już klucza automatycznych kopii zapasowych. Ustaw hasło ponownie, aby kontynuować.';

  @override
  String get autoBackupFailingBody =>
      'Od kilku dni nie udało się zapisać żadnej kopii. Sprawdź, czy folder nadal istnieje i ma wolne miejsce, a potem utwórz kopię teraz.';

  @override
  String get autoBackupRetrying =>
      'Nie udało się zapisać ostatniej kopii. Aplikacja spróbuje ponownie sama.';

  @override
  String get autoBackupOnDeviceTitle =>
      'Kopie zapasowe są na tym samym telefonie';

  @override
  String get autoBackupOnDeviceBody =>
      'Jeśli telefon zginie lub się zepsuje, przepadną razem z nim. Wybierz folder na karcie pamięci albo taki, który inna aplikacja synchronizuje z chmurą, albo co jakiś czas zapisz kopię w innym miejscu.';

  @override
  String autoBackupVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kopii w folderze',
      many: '$count kopii w folderze',
      few: '$count kopie w folderze',
      one: '1 kopia w folderze',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupNow => 'Utwórz kopię teraz';

  @override
  String get autoBackupRunning => 'Tworzenie kopii…';

  @override
  String get autoBackupSaved => 'Kopia zapisana';

  @override
  String get autoBackupUpToDate => 'Kopia jest już aktualna';

  @override
  String get autoBackupBusy =>
      'Trwa inne tworzenie kopii lub przywracanie. Spróbuj ponownie za chwilę.';

  @override
  String get autoBackupFailed => 'Nie udało się zapisać kopii';

  @override
  String get autoBackupOptions => 'Harmonogram i zawartość';

  @override
  String get autoBackupFrequency => 'Częstotliwość';

  @override
  String get autoBackupDaily => 'Codziennie';

  @override
  String get autoBackupWeekly => 'Co tydzień';

  @override
  String get autoBackupKeep => 'Liczba przechowywanych kopii';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'Około $size na kopię × $count';
  }

  @override
  String get autoBackupFolderSection => 'Folder i hasło';

  @override
  String get autoBackupFolder => 'Folder';

  @override
  String get autoBackupChangeFolderTitle => 'Zmienić folder?';

  @override
  String get autoBackupChangeFolderBody =>
      'Kopie w obecnym folderze tam zostaną. Aplikacja zapisze pełną kopię w nowym folderze.';

  @override
  String get autoBackupChooseFolder => 'Wybierz folder';

  @override
  String get autoBackupCheckPassword => 'Sprawdź hasło';

  @override
  String get autoBackupCheckRight => 'Hasło jest poprawne';

  @override
  String get autoBackupCheckWrong => 'To nie jest hasło kopii zapasowej';

  @override
  String get autoBackupChangePassword => 'Zmień hasło';

  @override
  String get autoBackupChangePasswordNote =>
      'Nowe hasło dotyczy kopii tworzonych od teraz. Kopie, które są już w folderze, nadal otwiera stare hasło.';

  @override
  String get autoBackupPasswordChanged => 'Hasło zmienione';

  @override
  String get autoBackupOffTitle => 'Wyłączyć automatyczną kopię zapasową?';

  @override
  String get autoBackupOffBody =>
      'Zapisane kopie zostaną w folderze. Aby włączyć ją ponownie, trzeba będzie znów ustawić hasło i wybrać folder.';

  @override
  String get autoBackupOffConfirm => 'Wyłącz';

  @override
  String get autoBackupFolderHeading => 'Wybierz, gdzie mają trafiać kopie';

  @override
  String get autoBackupFolderHintOwn =>
      'Utwórz lub wybierz osobny folder, na przykład Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'Aby kopie przetrwały utratę telefonu, wybierz folder na karcie pamięci albo taki, który inna aplikacja synchronizuje z chmurą.';

  @override
  String get backupBannerBodyOnDevice =>
      'Automatyczne kopie zapasowe są zapisane na tym telefonie. Zapisz jeszcze jedną kopię w innym miejscu.';

  @override
  String get autoBackupNoticeBody =>
      'Nowe kopie nie są zapisywane, dopóki tego nie sprawdzisz.';

  @override
  String get autoBackupInvite => 'Włącz automatyczną kopię zapasową';

  @override
  String get diagnosticsAutoBackupError => 'Błąd automatycznej kopii zapasowej';

  @override
  String get ownershipTitle => 'Koszt posiadania';

  @override
  String get ownershipLocked =>
      'Zobacz w Premium, ile naprawdę kosztują Twoje rzeczy';

  @override
  String get ownershipOpen => 'Zobacz szczegóły';

  @override
  String get ownershipSpent => 'Łącznie wydano';

  @override
  String get ownershipPurchase => 'Zakup';

  @override
  String ownershipPerYear(String amount) {
    return '$amount rocznie';
  }

  @override
  String get ownershipByYear => 'Wydatki według roku';

  @override
  String get ownershipByCategory => 'Wydatki według kategorii';

  @override
  String get ownershipNoDate => 'Bez daty';

  @override
  String ownershipCovered(String percent) {
    return '$percent wartości zakupu jest nadal na gwarancji';
  }

  @override
  String get ownershipItems => 'Przedmioty według kosztu rocznego';

  @override
  String get ownershipEstimate => 'Szacowana obecna wartość';

  @override
  String get ownershipEstimateNote =>
      'Szacunek, który równomiernie obniża cenę przez okres użytkowania kategorii. To nie jest wycena.';

  @override
  String ownershipUndated(String items) {
    return 'Nie oszacowano: $items bez daty zakupu';
  }

  @override
  String get ownershipLifetimes => 'Okres użytkowania przedmiotów';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roku',
      many: '$count lat',
      few: '$count lata',
      one: '$count rok',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'Naprawy kosztowały $percent ceny zakupu. Porównaj z ceną nowego.';
  }

  @override
  String get benefitOwnership =>
      'Koszt posiadania: naprawy, konserwacja i wartość';
}
