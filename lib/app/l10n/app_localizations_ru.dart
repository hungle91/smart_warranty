// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Главная';

  @override
  String get homeEmpty => 'Вещей пока нет';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get categoriesAndRooms => 'Категории и комнаты';

  @override
  String get categoriesTab => 'Категории';

  @override
  String get roomsTab => 'Комнаты';

  @override
  String get unnamedItem => 'Без названия';

  @override
  String get uncategorized => 'Без категории';

  @override
  String get createNew => 'Создать';

  @override
  String get searchHint => 'Поиск';

  @override
  String get noResults => 'Ничего не найдено';

  @override
  String get actionRename => 'Переименовать';

  @override
  String get actionHide => 'Скрыть';

  @override
  String get actionUnhide => 'Показать';

  @override
  String get actionDelete => 'Удалить';

  @override
  String get actionCancel => 'Отмена';

  @override
  String get actionSave => 'Сохранить';

  @override
  String get hiddenBadge => 'Скрыто';

  @override
  String get newCategoryTitle => 'Новая категория';

  @override
  String get newRoomTitle => 'Новая комната';

  @override
  String get renameTitle => 'Переименовать';

  @override
  String get nameLabel => 'Название';

  @override
  String get errNameRequired => 'Укажите название';

  @override
  String get errNameTooLong => 'Название не должно быть длиннее 40 символов';

  @override
  String get errNameDuplicate => 'Такое название уже есть';

  @override
  String get errGeneric => 'Что-то пошло не так. Повторите попытку.';

  @override
  String deleteTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вещи будут перемещены в «Без категории».',
      many: '$count вещей будут перемещены в «Без категории».',
      few: '$count вещи будут перемещены в «Без категории».',
      one: '$count вещь будет перемещена в «Без категории».',
      zero: 'Это не затронет ни одной вещи.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'Телевизор';

  @override
  String get catMobile => 'Телефон';

  @override
  String get catLaptop => 'Компьютер';

  @override
  String get catAirConditioner => 'Кондиционер';

  @override
  String get catWashingMachine => 'Стиральная машина';

  @override
  String get catRefrigerator => 'Холодильник';

  @override
  String get catWaterPurifier => 'Очиститель воды';

  @override
  String get catVehicle => 'Транспорт';

  @override
  String get catElectrical => 'Электрика / инвертор';

  @override
  String get catFurniture => 'Мебель';

  @override
  String get catTools => 'Инструменты';

  @override
  String get catJewelry => 'Украшения';

  @override
  String get catOther => 'Другое';

  @override
  String get roomLiving => 'Гостиная';

  @override
  String get roomBedroom => 'Спальня';

  @override
  String get roomKitchen => 'Кухня';

  @override
  String get roomBathroom => 'Ванная';

  @override
  String get roomOffice => 'Домашний кабинет';

  @override
  String get roomGarage => 'Гараж';

  @override
  String get roomBalcony => 'Балкон';

  @override
  String get itemFormNewTitle => 'Добавить вещь';

  @override
  String get itemFormEditTitle => 'Изменить вещь';

  @override
  String get closeTooltip => 'Закрыть';

  @override
  String get fieldName => 'Название вещи';

  @override
  String get requiredMark => 'обязательно';

  @override
  String get fieldCategory => 'Категория';

  @override
  String get fieldRoom => 'Комната';

  @override
  String get sectionPurchase => 'Покупка';

  @override
  String get fieldPurchaseDate => 'Дата покупки';

  @override
  String get fieldPrice => 'Цена';

  @override
  String get fieldCurrency => 'Валюта';

  @override
  String get fieldRetailer => 'Магазин';

  @override
  String get sectionWarranty => 'Гарантия';

  @override
  String get modeMonths => 'Месяцы';

  @override
  String get modeUntil => 'Дата окончания';

  @override
  String get fieldMonths => 'Месяцы';

  @override
  String get monthsSuffix => 'мес.';

  @override
  String get fieldExpiryDate => 'Гарантия действует до';

  @override
  String warrantyExpires(String date) {
    return 'Действует до: $date';
  }

  @override
  String get sectionProduct => 'Сведения о товаре';

  @override
  String get fieldBrand => 'Бренд';

  @override
  String get fieldModel => 'Модель';

  @override
  String get fieldSerial => 'Серийный номер';

  @override
  String get fieldBarcode => 'Штрихкод';

  @override
  String get fieldInvoiceNo => 'Номер чека';

  @override
  String get fieldNotes => 'Заметки';

  @override
  String get clearDate => 'Очистить дату';

  @override
  String get errItemNameTooLong =>
      'Название не должно быть длиннее 160 символов';

  @override
  String get errPurchaseInFuture => 'Дата покупки не может быть в будущем';

  @override
  String get errNeedPurchaseDate => 'Для расчёта срока нужна дата покупки';

  @override
  String get errEndBeforePurchase =>
      'Окончание гарантии не может быть раньше даты покупки';

  @override
  String get errPriceNegative => 'Цена не может быть отрицательной';

  @override
  String get errPriceInvalid => 'Введите корректную сумму';

  @override
  String get errMonthsRange => 'Введите от 0 до 600 месяцев';

  @override
  String errFieldTooLong(int max) {
    return 'Слишком длинно (максимум $max символов)';
  }

  @override
  String get discardTitle => 'Отменить изменения?';

  @override
  String get discardKeepEditing => 'Продолжить';

  @override
  String get discardConfirm => 'Отменить';

  @override
  String get draftFoundTitle => 'Есть несохранённый черновик';

  @override
  String get draftRestore => 'Восстановить';

  @override
  String get saveErrNotFound => 'Этой вещи больше нет.';

  @override
  String get saveErrStale =>
      'Эта вещь была изменена в другом месте. Вернитесь и откройте её снова.';

  @override
  String get saveErrCrypto =>
      'Не удалось защитить или прочитать зашифрованные данные.';

  @override
  String get saveErrStorage => 'Недостаточно места в хранилище.';

  @override
  String get loadErrCrypto =>
      'Не удаётся прочитать зашифрованные данные. Восстановите их из резервной копии.';

  @override
  String get loadErrNotFound => 'Вещь не найдена.';

  @override
  String get navReminders => 'Напоминания';

  @override
  String get navReports => 'Отчёты';

  @override
  String get emptyHomeTitle => 'Начните с самой дорогой вещи';

  @override
  String get emptyHomeBody =>
      'Добавьте первую вещь, и Smart Warranty будет отслеживать гарантию и напомнит до её окончания.';

  @override
  String get emptyHomeAction => 'Добавить вещь';

  @override
  String get homeGreetingMorning => 'Доброе утро';

  @override
  String get homeGreetingNoon => 'Добрый день';

  @override
  String get homeGreetingAfternoon => 'Добрый день';

  @override
  String get homeGreetingEvening => 'Добрый вечер';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Добавить вещь';

  @override
  String get quickAddScanReceipt => 'Сканировать чек';

  @override
  String get quickAddScanReceiptHint => 'Заполнит название, дату и цену';

  @override
  String get quickAddManual => 'Ввести вручную';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В этом месяце осталось $count бесплатного скана',
      many: 'В этом месяце осталось $count бесплатных сканов',
      few: 'В этом месяце осталось $count бесплатных скана',
      one: 'В этом месяце остался $count бесплатный скан',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'В этом месяце бесплатных сканов не осталось';

  @override
  String quickAddOcrBadge(int count) {
    return 'Осталось $count';
  }

  @override
  String get quickAddManualHint => 'Введите только название';

  @override
  String get quickAddPickPhoto => 'Фото';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr =>
      'Файл будет прикреплён, без автоматического чтения';

  @override
  String get receiptTip =>
      'Положите чек на тёмную поверхность при хорошем освещении';

  @override
  String get cameraPrimerBody =>
      'Разрешить доступ к камере, чтобы сфотографировать чек? Фото остаётся на вашем устройстве.';

  @override
  String get cameraDeniedBody =>
      'Доступ к камере не предоставлен. Вы можете выбрать готовое фото.';

  @override
  String get cameraBlockedBody =>
      'Доступ к камере отключён. Включите его в настройках системы или выберите готовое фото.';

  @override
  String get cameraAllow => 'Разрешить';

  @override
  String get cameraChoosePhoto => 'Выбрать фото';

  @override
  String get openSettings => 'Открыть настройки';

  @override
  String get actionClose => 'Закрыть';

  @override
  String get fabAddItem => 'Добавить вещь';

  @override
  String itemDeleted(String name) {
    return 'Удалено: $name';
  }

  @override
  String get actionUndo => 'Отменить';

  @override
  String get actionRestore => 'Восстановить';

  @override
  String get recentlyDeletedTitle => 'Недавно удалённые';

  @override
  String get recentlyDeletedEmpty => 'Ничего не удалено';

  @override
  String get recentlyDeletedNote =>
      'Удалённые вещи хранятся 30 дней, их можно восстановить.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'осталось $count дня',
      many: 'осталось $count дней',
      few: 'осталось $count дня',
      one: 'остался $count день',
    );
    return 'Удалено $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return 'Восстановлено: $name';
  }

  @override
  String restoreItemSemantics(String name) {
    return 'Восстановить: $name';
  }

  @override
  String get actionEdit => 'Изменить';

  @override
  String menuActionsFor(String name) {
    return 'Действия: $name';
  }

  @override
  String get menuActions => 'Действия';

  @override
  String get statusActive => 'На гарантии';

  @override
  String get statusExpiringSoon => 'Скоро истекает';

  @override
  String get statusExpired => 'Истекла';

  @override
  String get statusNone => 'Нет данных о гарантии';

  @override
  String get remainingLastDay => 'Сегодня последний день гарантии';

  @override
  String get expiredYesterday => 'Истекла вчера';

  @override
  String get warrantyNoInfo => 'Данных о гарантии пока нет';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяца',
      many: '$count месяцев',
      few: '$count месяца',
      one: '$count месяц',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count года',
      many: '$count лет',
      few: '$count года',
      one: '$count год',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return 'Осталось: $text';
  }

  @override
  String expiredAgo(String text) {
    return 'Истекла $text назад';
  }

  @override
  String get attachStripLabel => 'Вложения';

  @override
  String get attachAddPhoto => 'Фото';

  @override
  String get attachAddReceipt => 'Чек';

  @override
  String get attachSheetTitle => 'Добавить файл';

  @override
  String get attachKindHeading => 'Тип файла';

  @override
  String get kindPhoto => 'Фото';

  @override
  String get kindReceipt => 'Чек';

  @override
  String get kindWarrantyCard => 'Гарантийный талон';

  @override
  String get kindManual => 'Инструкция';

  @override
  String get kindServiceBill => 'Счёт за обслуживание';

  @override
  String get kindOther => 'Другое';

  @override
  String get attachSourceCamera => 'Сделать фото';

  @override
  String get attachSourceGallery => 'Выбрать фото';

  @override
  String get attachSourcePdf => 'Выбрать PDF';

  @override
  String get attachRemove => 'Удалить файл';

  @override
  String get attachProcessing => 'Обработка файла';

  @override
  String get actionProcessing => 'Обработка';

  @override
  String get attachErrStorageFull =>
      'Хранилище заполнено. Освободите место и повторите попытку.';

  @override
  String get attachErrTooLarge => 'Файл слишком большой (максимум 25 МБ).';

  @override
  String get attachErrUnsupported =>
      'Поддерживаются только файлы JPEG, PNG, WebP и PDF.';

  @override
  String get attachErrCorrupt => 'Не удалось прочитать файл.';

  @override
  String get attachErrNotFound => 'Файл не найден.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вещь сохранена, но $count файла не удалось прикрепить.',
      many: 'Вещь сохранена, но $count файлов не удалось прикрепить.',
      few: 'Вещь сохранена, но $count файла не удалось прикрепить.',
      one: 'Вещь сохранена, но $count файл не удалось прикрепить.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Дублировать';

  @override
  String get actionShareInfo => 'Поделиться данными';

  @override
  String savedNamed(String name) {
    return 'Сохранено: $name';
  }

  @override
  String get itemDuplicated => 'Вещь продублирована';

  @override
  String get openInvoice => 'Открыть чек';

  @override
  String get addWarrantyInfo => 'Добавить гарантию';

  @override
  String get detailSectionProduct => 'Товар';

  @override
  String get serialShow => 'Показать';

  @override
  String get serialHide => 'Скрыть';

  @override
  String get serialCopy => 'Копировать';

  @override
  String get serialCopied => 'Серийный номер скопирован';

  @override
  String itemCopyName(String name) {
    return '$name (копия)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Фото и документы ($count)';
  }

  @override
  String get viewerActionShare => 'Поделиться';

  @override
  String get viewerActionChangeKind => 'Изменить тип';

  @override
  String get viewerChangeKindTitle => 'Изменить тип файла';

  @override
  String get viewerEncryptedNote =>
      'Файлы зашифрованы на этом устройстве. При отправке передаётся расшифрованная копия.';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'Страница $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'Страница $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return 'Страница $page из $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'Показаны только первые страницы: $count';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, файл $index из $total';
  }

  @override
  String get homeSearchHint => 'Поиск по вещам, бренду, серийному номеру…';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get filterAll => 'Все';

  @override
  String get sortLabel => 'Сортировка';

  @override
  String get sortExpiry => 'Сначала истекающие';

  @override
  String get sortName => 'Название';

  @override
  String get sortPurchaseDate => 'Дата покупки';

  @override
  String get sortPrice => 'Цена';

  @override
  String get noMatchesTitle => 'Вещи не найдены';

  @override
  String get clearFilters => 'Сбросить фильтры';

  @override
  String get settingsExpiringTitle => 'Порог для «Скоро истекает»';

  @override
  String get settingsExpiringHint =>
      'Вещи, гарантия на которые закончится в течение этого числа дней, считаются скоро истекающими.';

  @override
  String get attentionTitle => 'Требует внимания';

  @override
  String get overviewSubtitle => 'Все ваши гарантии в одном месте';

  @override
  String get ringCaption => 'на гарантии';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent% вещей с датой на гарантии, $inWarranty из $tracked: $active ещё долго, $soon скоро истекает, $expired истекла';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return 'На гарантии: $inWarranty из $tracked с датой';
  }

  @override
  String get overviewLegendActive => 'Ещё долго';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, нажмите, чтобы отфильтровать';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вещи',
      many: '$count вещей',
      few: '$count вещи',
      one: '$count вещь',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Общая стоимость покупок';

  @override
  String get reportsAddPrice =>
      'Укажите цену покупки, чтобы увидеть общую стоимость';

  @override
  String reportsActive(int count) {
    return 'На гарантии: $count';
  }

  @override
  String get reportsTimelineTitle =>
      'Гарантии, истекающие в ближайшие 12 месяцев';

  @override
  String reportsTimelinePeak(String month, int count) {
    return 'Пик: $month, предметов: $count';
  }

  @override
  String get reportsTimelineNone =>
      'В ближайшие 12 месяцев гарантии не истекают';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'Столбчатая диаграмма окончания гарантий на ближайшие 12 месяцев. В таблице ниже перечислены все месяцы.';

  @override
  String get reportsTableToggle => 'Показать таблицей';

  @override
  String get reportsTableMonth => 'Месяц';

  @override
  String get reportsTableCount => 'Истекает вещей';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: вещей — $count';
  }

  @override
  String get reportsBreakdownTitle => 'По комнатам';

  @override
  String get benefitBreakdown =>
      'Распределение стоимости по комнатам и категориям';

  @override
  String get reportsBreakdownByCategory => 'По категориям';

  @override
  String get reportsNoRoom => 'Без комнаты';

  @override
  String reportsBreakdownRest(int count) {
    return 'Другие ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return 'Не учтено: $items в других валютах';
  }

  @override
  String get reportsBreakdownLocked =>
      'Узнайте стоимость каждой комнаты с Premium';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'Экспорт PDF-отчёта для страховой';

  @override
  String get reportPdfTitle => 'Отчёт о гарантии для страховой компании';

  @override
  String reportPdfGenerated(String date) {
    return 'Создан $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Владелец: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Вещей: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'На гарантии: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Общая стоимость: $amount';
  }

  @override
  String get reportPdfColumnItem => 'Вещь';

  @override
  String get reportPdfColumnBrandModel => 'Бренд / модель';

  @override
  String get reportPdfColumnSerial => 'Серийный номер';

  @override
  String get reportPdfColumnPurchased => 'Куплено';

  @override
  String get reportPdfColumnPrice => 'Цена';

  @override
  String get reportPdfColumnStatus => 'Гарантия';

  @override
  String get reportPdfAppendix => 'Приложение: чеки';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Чек: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return 'Не удалось включить в отчёт изображений: $count';
  }

  @override
  String get reportPdfFooter => 'Цены указаны владельцем';

  @override
  String reportPdfPage(String page, String total) {
    return 'Страница $page / $total';
  }

  @override
  String get reportExportTitle => 'PDF-отчёт для страховой';

  @override
  String get reportScopeTitle => 'Что включить';

  @override
  String get reportScopeStatus => 'Статус';

  @override
  String get reportScopePick => 'Выбрать…';

  @override
  String get reportOptPhotos => 'Включить фото вещей';

  @override
  String get reportOptReceipts => 'Включить чеки в приложение';

  @override
  String get reportOptMask => 'Скрыть серийные номера';

  @override
  String get reportOptMaskHint => 'Показываются только последние 4 символа';

  @override
  String get reportOptOwner => 'Имя владельца (необязательно)';

  @override
  String get reportPreviewTitle => 'Предпросмотр страницы 1';

  @override
  String get reportPreviewEmpty => 'В этой выборке нет вещей';

  @override
  String get reportPreviewFailed => 'Не удалось показать предпросмотр';

  @override
  String get reportExportAction => 'Экспорт и отправка';

  @override
  String reportGenerating(int done, int total) {
    return 'Создание PDF… $done/$total вещей';
  }

  @override
  String get reportFontJapanese => 'японский';

  @override
  String get reportFontKorean => 'корейский';

  @override
  String get reportFontChineseSimplified => 'упрощённый китайский';

  @override
  String get reportFontChineseTraditional => 'традиционный китайский';

  @override
  String get reportFontNeededTitle => 'Скачать шрифт?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'Чтобы показать текст этого отчёта, нужен шрифт $fonts ($size). Он скачивается один раз и хранится на этом устройстве.';
  }

  @override
  String get reportFontDownload => 'Скачать';

  @override
  String reportFontDownloading(int percent) {
    return 'Скачивание шрифта… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'Шрифт не скачан';

  @override
  String get reportFontFailedBody =>
      'Вы можете экспортировать сейчас, но некоторые символы могут отображаться квадратами.';

  @override
  String get reportFontExportAnyway => 'Всё равно экспортировать';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'Шрифт $fonts ($size) будет скачан при экспорте.';
  }

  @override
  String reportSkippedSnack(int count) {
    return 'Не удалось включить в отчёт изображений: $count';
  }

  @override
  String get reportExportFailed => 'Не удалось создать PDF';

  @override
  String get notifChannelWarranty => 'Напоминания о гарантии';

  @override
  String get notifChannelMaintenance => 'Обслуживание';

  @override
  String get notifChannelCustom => 'Свои напоминания';

  @override
  String get notifTitleLastDay => 'Сегодня последний день гарантии';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Осталось $days дня гарантии',
      many: 'Осталось $days дней гарантии',
      few: 'Осталось $days дня гарантии',
      one: 'Остался $days день гарантии',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'Гарантия скоро закончится';

  @override
  String notifBodyLastDay(String item) {
    return '$item: проверьте сегодня';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: проверьте вещь и при необходимости обратитесь по гарантии';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: гарантия заканчивается $date (осталось дней: $days). Проверить до этого срока?';
  }

  @override
  String notifGroupTitle(int count) {
    return 'Гарантий скоро закончится: $count';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: сегодня';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: осталось дней — $days';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'Скоро заканчивается гарантия. Откройте приложение, чтобы посмотреть.';

  @override
  String get notifGroupHiddenBody => 'Откройте приложение, чтобы посмотреть.';

  @override
  String get notifActionView => 'Открыть';

  @override
  String get notifActionSnoozeSevenDays => 'Отложить на 7 дней';

  @override
  String get notifActionSnoozeToLastDay => 'Отложить до последнего дня';

  @override
  String get notifActionDone => 'Готово';

  @override
  String get notifActionMute => 'Больше не напоминать';

  @override
  String remSegUpcoming(int count) {
    return 'Предстоящие ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'Просроченные ($count)';
  }

  @override
  String get remSegDone => 'Выполнено';

  @override
  String get remGroupToday => 'Сегодня';

  @override
  String get remGroupThisWeek => 'На этой неделе';

  @override
  String get remGroupThisMonth => 'В этом месяце';

  @override
  String get remGroupLater => 'Позже';

  @override
  String remNextDates(String dates) {
    return 'Последующие напоминания: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'Окончание: $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Следующее напоминание: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Напомнили: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Отмечено как выполненное ($milestone)';
  }

  @override
  String get remActionDone => 'Готово';

  @override
  String get remDoneSnack => 'Отмечено как выполненное';

  @override
  String get remSnoozedSevenDays => 'Отложено на 7 дней';

  @override
  String get remSnoozedToLastDay => 'Отложено до последнего дня';

  @override
  String get remEmptyUpcoming => 'Нет предстоящих напоминаний';

  @override
  String get remEmptyUpcomingBody =>
      'Здесь появятся напоминания о гарантии и ваши собственные.';

  @override
  String get remEmptyOverdue => 'Нет просроченных напоминаний';

  @override
  String get remEmptyOverdueBody =>
      'Здесь появятся просроченные и не выполненные напоминания.';

  @override
  String get remEmptyDone => 'Нет выполненных напоминаний';

  @override
  String get remEmptyDoneBody =>
      'Здесь появятся напоминания, отмеченные выполненными.';

  @override
  String remBadgeLabel(int count) {
    return 'Напоминаний, требующих внимания: $count';
  }

  @override
  String get setRemSection => 'Напоминания';

  @override
  String get setRemEnabled => 'Напоминания о гарантии';

  @override
  String get setRemOffsets => 'Дни напоминаний по умолчанию';

  @override
  String get setRemTime => 'Время напоминания';

  @override
  String remOffsetsValue(String days) {
    return 'За $days дн.';
  }

  @override
  String get remOffsetsSheetHint =>
      'Выберите, когда напоминать до окончания гарантии.';

  @override
  String get remOffsetOnDay => 'В последний день';

  @override
  String get remOffsetsUseDefault => 'По умолчанию';

  @override
  String get remOffsetsNeedOne => 'Выберите хотя бы один вариант';

  @override
  String get formRemSection => 'Напоминания';

  @override
  String get formRemSwitch => 'Напоминать об этой гарантии';

  @override
  String formRemOffsets(String value) {
    return 'Напомнить за: $value дн.';
  }

  @override
  String detailRemRow(int count) {
    return 'Напоминания (предстоящих: $count)';
  }

  @override
  String get detailRemOff => 'Напоминания о гарантии: выключены';

  @override
  String get remBannerOff => 'Уведомления выключены';

  @override
  String get remBannerEnable => 'Включить';

  @override
  String get primerTitle => 'Получайте напоминания вовремя';

  @override
  String get primerBody =>
      'Smart Warranty может присылать уведомления до окончания гарантии. Напоминания хранятся на этом устройстве.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty может присылать уведомления, когда наступает срок напоминания. Напоминания хранятся на этом устройстве.';

  @override
  String get primerAllow => 'Разрешить';

  @override
  String get primerLater => 'Не сейчас';

  @override
  String get notifHiddenCustomBody =>
      'У вас есть напоминание. Откройте приложение, чтобы посмотреть.';

  @override
  String get remAdd => 'Добавить напоминание';

  @override
  String get remDeletedSnack => 'Напоминание удалено';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Повторяется каждые $days дня',
      many: 'Повторяется каждые $days дней',
      few: 'Повторяется каждые $days дня',
      one: 'Повторяется каждые $days день',
    );
    return '$_temp0';
  }

  @override
  String get remFormNewTitle => 'Новое напоминание';

  @override
  String get remFormEditTitle => 'Изменить напоминание';

  @override
  String get remFieldItem => 'Вещь';

  @override
  String get remFieldTitle => 'Заголовок';

  @override
  String get remFieldDate => 'Дата';

  @override
  String get remFieldTime => 'Время';

  @override
  String get remFieldRepeat => 'Повтор';

  @override
  String get remRepeatNone => 'Не повторять';

  @override
  String get remRepeatEveryN => 'По дням';

  @override
  String get remRepeatDaysField => 'Дней между напоминаниями';

  @override
  String get remErrItem => 'Выберите вещь';

  @override
  String get remNoItemsTitle => 'Сначала добавьте вещь';

  @override
  String get remNoItemsBody =>
      'Напоминание относится к вещи. Добавьте вещь, затем создайте напоминание.';

  @override
  String get remErrTitle => 'Введите заголовок';

  @override
  String get remErrTitleLong => 'Не более 80 символов';

  @override
  String get remErrDate => 'Выберите дату';

  @override
  String get remErrPast => 'Выберите сегодняшнюю или более позднюю дату';

  @override
  String get remErrRepeat => 'Введите число от 1 до 365';

  @override
  String get scanReviewTitle => 'Проверьте данные';

  @override
  String get scanDiscardTitle => 'Отменить отсканированные данные?';

  @override
  String get scanReading => 'Читаем чек…';

  @override
  String scanFoundCount(int count) {
    return 'Найдено данных: $count';
  }

  @override
  String get scanFromReceipt => 'Из чека';

  @override
  String get scanTapToEnter => '—  (нажмите, чтобы ввести)';

  @override
  String scanReceiptSays(String value) {
    return 'В чеке: $value';
  }

  @override
  String get scanUseValue => 'Использовать';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'В прошлый раз вы указали $duration для $name';
  }

  @override
  String get scanNothingRead =>
      'Не удалось распознать текст на чеке. Вы можете ввести данные вручную, фото прикреплено.';

  @override
  String get scanRetake => 'Переснять';

  @override
  String get scanMoreDetails => 'Дополнительно';

  @override
  String get scanZoomReceipt => 'Увеличить фото чека';

  @override
  String get quickAddScanCode => 'Сканировать код';

  @override
  String get codeScanTitle => 'Сканировать код';

  @override
  String get codeScanHint => 'Наведите камеру на штрихкод или QR-код';

  @override
  String get codeManual => 'Ввести код вручную';

  @override
  String get codeManualLabel => 'Код';

  @override
  String get codeFlashTooltip => 'Вспышка';

  @override
  String get codeCameraError =>
      'Не удалось запустить камеру. Код всё равно можно ввести вручную.';

  @override
  String codeMatchTitle(String name) {
    return 'Вы уже сохранили: $name';
  }

  @override
  String get codeUseAsSerial => 'Использовать как серийный номер?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'Код похож на серийный номер: $serial';
  }

  @override
  String get codeNotSerial => 'Нет';

  @override
  String get codePrimerBody =>
      'Разрешить доступ к камере для сканирования кодов? Данные не покидают ваше устройство.';

  @override
  String get codeDeniedBody =>
      'Доступ к камере не предоставлен, поэтому коды сканировать нельзя.';

  @override
  String get codeBlockedBody =>
      'Доступ к камере отключён. Включите его в настройках системы, чтобы сканировать коды.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'Полная защита ваших вещей';

  @override
  String get benefitItems => 'Неограниченное число вещей';

  @override
  String get benefitPdf => 'PDF-отчёты для страховой';

  @override
  String get benefitBackup => 'Резервные копии с фото и чеками';

  @override
  String get benefitAppLock => 'Блокировка приложения';

  @override
  String get benefitOcr => 'Неограниченное сканирование чеков';

  @override
  String get benefitAttachments => 'Неограниченное число файлов для вещи';

  @override
  String get benefitCsv => 'Экспорт в CSV';

  @override
  String get planYearly => 'Годовой план';

  @override
  String get planMonthly => 'Месячный план';

  @override
  String get planLifetime => 'Навсегда';

  @override
  String pricePerYear(String price) {
    return '$price/год';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/мес.';
  }

  @override
  String paywallSave(int percent) {
    return 'Скидка $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return 'Бесплатный период: $days дн.';
  }

  @override
  String get paywallTrialGeneric => 'Бесплатный пробный период';

  @override
  String paywallCtaTrialDays(int days) {
    return 'Попробовать бесплатно ($days дн.)';
  }

  @override
  String get paywallCtaTrial => 'Попробовать бесплатно';

  @override
  String get paywallCtaBuy => 'Купить';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'После $days дн. пробного периода подписка продлевается автоматически за $price, пока вы её не отмените. Отмена в любой момент в Google Play.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'После пробного периода подписка продлевается автоматически за $price, пока вы её не отмените. Отмена в любой момент в Google Play.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. Продлевается автоматически, пока вы не отмените. Отмена в любой момент в Google Play.';
  }

  @override
  String get paywallLifetimeTerms =>
      'Разовый платёж, без автоматического продления.';

  @override
  String get paywallClose => 'Закрыть';

  @override
  String get paywallRestore => 'Восстановить покупки';

  @override
  String get paywallTerms => 'Условия';

  @override
  String get paywallPrivacy => 'Конфиденциальность';

  @override
  String get paywallOfferingError => 'Не удалось загрузить планы.';

  @override
  String get paywallBuying => 'Обработка покупки';

  @override
  String get paywallPending =>
      'Покупка в обработке. Premium включится после её завершения.';

  @override
  String get paywallFailed => 'Покупка не удалась. Повторите попытку позже.';

  @override
  String get paywallWelcomeTitle => 'Добро пожаловать в Premium';

  @override
  String get paywallContinue => 'Далее';

  @override
  String get restoreDone => 'Premium восстановлен.';

  @override
  String get restoreNone => 'Покупок для восстановления не найдено.';

  @override
  String get restoreFailed =>
      'Не удалось восстановить. Ваши данные не изменены.';

  @override
  String get purchaseRestoreFailed =>
      'Не удалось восстановить покупки. Проверьте подключение и повторите попытку.';

  @override
  String get restoreBackupAction => 'Восстановить из резервной копии';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Узнать о Premium';

  @override
  String itemsLimitTitle(int limit) {
    return 'Использовано бесплатных вещей: $limit/$limit';
  }

  @override
  String get itemsLimitBody =>
      'Перейдите на Premium, чтобы добавлять сколько угодно вещей. Уже добавленные останутся без изменений.';

  @override
  String get settingsSecuritySection => 'Безопасность';

  @override
  String get lockSettingTitle => 'Блокировка приложения';

  @override
  String get lockAutoLockTitle => 'Блокировать через';

  @override
  String get lockTimeoutImmediate => 'Сразу';

  @override
  String get lockTimeout1m => '1 минуту';

  @override
  String get lockTimeout5m => '5 минут';

  @override
  String get lockScreenTitle => 'Smart Warranty заблокирован';

  @override
  String get lockScreenBody =>
      'Откройте с помощью отпечатка пальца, лица или блокировки экрана. Содержимое скрыто на экране недавних приложений.';

  @override
  String get lockUnlock => 'Разблокировать';

  @override
  String get lockAuthReasonUnlock => 'Разблокировать Smart Warranty';

  @override
  String get lockAuthReasonEnable =>
      'Подтвердите, чтобы включить блокировку приложения';

  @override
  String get lockAuthReasonDisable =>
      'Подтвердите, чтобы выключить блокировку приложения';

  @override
  String get lockEnableTitle => 'Включить блокировку приложения';

  @override
  String get lockEnableBody =>
      'Пока блокировка включена, в уведомлениях не показываются названия вещей. Блокировка лишь не даёт другим людям открыть приложение и не добавляет шифрования.';

  @override
  String get lockEnableConfirm => 'Включить';

  @override
  String get lockNoScreenLockTitle => 'Сначала настройте блокировку экрана';

  @override
  String get lockNoScreenLockBody =>
      'Блокировка приложения использует блокировку экрана телефона. Настройте её в системных настройках и повторите попытку.';

  @override
  String get lockOpenSecuritySettings => 'Открыть настройки безопасности';

  @override
  String get lockTurnedOffTitle => 'Блокировка приложения отключена';

  @override
  String get lockTurnedOffBody =>
      'На телефоне больше нет блокировки экрана, поэтому блокировка приложения отключена. Настройте блокировку экрана и снова включите блокировку приложения в настройках.';

  @override
  String get settingsUpgradeShort => 'Улучшить';

  @override
  String get settingsManageShort => 'Управлять';

  @override
  String settingsFreeUsage(int used, int limit) {
    return 'Использовано $used/$limit бесплатных предметов';
  }

  @override
  String get backupLastToday => 'Сегодня';

  @override
  String backupLastDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String get backupLastNever => 'Никогда';

  @override
  String get settingsPremiumActive => 'Premium активен';

  @override
  String get settingsPremiumLifetime => 'Навсегда';

  @override
  String settingsPremiumUntil(String date) {
    return 'Действует до $date';
  }

  @override
  String get settingsAppearanceSection => 'Оформление';

  @override
  String get settingsThemeTitle => 'Тема';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get settingsComfortTitle => 'Удобный режим';

  @override
  String get settingsComfortHint =>
      'Крупнее текст и кнопки, подписи под значками, более простые карточки.';

  @override
  String get settingsDynamicColorTitle => 'Динамические цвета';

  @override
  String get settingsDynamicColorHint =>
      'Использовать акцентный цвет системы. Требуется Android 12 или новее. Цвета статусов гарантии не меняются.';

  @override
  String get comfortPreviewItemName => 'Стиральная машина';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Прачечная';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get onboardingContinue => 'Далее';

  @override
  String get onboardingStart => 'Начать';

  @override
  String get onboardingStep1Title => 'Все чеки в одном месте';

  @override
  String get onboardingStep1Body =>
      'Фотографируйте чеки и гарантийные талоны и находите их за 2 секунды';

  @override
  String get onboardingStep2Title => 'Не пропустите срок гарантии';

  @override
  String get onboardingStep2Body =>
      'Напоминания за 30 и за 7 дней и в день окончания';

  @override
  String get onboardingStep3Title => 'Приватно, на вашем телефоне';

  @override
  String get onboardingStep3Body =>
      'Аккаунт не нужен. Чеки, серийные номера и заметки зашифрованы и хранятся только на этом телефоне';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Шаг $current из $total';
  }

  @override
  String get quickSetupTitle => 'Быстрая настройка';

  @override
  String get quickSetupSubtitle => 'Выберите валюту и стиль отображения.';

  @override
  String get quickSetupCurrencyHint =>
      'Для новых вещей и итогов. Выбрана по вашему языку.';

  @override
  String get onboardingStep1Note =>
      'Аккаунт не нужен · данные остаются на вашем телефоне';

  @override
  String get onboardingStep2Note =>
      'Время напоминаний можно изменить в Настройках';

  @override
  String get onboardingStep3Note => 'Защитите приложение отпечатком или лицом';

  @override
  String get quickSetupBadge => 'Последний шаг';

  @override
  String get quickSetupNote => 'Это можно изменить позже в Настройках';

  @override
  String get quickSetupPreview => 'Предпросмотр';

  @override
  String get settingsCurrencyTitle => 'Валюта';

  @override
  String get currencyPickerTitle => 'Выберите валюту';

  @override
  String get currencySearchHint => 'Поиск по коду валюты';

  @override
  String get settingsBackupSection => 'Резервные копии и перенос';

  @override
  String get settingsOrganizeSection => 'Организация';

  @override
  String get settingsBackupSub => 'Сохраните вещи в файл';

  @override
  String get settingsRestoreSub => 'Верните вещи из резервной копии';

  @override
  String get settingsImportSub => 'Добавьте вещи из таблицы';

  @override
  String get settingsExportSub => 'Сохраните список вещей в виде таблицы';

  @override
  String get backupTitle => 'Резервное копирование';

  @override
  String get restoreTitle => 'Восстановление';

  @override
  String get backupStepContent => 'Содержимое';

  @override
  String get backupStepPassword => 'Пароль';

  @override
  String get backupStepSave => 'Сохранение';

  @override
  String backupFreeWarning(int files) {
    return 'В эту копию не войдут фото и чеки: $files. Чеки — ваше доказательство при обращении по гарантии. Premium сохраняет всё.';
  }

  @override
  String get backupThumbsOnly => 'Сохранять только миниатюры';

  @override
  String get backupTooLarge =>
      'Копия больше 2 ГБ. Оставьте только миниатюры, чтобы уменьшить её.';

  @override
  String get backupTooLargeThumbs =>
      'Эта копия всё ещё больше 2 ГБ, потому что чеки и документы сохраняются в оригинале.';

  @override
  String get backupContinue => 'Далее';

  @override
  String get backupPasswordLabel => 'Пароль';

  @override
  String get backupPasswordConfirm => 'Подтвердите пароль';

  @override
  String get backupPasswordShow => 'Показать пароль';

  @override
  String get backupPasswordHide => 'Скрыть пароль';

  @override
  String get backupPasswordHelp => 'Не менее 8 символов';

  @override
  String get backupPasswordTooShort => 'Используйте не менее 8 символов';

  @override
  String get backupPasswordMismatch => 'Пароли не совпадают';

  @override
  String get backupStrengthWeak => 'Слабый';

  @override
  String get backupStrengthFair => 'Средний';

  @override
  String get backupStrengthStrong => 'Надёжный';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty не может восстановить этот пароль. Храните его в надёжном месте.';

  @override
  String get backupPasswordSaved => 'Я сохранил пароль в надёжном месте';

  @override
  String get backupNotEstimated => 'Не оценено';

  @override
  String get backupMissingLength => 'Введите пароль не короче 8 символов.';

  @override
  String get backupMissingConfirm => 'Введите тот же пароль ещё раз.';

  @override
  String get backupMissingTick => 'Установите флажок, когда сохраните пароль.';

  @override
  String get backupSaving => 'Создаём резервную копию…';

  @override
  String backupProgress(int done, int total) {
    return '$done из $total';
  }

  @override
  String get backupPicking => 'Выберите, куда сохранить файл';

  @override
  String get backupNotSavedTitle => 'Ещё не сохранено';

  @override
  String get backupNotSavedBody =>
      'Резервная копия готова, но вы не выбрали, куда её сохранить.';

  @override
  String get backupChooseLocation => 'Выбрать место';

  @override
  String get backupLeave => 'Выйти';

  @override
  String backupDoneTitle(int items) {
    return 'Сохранено вещей: $items';
  }

  @override
  String get backupDoneTip =>
      'Храните файл не только на этом телефоне, например в Google Диске или на компьютере. Если потеряете телефон, всё равно сможете восстановить данные.';

  @override
  String backupDoneSkippedFields(int count) {
    return 'Не удалось прочитать полей, они оставлены пустыми: $count';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    return 'Не удалось прочитать файлов, их нет в резервной копии: $count';
  }

  @override
  String get backupDone => 'Готово';

  @override
  String get backupFailedStorage => 'Недостаточно места для резервной копии.';

  @override
  String get backupFailedGeneric => 'Не удалось создать резервную копию.';

  @override
  String get backupTryAgain => 'Повторить';

  @override
  String get backupStopTitle => 'Остановить копирование?';

  @override
  String get backupStopBody => 'Незавершённый файл будет удалён.';

  @override
  String get backupStopConfirm => 'Остановить';

  @override
  String get backupKeepGoing => 'Продолжить';

  @override
  String get backupContentHeading => 'Что войдёт в копию?';

  @override
  String get backupStatItems => 'вещей';

  @override
  String get backupStatFiles => 'фото и документы';

  @override
  String backupLastAt(String when) {
    return 'Последняя копия: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'Файл меньше, около $size. Чеки сохраняются полностью.';
  }

  @override
  String get backupEncryptedNote =>
      'Файл копии шифруется паролем, который вы зададите на следующем шаге.';

  @override
  String get backupPasswordHeading => 'Задайте пароль для копии';

  @override
  String get backupBack => 'Назад';

  @override
  String get backupDoneBody =>
      'Фото и чеки есть в файле, он зашифрован вашим паролем.';

  @override
  String get backupDoneBodyNoFiles =>
      'В этом файле нет фото и чеков. Он зашифрован вашим паролем.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return 'Вещей: $items · файлов: $files · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return 'Вещей: $items · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Выберите файл резервной копии (.swbackup) для восстановления.';

  @override
  String get restoreChooseFile => 'Выбрать файл';

  @override
  String restorePasswordPrompt(String name) {
    return 'Введите пароль для $name';
  }

  @override
  String get restoreOpen => 'Открыть';

  @override
  String get restoreWrongPassword => 'Неверный пароль';

  @override
  String get restoreErrCorrupted =>
      'Файл резервной копии повреждён или неполон. Данные на этом телефоне не изменены.';

  @override
  String get restoreErrNotBackup => 'Это не резервная копия Smart Warranty.';

  @override
  String get restoreErrNewer =>
      'Эта копия создана более новой версией приложения. Обновите приложение и повторите попытку.';

  @override
  String get restoreNoFiles => 'В этой копии нет фото и чеков.';

  @override
  String get restoreThumbsOnly =>
      'Некоторые фото в этой копии — только миниатюры.';

  @override
  String get restoreUpdateExisting =>
      'Обновить имеющиеся вещи, если копия новее';

  @override
  String get restoreAction => 'Восстановить';

  @override
  String get restoring => 'Восстановление…';

  @override
  String get restoreKeepOpenNote =>
      'Не закрывайте приложение, пока восстановление не завершится.';

  @override
  String restoreDoneTitle(int added) {
    return 'Восстановлено вещей: $added';
  }

  @override
  String restoreDoneSkipped(int count) {
    return 'Пропущено вещей, которые уже есть: $count';
  }

  @override
  String restoreDoneReplaced(int count) {
    return 'Обновлено вещей: $count';
  }

  @override
  String restoreDoneFiles(int count) {
    return 'Не удалось восстановить файлов: $count';
  }

  @override
  String restoreDamaged(int count) {
    return 'Нельзя восстановить повреждённые записи: $count';
  }

  @override
  String get restoreFailedStorage =>
      'Недостаточно места для восстановления. Освободите место на этом телефоне и повторите попытку. Ваши данные не изменены.';

  @override
  String get restoreRetryNote =>
      'Последнее восстановление не завершилось. Ваши данные не изменены. Введите пароль, чтобы повторить попытку.';

  @override
  String get restoreChooseOther => 'Выбрать другой файл';

  @override
  String get backupBannerTitle => 'Сохраните свои вещи';

  @override
  String get backupBannerBody =>
      'Прошло больше 30 дней. Сделайте резервную копию, чтобы потеря телефона не лишила вас чеков.';

  @override
  String get backupBannerAction => 'Сохранить';

  @override
  String get backupBannerDismiss => 'Скрыть';

  @override
  String get csvImportTitle => 'Импорт CSV';

  @override
  String get csvExportTitle => 'Экспорт CSV';

  @override
  String get csvPickPrompt =>
      'Выберите файл CSV. Столбцы будут сопоставлены автоматически, затем их можно изменить.';

  @override
  String get csvPickAction => 'Выбрать файл';

  @override
  String get csvErrTooLarge => 'Файл больше 5 МБ.';

  @override
  String get csvErrUnreadable => 'Не удалось прочитать файл.';

  @override
  String get csvErrEmpty => 'В файле нет строк с данными.';

  @override
  String csvFileSummary(int rows, int columns) {
    return 'Строк: $rows · столбцов: $columns';
  }

  @override
  String get csvAutoDetected => 'распознано автоматически';

  @override
  String get csvMapTitle => 'Сопоставьте столбцы с полями Smart Warranty';

  @override
  String get csvMapSkip => 'Пропустить';

  @override
  String get csvMapUnrecognized => 'Не распознано';

  @override
  String get csvMapFileColumn => 'Столбец в файле';

  @override
  String get csvMapNameRequired =>
      'Сопоставьте столбец с полем «Название», чтобы продолжить';

  @override
  String get csvPreviewTitle => 'Предпросмотр первой строки';

  @override
  String csvPreviewRow(int row) {
    return 'Строка $row';
  }

  @override
  String csvImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировать $count строк',
      few: 'Импортировать $count строки',
      one: 'Импортировать $count строку',
    );
    return '$_temp0';
  }

  @override
  String get csvImportFailed =>
      'Не удалось импортировать. Ничего не добавлено.';

  @override
  String csvOverLimitTitle(int count) {
    return 'Для ещё $count потребуется Premium';
  }

  @override
  String get csvOverLimitBody =>
      'В бесплатном плане можно хранить 25 вещей. Перейдите на Premium, чтобы добавить остальные.';

  @override
  String get csvViewErrors => 'Показать строки с ошибками';

  @override
  String get csvErrorsTitle => 'Строки с ошибками';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Строка $row: $reasons';
  }

  @override
  String get csvShareErrors => 'Поделиться';

  @override
  String get csvDone => 'Готово';

  @override
  String get csvRowDateInvalid => 'Некорректная дата';

  @override
  String get csvRowPriceUnreadable => 'Не удаётся прочитать цену';

  @override
  String get csvRowMonthsUnreadable =>
      'Не удаётся прочитать срок гарантии в месяцах';

  @override
  String get csvRowCategoryTooLong => 'Слишком длинное название категории';

  @override
  String get csvRowRoomTooLong => 'Слишком длинное название комнаты';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'Название';

  @override
  String get csvFieldCategory => 'Категория';

  @override
  String get csvFieldRoom => 'Комната';

  @override
  String get csvFieldBrand => 'Бренд';

  @override
  String get csvFieldModel => 'Модель';

  @override
  String get csvFieldSerial => 'Серийный номер';

  @override
  String get csvFieldBarcode => 'Штрихкод';

  @override
  String get csvFieldPurchaseDate => 'Дата покупки';

  @override
  String get csvFieldPrice => 'Цена';

  @override
  String get csvFieldCurrency => 'Валюта';

  @override
  String get csvFieldRetailer => 'Магазин';

  @override
  String get csvFieldInvoiceNo => 'Номер чека';

  @override
  String get csvFieldWarrantyMonths => 'Гарантия, мес.';

  @override
  String get csvFieldWarrantyEnd => 'Окончание гарантии';

  @override
  String get csvFieldStatus => 'Статус';

  @override
  String get csvFieldNotes => 'Заметки';

  @override
  String get csvExportDelimiter => 'Разделитель';

  @override
  String get csvDelimComma => 'Запятая ( , )';

  @override
  String get csvDelimSemicolon => 'Точка с запятой ( ; )';

  @override
  String get csvExportHint =>
      'Выберите точку с запятой, если таблица открывает всё в одном столбце.';

  @override
  String get csvExportAction => 'Экспортировать';

  @override
  String get csvExportFailed => 'Не удалось экспортировать файл.';

  @override
  String get settingsVersionTitle => 'Версия';

  @override
  String get diagnosticsTitle => 'Диагностика';

  @override
  String get diagnosticsScheduled => 'Запланированные напоминания';

  @override
  String get diagnosticsSchedulerError => 'Последняя ошибка планировщика';

  @override
  String get diagnosticsAppError => 'Последняя ошибка приложения';

  @override
  String get diagnosticsNone => 'Нет';

  @override
  String get diagnosticsDataSize => 'Размер данных';

  @override
  String get galleryTitle => 'Галерея дизайна';

  @override
  String get galleryItemFridge => 'Холодильник';

  @override
  String get galleryItemWasher => 'Стиральная машина';

  @override
  String get galleryItemMicrowave => 'Микроволновая печь';

  @override
  String get galleryItemFan => 'Напольный вентилятор';

  @override
  String get galleryRoom => 'Кухня';

  @override
  String get galleryPaywallTitle => 'Лимит: 25 вещей';

  @override
  String get galleryPaywallBody =>
      'Перейдите на Premium, чтобы добавлять сколько угодно.';

  @override
  String get galleryButtonSave => 'Сохранить';

  @override
  String get galleryButtonTonal => 'Тональная';

  @override
  String get galleryButtonCancel => 'Отмена';

  @override
  String get galleryButtonText => 'Текстовая';

  @override
  String get galleryEmptyTitle => 'Вещей пока нет';

  @override
  String get galleryEmptyBody =>
      'Добавьте первую вещь, чтобы отслеживать гарантию.';

  @override
  String get galleryEmptyAction => 'Добавить вещь';

  @override
  String get settingsSupportSection => 'Поддержка';

  @override
  String get feedbackTitle => 'Отправить отзыв';

  @override
  String get feedbackSubtitle => 'Напишите нам с данными об устройстве';

  @override
  String get feedbackPreviewTitle => 'Предпросмотр письма';

  @override
  String get feedbackPreviewNote =>
      'В письмо войдёт только эта информация. Ваши вещи никогда не передаются.';

  @override
  String feedbackDevice(String value) {
    return 'Устройство: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'Версия приложения: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'Язык: $value';
  }

  @override
  String get feedbackSend => 'Отправить';

  @override
  String get feedbackSubject => 'Отзыв о Smart Warranty';

  @override
  String feedbackNoMail(String email) {
    return 'Почтовое приложение не найдено. Адрес скопирован: $email';
  }

  @override
  String get rateTitle => 'Оценить приложение';

  @override
  String get shareTitle => 'Рассказать другу';

  @override
  String shareText(String url) {
    return 'Я храню гарантии в Smart Warranty. Приватно и работает без интернета: $url';
  }

  @override
  String get settingsLegalSection => 'Правовая информация';

  @override
  String get privacyPolicyTitle => 'Политика конфиденциальности';

  @override
  String get termsTitle => 'Условия использования';

  @override
  String get licensesTitle => 'Лицензии открытого ПО';

  @override
  String get settingsDangerSection => 'Опасная зона';

  @override
  String get wipeTitle => 'Удалить все данные';

  @override
  String get wipeSubtitle =>
      'Стереть все вещи, файлы и настройки на этом устройстве';

  @override
  String get wipeDialogTitle => 'Удалить все данные?';

  @override
  String get wipeDialogBody =>
      'Все вещи, фото, документы, напоминания и настройки на этом устройстве будут стёрты без возможности восстановления. Файлы резервных копий (.swbackup) и CSV, которые вы уже экспортировали, останутся там, где вы их сохранили. Ваша подписка Premium привязана к аккаунту Google Play и не затрагивается.';

  @override
  String get wipeConfirmWord => 'УДАЛИТЬ';

  @override
  String wipeTypePrompt(String word) {
    return 'Введите $word для подтверждения';
  }

  @override
  String get wipeConfirmButton => 'Удалить всё';

  @override
  String get wipeRunning => 'Удаление…';

  @override
  String get wipeFailed => 'Не удалось стереть всё. Повторите попытку.';

  @override
  String get wipeRetry => 'Повторить';

  @override
  String get actionRetry => 'Повторить';

  @override
  String get actionGoBack => 'Назад';

  @override
  String get unreadableTitle => 'Ключ шифрования утерян';

  @override
  String get unreadableBody =>
      'Серийные номера, номера счетов, заметки и вложения больше нельзя прочитать. Всё остальное можно сохранить.';

  @override
  String get unreadableAction => 'Сбросить ключ';

  @override
  String get keyResetDialogTitle => 'Сбросить ключ шифрования?';

  @override
  String get keyResetDialogLost =>
      'Будут удалены: серийные номера, номера счетов, заметки, вложения и черновики.';

  @override
  String get keyResetDialogKept =>
      'Сохранятся: названия, бренды, модели, даты покупки, цены, сроки гарантии, напоминания, категории и комнаты.';

  @override
  String get keyResetFailed => 'Не удалось сбросить ключ. Попробуйте ещё раз.';

  @override
  String get keyResetBannerTitle => 'Ключ шифрования сброшен';

  @override
  String get keyResetBannerBody =>
      'Если у вас есть резервная копия, восстановите её, чтобы вернуть серийные номера, заметки и вложения.';

  @override
  String restoreDoneRepaired(int count) {
    return 'Вещей, получивших обратно серийные номера, заметки и файлы: $count';
  }

  @override
  String get dbUnavailableTitle => 'Не удаётся открыть данные';

  @override
  String get dbUnavailableBody =>
      'Ваши данные по-прежнему на этом телефоне, но приложению не удалось их открыть. Перезапустите приложение, чтобы попробовать снова.';

  @override
  String get dbUnavailableAction => 'Перезапустить приложение';

  @override
  String get keystoreStuckBody =>
      'Приложению по-прежнему не удаётся прочитать ключ шифрования. Перезапустите телефон и попробуйте снова. Если это не поможет, можно сбросить ключ: серийные номера, заметки и вложения будут удалены, всё остальное сохранится.';

  @override
  String get dbMigrationFailedBody =>
      'Это обновление не смогло открыть ваши данные. Данные по-прежнему в безопасности на этом телефоне. Обновите приложение снова, когда выйдет исправление.';

  @override
  String dbCorruptBody(String date) {
    return 'Файл данных повреждён. Копия от $date, сделанная до последнего обновления, всё ещё есть на этом телефоне.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Восстановить прежнюю копию';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'Восстановить копию от $date?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'Предметы и файлы, добавленные после $date, будут потеряны. Затем приложение перезапустится.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Восстановить и перезапустить';

  @override
  String get dbCorruptNoCopyBody =>
      'Файл данных повреждён и не открывается. Он остаётся на этом телефоне. Если у вас есть файл резервной копии, можно восстановить данные из него.';

  @override
  String get dbBackupRestoreAction => 'Восстановить из копии';

  @override
  String get dbBackupRestoreTitle => 'Восстановить из резервной копии?';

  @override
  String get dbBackupRestoreBody =>
      'Повреждённые данные будут отложены, а не удалены. Приложение перезапустится с пустыми данными и откроет Восстановление, которое вернёт только то, что есть в копии. Подготовьте файл .swbackup и пароль к нему. Такие настройки, как язык, оформление и блокировка приложения, придётся задать заново. Если выйти из Восстановления, вы начнёте с пустыми данными.';

  @override
  String get dbBackupRestoreConfirm => 'Продолжить и перезапустить';

  @override
  String get settingsLanguageTitle => 'Язык';

  @override
  String get settingsLanguageSystem => 'Как в системе';

  @override
  String get supportTitle => 'Поддержка бренда';

  @override
  String get supportCall => 'Позвонить по гарантии';

  @override
  String supportCallNumber(String phone) {
    return 'Позвонить $phone';
  }

  @override
  String get supportWebsite => 'Сайт';

  @override
  String get supportEmailAction => 'Написать письмо';

  @override
  String supportVerifiedOn(String date) {
    return 'Проверено $date';
  }

  @override
  String supportSource(String date) {
    return 'Справочник поддержки Smart Warranty, обновлён $date';
  }

  @override
  String get supportStale =>
      'Не удалось получить новую версию. Показаны сохранённые данные.';

  @override
  String get supportNeedsBrand => 'У этой вещи пока не указан бренд.';

  @override
  String supportNoBrand(String brand) {
    return 'Пока нет данных поддержки для $brand.';
  }

  @override
  String get supportNotPublished =>
      'Для этой страны справочника поддержки пока нет.';

  @override
  String get supportOffline =>
      'Не удалось загрузить справочник поддержки. Проверьте подключение и повторите попытку.';

  @override
  String get supportCountry => 'Страна';

  @override
  String get supportCountryNeeded =>
      'Выберите страну, чтобы увидеть поддержку бренда.';

  @override
  String supportCountryChange(String country) {
    return '$country · Изменить';
  }

  @override
  String get supportEditBrand => 'Изменить бренд';

  @override
  String get supportCountrySearch => 'Поиск страны';

  @override
  String get supportChooseCountry => 'Выбрать страну';

  @override
  String get restoreStepFile => 'Файл';

  @override
  String get restoreStepReview => 'Проверка';

  @override
  String get restorePreviewNew => 'Новые вещи';

  @override
  String get restorePreviewExisting => 'Уже есть';

  @override
  String get restorePreviewMissing => 'Отсутствующие или повреждённые файлы';

  @override
  String get restorePreviewKept => 'Останутся без изменений';

  @override
  String get restorePreviewUpdated => 'Обновятся, если копия новее';

  @override
  String get csvResultToAdd => 'Будет добавлено';

  @override
  String get csvDiscardTitle => 'Удалить несохранённые данные?';

  @override
  String get csvResultAdded => 'Добавлено';

  @override
  String get csvResultDuplicates => 'Дубликаты';

  @override
  String get csvResultErrors => 'Ошибки';

  @override
  String get csvExporting => 'Экспорт…';

  @override
  String get paywallLoading => 'Загрузка тарифов…';

  @override
  String get lockTimeoutNeedsLock =>
      'Включите блокировку приложения, чтобы задать это время';

  @override
  String get reportsEmptyTitle => 'Пока нет данных для отчётов';

  @override
  String get reportsEmptyBody =>
      'Добавьте вещи и их цены, чтобы видеть общую стоимость и сроки окончания гарантий.';

  @override
  String get csvPickHint =>
      'Столбец с названием обязателен. Перед сохранением вы увидите предпросмотр.';

  @override
  String get wizardStepBasic => 'Основное';

  @override
  String get wizardNext => 'Далее';

  @override
  String get wizardBasicHint =>
      'Для сохранения достаточно названия и гарантии.';

  @override
  String get wizardAttachHint => 'Фото чека упростит обращение по гарантии.';

  @override
  String get wizardOptionalHint => 'Необязательно. Можно заполнить позже.';

  @override
  String get detailSectionEmpty => 'Пока нет данных';

  @override
  String get detailSectionAdd => 'Добавить';

  @override
  String get codeOpenExisting => 'Открыть сохранённую вещь';

  @override
  String get codeKeepCode => 'Всё равно использовать код';

  @override
  String get noWarrantyTitle => 'Срок гарантии не указан';

  @override
  String get noWarrantyBody => 'Приложение не будет напоминать об этой вещи.';

  @override
  String get noWarrantySave => 'Всё равно сохранить';

  @override
  String get fieldResponsible => 'Ответственный';

  @override
  String get noResponsible => 'Никто не назначен';

  @override
  String get householdTitle => 'Члены семьи';

  @override
  String get householdLocalNote =>
      'Хранится только на этом телефоне, без синхронизации.';

  @override
  String get householdEmpty => 'Пока нет членов семьи';

  @override
  String get householdEmptyBody =>
      'Добавьте членов семьи, чтобы указывать, кто отвечает за каждую вещь.';

  @override
  String get householdAdd => 'Добавить участника';

  @override
  String get newMemberTitle => 'Новый член семьи';

  @override
  String get editMemberTitle => 'Изменить';

  @override
  String get memberRoleLabel => 'Роль (необязательно)';

  @override
  String get errRoleTooLong => 'Роль должна быть не длиннее 40 символов';

  @override
  String get csvRowMemberTooLong => 'Слишком длинное имя ответственного';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вещи останутся без ответственного.',
      many: '$count вещей останутся без ответственного.',
      few: '$count вещи останутся без ответственного.',
      one: '$count вещь останется без ответственного.',
      zero: 'Это не затронет ни одной вещи.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Добавить расширенную гарантию';

  @override
  String get coverageAddReturn => 'Добавить срок возврата';

  @override
  String get coverageKindExtended => 'Расширенная гарантия';

  @override
  String get coverageKindReturn => 'Срок возврата';

  @override
  String get coverageNameLabel => 'Название (необязательно)';

  @override
  String get coverageStartLabel => 'Дата начала';

  @override
  String get coverageEndLabel => 'Дата окончания';

  @override
  String get coverageReturnEndLabel => 'Вернуть до';

  @override
  String get coverageProviderLabel => 'Поставщик (необязательно)';

  @override
  String get coverageCostLabel => 'Стоимость (необязательно)';

  @override
  String coverageDaysChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String coverageMonthsChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяца',
      many: '$count месяцев',
      few: '$count месяца',
      one: '$count месяц',
    );
    return '$_temp0';
  }

  @override
  String coverageUntil(String date) {
    return 'До $date';
  }

  @override
  String get coverageStateActive => 'Действует';

  @override
  String get coverageStateEnded => 'Истекла';

  @override
  String get coverageStateUpcoming => 'Ещё не началась';

  @override
  String get errCoverageEndRequired => 'Выберите дату окончания';

  @override
  String get errCoverageEndBeforeStart => 'Дата окончания раньше даты начала';

  @override
  String errTooManyCoverages(int max) {
    return 'Не более $max покрытий на вещь';
  }

  @override
  String get errReturnWindowDuplicate => 'У этой вещи уже есть срок возврата';

  @override
  String get detailSectionCoverage => 'Другое покрытие';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Осталось $days дня на возврат',
      many: 'Осталось $days дней на возврат',
      few: 'Осталось $days дня на возврат',
      one: 'Остался $days день на возврат',
      zero: 'Последний день для возврата',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item можно вернуть до $date.';
  }

  @override
  String get notifHiddenReturnBody =>
      'Скоро заканчивается срок возврата. Откройте приложение, чтобы посмотреть.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'Полученные файлы';

  @override
  String sharedCount(int count) {
    return 'Файлов: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'Пропущено файлов: $count.';
  }

  @override
  String get sharedLimits =>
      'За один раз — до 10 изображений или PDF, до 25 МБ каждый.';

  @override
  String get sharedCreate => 'Создать новую вещь';

  @override
  String get sharedAttach => 'Прикрепить к имеющейся вещи';

  @override
  String get sharedPickItem => 'Выберите вещь';

  @override
  String get sharedAttachAction => 'Прикрепить';

  @override
  String get sharedWaiting =>
      'Полученные файлы ожидают. Они появятся, когда вы закончите здесь.';

  @override
  String sharedAttached(String name, int count) {
    return 'Прикреплено файлов к «$name»: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'Прикреплено файлов: $saved из $total';
  }

  @override
  String get sweepTitle => 'Добавить по комнатам';

  @override
  String get sweepHint => 'Обойдите дом и снимайте вещи одну за другой';

  @override
  String get sweepPickRoom => 'В какой вы комнате?';

  @override
  String get sweepNext => 'Следующая вещь';

  @override
  String sweepAdded(int count) {
    return 'Добавлено вещей: $count';
  }

  @override
  String sweepMissing(int count) {
    return 'Вещей без гарантии: $count. Укажите её, чтобы получить напоминание до окончания срока.';
  }

  @override
  String get sweepHome => 'На главную';

  @override
  String get sweepAnotherRoom => 'Добавить другую комнату';

  @override
  String get sameReceiptTitle => 'Добавить вещь из этого чека';

  @override
  String sameReceiptPriceOf(String name) {
    return 'Цена: $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'Возможно, это общая сумма чека. Укажите цену только этой вещи.';

  @override
  String get scanLabelAction => 'Сканировать этикетку устройства';

  @override
  String get readAgainAction => 'Прочитать снова';

  @override
  String get readSheetTitle => 'Найденные данные';

  @override
  String get readCheckHint =>
      'Сверьте каждый код с оригиналом: 0 и O, 1 и I легко перепутать.';

  @override
  String readCurrentValue(String value) {
    return 'Сохранено: $value';
  }

  @override
  String get readReceiptTotal => 'Сумма чека';

  @override
  String get readApply => 'Применить';

  @override
  String get readNothing =>
      'Не удалось прочитать данные. Лучше всего подходит чёткое фото вблизи.';

  @override
  String get readNothingNew => 'Ничего нового: эти данные уже сохранены.';

  @override
  String get missingLabel => 'Не хватает';

  @override
  String get missingWarranty => 'Без гарантии';

  @override
  String get missingReceipt => 'Без чека';

  @override
  String get missingPhoto => 'Без фото';

  @override
  String get missingSerial => 'Без серийного номера';

  @override
  String healthScore(int percent) {
    return 'Данные заполнены на $percent%';
  }

  @override
  String healthNoWarranty(int count) {
    return 'Вещей без гарантии: $count';
  }

  @override
  String healthNoReceipt(int count) {
    return 'Вещей без чека: $count';
  }

  @override
  String healthNoPhoto(int count) {
    return 'Вещей без фото: $count';
  }

  @override
  String get digestTitle => 'Итоги месяца';

  @override
  String digestExpiring(int count, int days) {
    return 'Гарантий закончится в ближайшие $days дней: $count';
  }

  @override
  String digestIncomplete(int count) {
    return 'Вещей с неполными данными: $count';
  }

  @override
  String get digestBackup => 'Нет резервной копии более 30 дней';

  @override
  String get setDigest => 'Ежемесячная сводка';

  @override
  String get setDigestHint =>
      '1-го числа; пропускается, если сообщать не о чем';

  @override
  String get checkupTitle => 'Проверка до конца гарантии';

  @override
  String get checkupOk => 'В порядке';

  @override
  String get checkupProblem => 'Проблема';

  @override
  String get checkupAllGood => 'Всё в порядке';

  @override
  String get checkupHint => 'Ответьте на все пункты, чтобы завершить.';

  @override
  String get checkupClaim => 'Обратиться по гарантии';

  @override
  String get checkupContactSeller =>
      'Обратитесь в магазин, где вы купили вещь, и возьмите сохранившиеся документы о покупке.';

  @override
  String get checkupDisclaimer =>
      'Это подсказки для самостоятельной проверки. Они не заменяют мастера и условия гарантии производителя. Не разбирайте устройство.';

  @override
  String get checkupAllGoodSnack => 'Всё выглядит хорошо';

  @override
  String get notifActionCheck => 'Проверить';

  @override
  String get checkScreen => 'На экране нет битых пикселей, полос и пятен';

  @override
  String get checkTvSpeakers => 'Динамики звучат чисто, без треска';

  @override
  String get checkTvPorts => 'Порты HDMI и USB распознают устройства';

  @override
  String get checkTvWifi => 'Wi-Fi не теряет соединение';

  @override
  String get checkTvRemote => 'Пульт и кнопки работают';

  @override
  String get checkTouch => 'Сенсор реагирует в каждом углу';

  @override
  String get checkBattery => 'Батарея не разряжается быстро и не вздулась';

  @override
  String get checkCharging => 'Зарядка идёт стабильно';

  @override
  String get checkSoundAndCamera => 'Динамик, микрофон и камера работают';

  @override
  String get checkKeyboard => 'Клавиатура и тачпад работают';

  @override
  String get checkLaptopPorts => 'Зарядка и все порты работают';

  @override
  String get checkLaptopHeat => 'Вентилятор не шумит, перегрева нет';

  @override
  String get checkCooling => 'Охлаждает быстро и равномерно';

  @override
  String get checkDripping => 'Из внутреннего блока не капает вода';

  @override
  String get checkNoise => 'Нет необычного шума и вибрации';

  @override
  String get checkSmell => 'Нет необычного запаха';

  @override
  String get checkAcRemote => 'Пульт и все режимы работают';

  @override
  String get checkWashCycle => 'Стирка, полоскание и отжим проходят до конца';

  @override
  String get checkWaterLeak => 'Нет протечек воды';

  @override
  String get checkDoorSeal => 'Дверца и уплотнитель закрываются плотно';

  @override
  String get checkControls => 'Кнопки и панель управления работают';

  @override
  String get checkFridgeCold => 'В холодильнике и морозилке достаточно холодно';

  @override
  String get checkFrost => 'Нет необычного скопления воды или инея';

  @override
  String get checkLightAndPanel => 'Подсветка и панель управления работают';

  @override
  String get checkLikeNew => 'Работает так же хорошо, как новая вещь';

  @override
  String get checkDamage => 'Ничего не треснуло, не расшаталось и не погнулось';

  @override
  String get checkMovingParts => 'Кнопки, замки и подвижные части работают';

  @override
  String get checkUnusualSigns => 'Нет необычного шума, запаха и нагрева';

  @override
  String get checkAccessories => 'Аксессуары из комплекта ещё работают';

  @override
  String get claimTitle => 'Что-то сломалось?';

  @override
  String claimRow(String status) {
    return 'Гарантийное обращение: $status';
  }

  @override
  String get claimStatusDraft => 'Не отправлено';

  @override
  String get claimStatusSubmitted => 'Отправлено';

  @override
  String get claimStatusResolved => 'Завершено';

  @override
  String get claimStatusRejected => 'Отклонено';

  @override
  String get claimCoverTitle => 'Гарантия ещё действует?';

  @override
  String get claimCoverOwn => 'Действует собственная гарантия';

  @override
  String claimReturnOpen(String date) {
    return 'Возврат возможен до $date';
  }

  @override
  String get claimPapersTitle => 'Документы';

  @override
  String get claimPaperHave => 'Есть';

  @override
  String get claimPaperMissing => 'Нет';

  @override
  String get claimContactTitle => 'Контакты';

  @override
  String claimContactSeller(String retailer) {
    return 'Куплено в $retailer';
  }

  @override
  String get claimFaultTitle => 'Что не так';

  @override
  String get claimFaultHint => 'Опишите неисправность и когда она проявляется';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Фото неисправности ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Добавить фото';

  @override
  String get kindFaultPhoto => 'Фото неисправности';

  @override
  String get claimRecordTitle => 'Записать обращение';

  @override
  String get claimFieldStatus => 'Статус';

  @override
  String get claimFieldDate => 'Дата отправки';

  @override
  String get claimFieldReference => 'Номер обращения';

  @override
  String get claimFollowUp => 'Напомнить проверить ход';

  @override
  String get claimFollowUpDate => 'Дата напоминания';

  @override
  String get claimFollowUpTitle => 'Проверить гарантийное обращение';

  @override
  String get claimMarkSent => 'Отметить как отправленное';

  @override
  String get claimSaved => 'Сохранено';

  @override
  String get claimClosedSnack => 'Обращение закрыто';

  @override
  String get claimDelete => 'Удалить обращение';

  @override
  String get claimDeleteConfirm =>
      'Удалить это обращение и фото неисправности?';

  @override
  String claimCheckFailed(String text) {
    return 'Не в порядке: $text';
  }

  @override
  String get claimPackTitle => 'Документы для гарантийного обращения';

  @override
  String get claimPackAction => 'Экспортировать документы';

  @override
  String get claimPackMainWarranty => 'Основная гарантия';

  @override
  String get claimPackWarning =>
      'Этот файл содержит серийный номер, чек и ваши фото неисправности. Передавайте его только производителю или магазину.';

  @override
  String get claimPackSave => 'Сохранить на устройстве';

  @override
  String get claimLookup => 'Проверить гарантию на сайте производителя';

  @override
  String get claimLookupHint => 'Серийный номер будет скопирован';

  @override
  String get serviceTitle => 'История обслуживания';

  @override
  String serviceRow(int count) {
    return 'История обслуживания ($count)';
  }

  @override
  String get serviceEmptyTitle => 'Ремонтов пока нет';

  @override
  String get serviceEmptyBody =>
      'Запишите ремонт, чтобы хранить его дату, стоимость и счёт вместе с этой вещью.';

  @override
  String get repairTitle => 'Ремонт';

  @override
  String get repairAdd => 'Добавить ремонт';

  @override
  String get repairFieldDate => 'Дата ремонта';

  @override
  String get repairFieldDescription => 'Что было сделано';

  @override
  String get repairDescriptionHint => 'Например: заменена плата питания';

  @override
  String get repairErrDescription => 'Опишите, что было сделано';

  @override
  String get repairMoreDetails => 'Добавить подробности';

  @override
  String get repairFieldProvider => 'Кто ремонтировал';

  @override
  String get repairFieldCost => 'Стоимость';

  @override
  String get repairFieldWarrantyEnd => 'Гарантия на ремонт до';

  @override
  String get repairErrWarrantyEnd => 'Не может быть раньше даты ремонта';

  @override
  String repairWarrantyUntil(String date) {
    return 'Гарантия на ремонт до $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count из $max';
  }

  @override
  String get repairAddBill => 'Добавить счёт';

  @override
  String get repairSaved => 'Ремонт сохранён';

  @override
  String get repairDelete => 'Удалить ремонт';

  @override
  String get repairDeleteConfirm => 'Удалить этот ремонт и его счета?';

  @override
  String get claimRecordRepairTitle => 'Записать ремонт?';

  @override
  String get claimRecordRepairBody =>
      'Храните дату, стоимость и счёт этого ремонта вместе с вещью.';

  @override
  String get claimRecordRepairSkip => 'Не сейчас';

  @override
  String get notifRepairTitle => 'Гарантия на ремонт скоро закончится';

  @override
  String get notifRepairTitleToday =>
      'Гарантия на ремонт заканчивается сегодня';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: гарантия на ремонт действует до $date.';
  }

  @override
  String get repairRemindPro => 'Напоминания доступны в Premium';

  @override
  String get benefitMaintenance => 'Планы обслуживания без ограничений';

  @override
  String get maintTitle => 'Обслуживание';

  @override
  String maintRow(int count) {
    return 'Обслуживание ($count)';
  }

  @override
  String get maintSuggestRow => 'Что нужно делать регулярно';

  @override
  String get maintSuggestHint => 'Рекомендации – их можно изменить';

  @override
  String get maintAdd => 'Добавить';

  @override
  String get maintAddOwn => 'Добавить другую задачу';

  @override
  String maintAdded(String title) {
    return 'Добавлено: $title';
  }

  @override
  String get maintEmptyTitle => 'Обслуживание не запланировано';

  @override
  String get maintEmptyBody =>
      'Добавьте повторяющуюся задачу, например чистку или проверку.';

  @override
  String get maintRecordDate => 'Дата выполнения';

  @override
  String get maintRecordPlace => 'Кто выполнил';

  @override
  String get maintRecordDelete => 'Удалить запись об обслуживании';

  @override
  String get maintRecordDeleteConfirm =>
      'Удалить эту запись об обслуживании? План останется.';

  @override
  String get taskAcFilter => 'Очистить воздушный фильтр';

  @override
  String get taskAcService => 'Полное обслуживание кондиционера';

  @override
  String get taskWaterFilter => 'Заменить фильтр для воды';

  @override
  String get taskWaterTank => 'Очистить бак для воды';

  @override
  String get taskWasherDrum => 'Очистить барабан';

  @override
  String get taskWasherFilter => 'Очистить сливной фильтр';

  @override
  String get taskFridgeSeal => 'Очистить уплотнитель двери';

  @override
  String get taskFridgeCoil => 'Очистить конденсатор';

  @override
  String get taskTyres => 'Проверить шины';

  @override
  String get taskVehicleService => 'Плановое ТО автомобиля';

  @override
  String get taskLaptopVents => 'Очистить вентиляционные отверстия';

  @override
  String get calendarAdd => 'Добавить в календарь';

  @override
  String calendarEventTitle(String item) {
    return '$item: гарантия заканчивается';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle =>
      'Автоматическое резервное копирование не работает';

  @override
  String get notifAutoBackupBodyAction =>
      'Откройте приложение, чтобы заново выбрать папку для резервных копий или ввести пароль резервной копии.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'Уже 3 дня не удаётся сохранить резервную копию. Откройте приложение, чтобы проверить папку для резервных копий.';

  @override
  String get benefitAutoBackup =>
      'Автоматические резервные копии, несколько версий';

  @override
  String get autoBackupTitle => 'Автоматическое резервное копирование';

  @override
  String get autoBackupRowOff => 'Само сохраняет копии в выбранную вами папку';

  @override
  String get autoBackupRowPaused => 'Приостановлено';

  @override
  String get autoBackupRowNotWorking => 'Не работает';

  @override
  String get autoBackupIntro =>
      'Smart Warranty сохраняет зашифрованную резервную копию в выбранную вами папку, раз в день или раз в неделю, когда данные изменились. Без вашего пароля никто не откроет эти файлы.';

  @override
  String get autoBackupPausedTitle =>
      'Приостановлено после сброса ключа шифрования';

  @override
  String get autoBackupPausedBody =>
      'В копиях, которые уже лежат в папке, ваши фото и чеки сохранились. Если они нужны, сначала восстановите одну из них: новые копии постепенно вытеснят старые.';

  @override
  String get autoBackupResume => 'Продолжить копирование';

  @override
  String get autoBackupNoPremiumTitle => 'Приостановлено: срок Premium истёк';

  @override
  String get autoBackupNoPremiumBody =>
      'Папка, пароль и сохранённые копии остаются. Автоматическое копирование возобновится, когда вы продлите Premium.';

  @override
  String get autoBackupFolderLostTitle => 'Нет доступа к папке резервных копий';

  @override
  String get autoBackupFolderLostBody =>
      'У приложения больше нет доступа к папке, или папка удалена. Выберите папку заново. Пароль остаётся прежним.';

  @override
  String get autoBackupKeyLostTitle => 'Задайте пароль резервной копии заново';

  @override
  String get autoBackupKeyLostBody =>
      'На этом телефоне больше нет ключа автоматических резервных копий. Задайте пароль заново, чтобы продолжить.';

  @override
  String get autoBackupFailingBody =>
      'Уже несколько дней не удаётся сохранить резервную копию. Проверьте, что папка на месте и в ней есть свободное место, затем создайте копию сейчас.';

  @override
  String get autoBackupRetrying =>
      'Последнюю копию не удалось сохранить. Приложение повторит попытку само.';

  @override
  String get autoBackupOnDeviceTitle =>
      'Резервные копии лежат на этом же телефоне';

  @override
  String get autoBackupOnDeviceBody =>
      'Если телефон потеряется или сломается, они пропадут вместе с ним. Выберите папку на карте памяти или папку, которую другое приложение синхронизирует с облаком, либо время от времени сохраняйте копию в другом месте.';

  @override
  String autoBackupVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count копии в папке',
      many: '$count копий в папке',
      few: '$count копии в папке',
      one: '$count копия в папке',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupNow => 'Создать копию сейчас';

  @override
  String get autoBackupRunning => 'Создание копии…';

  @override
  String get autoBackupSaved => 'Копия сохранена';

  @override
  String get autoBackupUpToDate => 'Копия уже актуальна';

  @override
  String get autoBackupBusy =>
      'Сейчас идёт другое копирование или восстановление. Повторите попытку чуть позже.';

  @override
  String get autoBackupFailed => 'Не удалось сохранить копию';

  @override
  String get autoBackupOptions => 'Расписание и содержимое';

  @override
  String get autoBackupFrequency => 'Как часто';

  @override
  String get autoBackupDaily => 'Каждый день';

  @override
  String get autoBackupWeekly => 'Каждую неделю';

  @override
  String get autoBackupKeep => 'Сколько копий хранить';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'Примерно $size на копию × $count';
  }

  @override
  String get autoBackupFolderSection => 'Папка и пароль';

  @override
  String get autoBackupFolder => 'Папка';

  @override
  String get autoBackupChangeFolderTitle => 'Сменить папку?';

  @override
  String get autoBackupChangeFolderBody =>
      'Копии в текущей папке останутся там. Приложение сохранит полную копию в новую папку.';

  @override
  String get autoBackupChooseFolder => 'Выбрать папку';

  @override
  String get autoBackupCheckPassword => 'Проверить пароль';

  @override
  String get autoBackupCheckRight => 'Пароль верный';

  @override
  String get autoBackupCheckWrong => 'Это не пароль резервной копии';

  @override
  String get autoBackupChangePassword => 'Сменить пароль';

  @override
  String get autoBackupChangePasswordNote =>
      'Новый пароль действует для копий, которые создаются с этого момента. Копии, уже лежащие в папке, по-прежнему открываются старым паролем.';

  @override
  String get autoBackupPasswordChanged => 'Пароль изменён';

  @override
  String get autoBackupOffTitle =>
      'Отключить автоматическое резервное копирование?';

  @override
  String get autoBackupOffBody =>
      'Сохранённые копии останутся в папке. Чтобы включить его снова, нужно будет ещё раз задать пароль и выбрать папку.';

  @override
  String get autoBackupOffConfirm => 'Отключить';

  @override
  String get autoBackupFolderHeading => 'Выберите, куда сохранять копии';

  @override
  String get autoBackupFolderHintOwn =>
      'Создайте или выберите отдельную папку, например Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'Чтобы копии пережили потерю телефона, выберите папку на карте памяти или папку, которую другое приложение синхронизирует с облаком.';

  @override
  String get backupBannerBodyOnDevice =>
      'Автоматические резервные копии сохраняются на этом телефоне. Сохраните ещё одну копию в другом месте.';

  @override
  String get autoBackupNoticeBody =>
      'Новые копии не сохраняются, пока вы не проверите настройки.';

  @override
  String get autoBackupInvite =>
      'Включить автоматическое резервное копирование';

  @override
  String get diagnosticsAutoBackupError =>
      'Ошибка автоматического резервного копирования';

  @override
  String get ownershipTitle => 'Стоимость владения';

  @override
  String get ownershipLocked =>
      'Узнайте с Premium, во что на самом деле обходятся ваши вещи';

  @override
  String get ownershipOpen => 'Подробнее';

  @override
  String get ownershipSpent => 'Всего потрачено';

  @override
  String get ownershipPurchase => 'Покупка';

  @override
  String ownershipPerYear(String amount) {
    return '$amount в год';
  }

  @override
  String get ownershipByYear => 'Расходы по годам';

  @override
  String get ownershipByCategory => 'Расходы по категориям';

  @override
  String get ownershipNoDate => 'Без даты';

  @override
  String ownershipCovered(String percent) {
    return '$percent стоимости покупок ещё на гарантии';
  }

  @override
  String get ownershipItems => 'Вещи по расходам в год';

  @override
  String get ownershipEstimate => 'Оценочная текущая стоимость';

  @override
  String get ownershipEstimateNote =>
      'Оценка: цена равномерно снижается за срок службы категории. Это не экспертная оценка.';

  @override
  String ownershipUndated(String items) {
    return 'Без даты покупки не оценены: $items';
  }

  @override
  String get ownershipLifetimes => 'Сроки службы вещей';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count года',
      many: '$count лет',
      few: '$count года',
      one: '$count год',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'На ремонт ушло $percent цены покупки. Сравните с ценой новой вещи.';
  }

  @override
  String get benefitOwnership =>
      'Стоимость владения: ремонт, обслуживание и ценность';
}
