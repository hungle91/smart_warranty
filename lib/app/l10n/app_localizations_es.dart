// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Inicio';

  @override
  String get homeEmpty => 'Aún no hay artículos';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get categoriesAndRooms => 'Categorías y habitaciones';

  @override
  String get categoriesTab => 'Categorías';

  @override
  String get roomsTab => 'Habitaciones';

  @override
  String get unnamedItem => 'Sin nombre';

  @override
  String get uncategorized => 'Sin categoría';

  @override
  String get createNew => 'Crear nuevo';

  @override
  String get searchHint => 'Buscar';

  @override
  String get noResults => 'Sin resultados';

  @override
  String get actionRename => 'Cambiar nombre';

  @override
  String get actionHide => 'Ocultar';

  @override
  String get actionUnhide => 'Mostrar';

  @override
  String get actionDelete => 'Eliminar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionSave => 'Guardar';

  @override
  String get hiddenBadge => 'Oculto';

  @override
  String get newCategoryTitle => 'Nueva categoría';

  @override
  String get newRoomTitle => 'Nueva habitación';

  @override
  String get renameTitle => 'Cambiar nombre';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get errNameRequired => 'El nombre es obligatorio';

  @override
  String get errNameTooLong => 'El nombre debe tener 40 caracteres o menos';

  @override
  String get errNameDuplicate => 'Este nombre ya está en uso';

  @override
  String get errGeneric => 'Algo salió mal. Inténtelo de nuevo.';

  @override
  String deleteTitle(String name) {
    return '¿Eliminar «$name»?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos pasarán a Sin categoría.',
      one: '1 artículo pasará a Sin categoría.',
      zero: 'No hay artículos afectados.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'Televisor';

  @override
  String get catMobile => 'Teléfono';

  @override
  String get catLaptop => 'Ordenador';

  @override
  String get catAirConditioner => 'Aire acondicionado';

  @override
  String get catWashingMachine => 'Lavadora';

  @override
  String get catRefrigerator => 'Refrigerador';

  @override
  String get catWaterPurifier => 'Purificador de agua';

  @override
  String get catVehicle => 'Vehículo';

  @override
  String get catElectrical => 'Electricidad / inversor';

  @override
  String get catFurniture => 'Muebles';

  @override
  String get catTools => 'Herramientas';

  @override
  String get catJewelry => 'Joyas';

  @override
  String get catOther => 'Otro';

  @override
  String get roomLiving => 'Sala de estar';

  @override
  String get roomBedroom => 'Dormitorio';

  @override
  String get roomKitchen => 'Cocina';

  @override
  String get roomBathroom => 'Baño';

  @override
  String get roomOffice => 'Despacho';

  @override
  String get roomGarage => 'Garaje';

  @override
  String get roomBalcony => 'Balcón';

  @override
  String get itemFormNewTitle => 'Añadir artículo';

  @override
  String get itemFormEditTitle => 'Editar artículo';

  @override
  String get closeTooltip => 'Cerrar';

  @override
  String get fieldName => 'Nombre del artículo';

  @override
  String get requiredMark => 'obligatorio';

  @override
  String get fieldCategory => 'Categoría';

  @override
  String get fieldRoom => 'Habitación';

  @override
  String get sectionPurchase => 'Compra';

  @override
  String get fieldPurchaseDate => 'Fecha de compra';

  @override
  String get fieldPrice => 'Precio';

  @override
  String get fieldCurrency => 'Moneda';

  @override
  String get fieldRetailer => 'Tienda';

  @override
  String get sectionWarranty => 'Garantía';

  @override
  String get modeMonths => 'Meses';

  @override
  String get modeUntil => 'Fecha de vencimiento';

  @override
  String get fieldMonths => 'Meses';

  @override
  String get monthsSuffix => 'meses';

  @override
  String get fieldExpiryDate => 'La garantía vence el';

  @override
  String warrantyExpires(String date) {
    return 'Vence: $date';
  }

  @override
  String get sectionProduct => 'Detalles del producto';

  @override
  String get fieldBrand => 'Marca';

  @override
  String get fieldModel => 'Modelo';

  @override
  String get fieldSerial => 'Número de serie';

  @override
  String get fieldBarcode => 'Código de barras';

  @override
  String get fieldInvoiceNo => 'Número de factura';

  @override
  String get fieldNotes => 'Notas';

  @override
  String get clearDate => 'Borrar fecha';

  @override
  String get errItemNameTooLong =>
      'El nombre debe tener 160 caracteres o menos';

  @override
  String get errPurchaseInFuture => 'La fecha de compra no puede ser futura';

  @override
  String get errNeedPurchaseDate =>
      'Se necesita la fecha de compra para calcular el vencimiento';

  @override
  String get errEndBeforePurchase =>
      'El vencimiento no puede ser anterior a la fecha de compra';

  @override
  String get errPriceNegative => 'El precio no puede ser negativo';

  @override
  String get errPriceInvalid => 'Introduzca un importe válido';

  @override
  String get errMonthsRange => 'Introduzca de 0 a 600 meses';

  @override
  String errFieldTooLong(int max) {
    return 'Demasiado largo (máximo $max caracteres)';
  }

  @override
  String get discardTitle => '¿Descartar los cambios?';

  @override
  String get discardKeepEditing => 'Seguir editando';

  @override
  String get discardConfirm => 'Descartar';

  @override
  String get draftFoundTitle => 'Tiene un borrador sin guardar';

  @override
  String get draftRestore => 'Restaurar';

  @override
  String get saveErrNotFound => 'Este artículo ya no existe.';

  @override
  String get saveErrStale =>
      'Este artículo se modificó en otro lugar. Vuelva atrás y ábralo de nuevo.';

  @override
  String get saveErrCrypto =>
      'No se pudieron proteger o leer los datos cifrados.';

  @override
  String get saveErrStorage => 'No hay suficiente espacio de almacenamiento.';

  @override
  String get loadErrCrypto =>
      'No se pueden leer los datos cifrados. Restaure una copia de seguridad.';

  @override
  String get loadErrNotFound => 'Artículo no encontrado.';

  @override
  String get navReminders => 'Recordatorios';

  @override
  String get navReports => 'Informes';

  @override
  String get emptyHomeTitle => 'Empiece por su artículo más caro';

  @override
  String get emptyHomeBody =>
      'Añada su primer artículo y Smart Warranty seguirá su garantía y le avisará antes de que venza.';

  @override
  String get emptyHomeAction => 'Añadir artículo';

  @override
  String get homeGreetingMorning => 'Buenos días';

  @override
  String get homeGreetingNoon => 'Buen mediodía';

  @override
  String get homeGreetingAfternoon => 'Buenas tardes';

  @override
  String get homeGreetingEvening => 'Buenas noches';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Añadir un artículo';

  @override
  String get quickAddScanReceipt => 'Escanear un recibo';

  @override
  String get quickAddScanReceiptHint => 'Rellena nombre, fecha y precio';

  @override
  String get quickAddManual => 'Introducir manualmente';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count escaneos gratuitos este mes',
      one: 'Queda 1 escaneo gratuito este mes',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'No quedan escaneos gratuitos este mes';

  @override
  String quickAddOcrBadge(int count) {
    return 'Quedan $count';
  }

  @override
  String get quickAddManualHint => 'Solo escribe el nombre';

  @override
  String get quickAddPickPhoto => 'Foto';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr =>
      'El archivo se adjuntará, no se leerá automáticamente';

  @override
  String get receiptTip =>
      'Coloque el recibo sobre una superficie oscura y con buena luz';

  @override
  String get cameraPrimerBody =>
      '¿Permitir el acceso a la cámara para fotografiar el recibo? La foto se queda en su dispositivo.';

  @override
  String get cameraDeniedBody =>
      'No se concedió el acceso a la cámara. Aún puede elegir una foto existente.';

  @override
  String get cameraBlockedBody =>
      'El acceso a la cámara está desactivado. Actívelo en los ajustes del sistema o elija una foto existente.';

  @override
  String get cameraAllow => 'Permitir';

  @override
  String get cameraChoosePhoto => 'Elegir foto';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get actionClose => 'Cerrar';

  @override
  String get fabAddItem => 'Añadir artículo';

  @override
  String itemDeleted(String name) {
    return '$name eliminado';
  }

  @override
  String get actionUndo => 'Deshacer';

  @override
  String get actionRestore => 'Restaurar';

  @override
  String get recentlyDeletedTitle => 'Eliminados recientemente';

  @override
  String get recentlyDeletedEmpty => 'No se ha eliminado nada';

  @override
  String get recentlyDeletedNote =>
      'Los artículos eliminados se conservan 30 días para que pueda restaurarlos.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'quedan $count días',
      one: 'queda 1 día',
    );
    return 'Eliminado el $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '$name restaurado';
  }

  @override
  String restoreItemSemantics(String name) {
    return 'Restaurar $name';
  }

  @override
  String get actionEdit => 'Editar';

  @override
  String menuActionsFor(String name) {
    return 'Acciones para $name';
  }

  @override
  String get menuActions => 'Acciones';

  @override
  String get statusActive => 'En garantía';

  @override
  String get statusExpiringSoon => 'Vence pronto';

  @override
  String get statusExpired => 'Garantía vencida';

  @override
  String get statusNone => 'Sin información de garantía';

  @override
  String get remainingLastDay => 'Hoy es el último día de garantía';

  @override
  String get expiredYesterday => 'Venció ayer';

  @override
  String get warrantyNoInfo => 'Aún no hay información de garantía';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return 'Quedan $text';
  }

  @override
  String expiredAgo(String text) {
    return 'Venció hace $text';
  }

  @override
  String get attachStripLabel => 'Adjuntos';

  @override
  String get attachAddPhoto => 'Foto';

  @override
  String get attachAddReceipt => 'Recibo';

  @override
  String get attachSheetTitle => 'Añadir un archivo';

  @override
  String get attachKindHeading => 'Tipo de archivo';

  @override
  String get kindPhoto => 'Foto';

  @override
  String get kindReceipt => 'Recibo';

  @override
  String get kindWarrantyCard => 'Tarjeta de garantía';

  @override
  String get kindManual => 'Manual';

  @override
  String get kindServiceBill => 'Factura de servicio';

  @override
  String get kindOther => 'Otro';

  @override
  String get attachSourceCamera => 'Hacer una foto';

  @override
  String get attachSourceGallery => 'Elegir una foto';

  @override
  String get attachSourcePdf => 'Elegir un PDF';

  @override
  String get attachRemove => 'Quitar archivo';

  @override
  String get attachProcessing => 'Procesando archivo';

  @override
  String get actionProcessing => 'Procesando';

  @override
  String get attachErrStorageFull =>
      'El almacenamiento está lleno. Libere espacio e inténtelo de nuevo.';

  @override
  String get attachErrTooLarge =>
      'Este archivo es demasiado grande (máximo 25 MB).';

  @override
  String get attachErrUnsupported =>
      'Solo se admiten archivos JPEG, PNG, WebP y PDF.';

  @override
  String get attachErrCorrupt => 'No se pudo leer este archivo.';

  @override
  String get attachErrNotFound => 'No se encontró el archivo.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Artículo guardado, pero no se pudieron adjuntar $count archivos.',
      one: 'Artículo guardado, pero no se pudo adjuntar 1 archivo.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Duplicar';

  @override
  String get actionShareInfo => 'Compartir información';

  @override
  String savedNamed(String name) {
    return 'Se guardó $name';
  }

  @override
  String get itemDuplicated => 'Artículo duplicado';

  @override
  String get openInvoice => 'Abrir recibo';

  @override
  String get addWarrantyInfo => 'Añadir garantía';

  @override
  String get detailSectionProduct => 'Producto';

  @override
  String get serialShow => 'Mostrar';

  @override
  String get serialHide => 'Ocultar';

  @override
  String get serialCopy => 'Copiar';

  @override
  String get serialCopied => 'Número de serie copiado';

  @override
  String itemCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Fotos y documentos ($count)';
  }

  @override
  String get viewerActionShare => 'Compartir';

  @override
  String get viewerActionChangeKind => 'Cambiar tipo';

  @override
  String get viewerChangeKindTitle => 'Cambiar tipo de archivo';

  @override
  String get viewerEncryptedNote =>
      'Los archivos están cifrados en este dispositivo. Al compartir, se envía una copia descifrada.';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'Página $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'Página $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return 'Página $page de $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'Solo se muestran las primeras $count páginas';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, archivo $index de $total';
  }

  @override
  String get homeSearchHint => 'Buscar artículos, marca, serie…';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get filterAll => 'Todos';

  @override
  String get sortLabel => 'Ordenar';

  @override
  String get sortExpiry => 'Los que vencen antes';

  @override
  String get sortName => 'Nombre';

  @override
  String get sortPurchaseDate => 'Fecha de compra';

  @override
  String get sortPrice => 'Precio';

  @override
  String get noMatchesTitle => 'No se encontraron artículos';

  @override
  String get clearFilters => 'Borrar filtros';

  @override
  String get settingsExpiringTitle => 'Umbral de «Vence pronto»';

  @override
  String get settingsExpiringHint =>
      'Los artículos cuya garantía termina en este número de días se consideran de vencimiento próximo.';

  @override
  String get attentionTitle => 'Requiere atención';

  @override
  String get overviewSubtitle => 'Todas tus garantías en un solo lugar';

  @override
  String get ringCaption => 'en garantía';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent% de los artículos con fecha en garantía, $inWarranty de $tracked: $active con tiempo de sobra, $soon por vencer, $expired vencidas';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return 'En garantía: $inWarranty de $tracked con fecha';
  }

  @override
  String get overviewLegendActive => 'Con tiempo de sobra';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, toca para filtrar';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '1 artículo',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Valor total de los artículos comprados';

  @override
  String get reportsAddPrice =>
      'Añada un precio de compra para ver el valor total';

  @override
  String reportsActive(int count) {
    return '$count en garantía';
  }

  @override
  String get reportsTimelineTitle =>
      'Garantías que vencen en los próximos 12 meses';

  @override
  String reportsTimelinePeak(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '1 artículo',
    );
    return 'Máximo: $month, $_temp0';
  }

  @override
  String get reportsTimelineNone =>
      'Ninguna garantía vence en los próximos 12 meses';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'Gráfico de barras de los vencimientos de garantía en los próximos 12 meses. La tabla de abajo enumera cada mes.';

  @override
  String get reportsTableToggle => 'Ver como tabla';

  @override
  String get reportsTableMonth => 'Mes';

  @override
  String get reportsTableCount => 'Artículos que vencen';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count artículos';
  }

  @override
  String get reportsBreakdownTitle => 'Por habitación';

  @override
  String get benefitBreakdown =>
      'Desglose del valor por habitación y categoría';

  @override
  String get reportsBreakdownByCategory => 'Por categoría';

  @override
  String get reportsNoRoom => 'Sin habitación';

  @override
  String reportsBreakdownRest(int count) {
    return 'Otras ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return 'No incluye $items en otras monedas';
  }

  @override
  String get reportsBreakdownLocked =>
      'Mira cuánto vale cada habitación con Premium';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'Exportar informe PDF para el seguro';

  @override
  String get reportPdfTitle => 'Informe de garantías para el seguro';

  @override
  String reportPdfGenerated(String date) {
    return 'Generado el $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Propietario: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Artículos: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'En garantía: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Valor total: $amount';
  }

  @override
  String get reportPdfColumnItem => 'Artículo';

  @override
  String get reportPdfColumnBrandModel => 'Marca / modelo';

  @override
  String get reportPdfColumnSerial => 'N.º de serie';

  @override
  String get reportPdfColumnPurchased => 'Comprado';

  @override
  String get reportPdfColumnPrice => 'Precio';

  @override
  String get reportPdfColumnStatus => 'Garantía';

  @override
  String get reportPdfAppendix => 'Anexo: recibos';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Recibo: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return 'No se pudieron incluir $count imágenes en este informe';
  }

  @override
  String get reportPdfFooter => 'Precios según los registró el propietario';

  @override
  String reportPdfPage(String page, String total) {
    return 'Página $page / $total';
  }

  @override
  String get reportExportTitle => 'Informe PDF para el seguro';

  @override
  String get reportScopeTitle => 'Qué incluir';

  @override
  String get reportScopeStatus => 'Estado';

  @override
  String get reportScopePick => 'Elegir…';

  @override
  String get reportOptPhotos => 'Incluir fotos de los artículos';

  @override
  String get reportOptReceipts => 'Incluir recibos en el anexo';

  @override
  String get reportOptMask => 'Ocultar números de serie';

  @override
  String get reportOptMaskHint => 'Solo se muestran los últimos 4 caracteres';

  @override
  String get reportOptOwner => 'Nombre del propietario (opcional)';

  @override
  String get reportPreviewTitle => 'Vista previa de la página 1';

  @override
  String get reportPreviewEmpty => 'No hay artículos en este alcance';

  @override
  String get reportPreviewFailed => 'No se pudo mostrar la vista previa';

  @override
  String get reportExportAction => 'Exportar y compartir';

  @override
  String reportGenerating(int done, int total) {
    return 'Creando PDF… $done/$total artículos';
  }

  @override
  String get reportFontJapanese => 'japonés';

  @override
  String get reportFontKorean => 'coreano';

  @override
  String get reportFontChineseSimplified => 'chino simplificado';

  @override
  String get reportFontChineseTraditional => 'chino tradicional';

  @override
  String get reportFontNeededTitle => '¿Descargar una fuente?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'Este informe necesita la fuente $fonts ($size) para mostrar su texto. Se descarga una vez y se guarda en este dispositivo.';
  }

  @override
  String get reportFontDownload => 'Descargar';

  @override
  String reportFontDownloading(int percent) {
    return 'Descargando fuente… $percent %';
  }

  @override
  String get reportFontFailedTitle => 'No se descargó la fuente';

  @override
  String get reportFontFailedBody =>
      'Puede exportar ahora, pero algunos caracteres pueden aparecer como cuadros.';

  @override
  String get reportFontExportAnyway => 'Exportar de todos modos';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'La fuente $fonts ($size) se descargará al exportar.';
  }

  @override
  String reportSkippedSnack(int count) {
    return 'No se pudieron incluir $count imágenes en el informe';
  }

  @override
  String get reportExportFailed => 'No se pudo crear el PDF';

  @override
  String get notifChannelWarranty => 'Recordatorios de garantía';

  @override
  String get notifChannelMaintenance => 'Mantenimiento';

  @override
  String get notifChannelCustom => 'Recordatorios personalizados';

  @override
  String get notifTitleLastDay => 'Hoy es el último día de garantía';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Quedan $days días de garantía',
      one: 'Queda 1 día de garantía',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'La garantía vence pronto';

  @override
  String notifBodyLastDay(String item) {
    return '$item: revíselo hoy';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: revíselo y reclame la garantía si es necesario';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: la garantía termina el $date (quedan $days días). ¿Lo revisa antes?';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count garantías vencen pronto';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: hoy';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: quedan $days días';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'Una garantía vence pronto. Abra la aplicación para verla.';

  @override
  String get notifGroupHiddenBody => 'Abra la aplicación para verlas.';

  @override
  String get notifActionView => 'Ver';

  @override
  String get notifActionSnoozeSevenDays => 'Posponer 7 días';

  @override
  String get notifActionSnoozeToLastDay => 'Posponer al último día';

  @override
  String get notifActionDone => 'Hecho';

  @override
  String get notifActionMute => 'No recordar más';

  @override
  String remSegUpcoming(int count) {
    return 'Próximos ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'Vencidos ($count)';
  }

  @override
  String get remSegDone => 'Hechos';

  @override
  String get remGroupToday => 'Hoy';

  @override
  String get remGroupThisWeek => 'Esta semana';

  @override
  String get remGroupThisMonth => 'Este mes';

  @override
  String get remGroupLater => 'Más adelante';

  @override
  String remNextDates(String dates) {
    return 'Recordatorios posteriores: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'Fin: $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Próximo recordatorio: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Recordado: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Marcado como hecho ($milestone)';
  }

  @override
  String get remActionDone => 'Hecho';

  @override
  String get remDoneSnack => 'Marcado como hecho';

  @override
  String get remSnoozedSevenDays => 'Pospuesto 7 días';

  @override
  String get remSnoozedToLastDay => 'Pospuesto al último día';

  @override
  String get remEmptyUpcoming => 'No hay recordatorios próximos';

  @override
  String get remEmptyUpcomingBody =>
      'Aquí aparecen los recordatorios de garantía y los suyos.';

  @override
  String get remEmptyOverdue => 'No hay recordatorios vencidos';

  @override
  String get remEmptyOverdueBody =>
      'Aquí aparecen los recordatorios vencidos sin completar.';

  @override
  String get remEmptyDone => 'No hay recordatorios completados';

  @override
  String get remEmptyDoneBody =>
      'Aquí aparecen los recordatorios que marque como hechos.';

  @override
  String remBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordatorios requieren atención',
      one: '1 recordatorio requiere atención',
    );
    return '$_temp0';
  }

  @override
  String get setRemSection => 'Recordatorios';

  @override
  String get setRemEnabled => 'Recordatorios de garantía';

  @override
  String get setRemOffsets => 'Días de recordatorio predeterminados';

  @override
  String get setRemTime => 'Hora del recordatorio';

  @override
  String remOffsetsValue(String days) {
    return '$days días antes';
  }

  @override
  String get remOffsetsSheetHint =>
      'Elija cuándo quiere que le avisemos antes de que termine la garantía.';

  @override
  String get remOffsetOnDay => 'El último día';

  @override
  String get remOffsetsUseDefault => 'Usar valor predeterminado';

  @override
  String get remOffsetsNeedOne => 'Elija al menos uno';

  @override
  String get formRemSection => 'Recordatorios';

  @override
  String get formRemSwitch => 'Recordarme esta garantía';

  @override
  String formRemOffsets(String value) {
    return 'Recordar antes: $value días';
  }

  @override
  String detailRemRow(int count) {
    return 'Recordatorios ($count próximos)';
  }

  @override
  String get detailRemOff => 'Recordatorios de garantía: desactivados';

  @override
  String get remBannerOff => 'Las notificaciones están desactivadas';

  @override
  String get remBannerEnable => 'Activar';

  @override
  String get primerTitle => 'Reciba avisos a tiempo';

  @override
  String get primerBody =>
      'Smart Warranty puede avisarle antes de que termine una garantía. Los recordatorios permanecen en este dispositivo.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty puede avisarle cuando llegue la fecha de un recordatorio. Los recordatorios permanecen en este dispositivo.';

  @override
  String get primerAllow => 'Permitir';

  @override
  String get primerLater => 'Ahora no';

  @override
  String get notifHiddenCustomBody =>
      'Tiene un recordatorio. Abra la aplicación para verlo.';

  @override
  String get remAdd => 'Añadir recordatorio';

  @override
  String get remDeletedSnack => 'Recordatorio eliminado';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'cada $days días',
      one: 'cada día',
    );
    return 'Se repite $_temp0';
  }

  @override
  String get remFormNewTitle => 'Nuevo recordatorio';

  @override
  String get remFormEditTitle => 'Editar recordatorio';

  @override
  String get remFieldItem => 'Artículo';

  @override
  String get remFieldTitle => 'Título';

  @override
  String get remFieldDate => 'Fecha';

  @override
  String get remFieldTime => 'Hora';

  @override
  String get remFieldRepeat => 'Repetir';

  @override
  String get remRepeatNone => 'No se repite';

  @override
  String get remRepeatEveryN => 'Intervalo en días';

  @override
  String get remRepeatDaysField => 'Días entre recordatorios';

  @override
  String get remErrItem => 'Elija un artículo';

  @override
  String get remNoItemsTitle => 'Añade primero un artículo';

  @override
  String get remNoItemsBody =>
      'Un recordatorio pertenece a un artículo. Añade uno y luego crea el recordatorio.';

  @override
  String get remErrTitle => 'Introduzca un título';

  @override
  String get remErrTitleLong => 'Use 80 caracteres como máximo';

  @override
  String get remErrDate => 'Elija una fecha';

  @override
  String get remErrPast => 'Elija hoy o una fecha posterior';

  @override
  String get remErrRepeat => 'Use un número del 1 al 365';

  @override
  String get scanReviewTitle => 'Revisar detalles';

  @override
  String get scanDiscardTitle => '¿Descartar los datos escaneados?';

  @override
  String get scanReading => 'Leyendo el recibo…';

  @override
  String scanFoundCount(int count) {
    return 'Se encontraron $count datos';
  }

  @override
  String get scanFromReceipt => 'Del recibo';

  @override
  String get scanTapToEnter => '—  (toque para introducir)';

  @override
  String scanReceiptSays(String value) {
    return 'El recibo indica: $value';
  }

  @override
  String get scanUseValue => 'Usar';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'La última vez introdujiste $duration para $name';
  }

  @override
  String get scanNothingRead =>
      'No se pudo leer ningún texto del recibo. Aún puede introducirlo a mano: la foto está adjunta.';

  @override
  String get scanRetake => 'Repetir foto';

  @override
  String get scanMoreDetails => 'Más detalles';

  @override
  String get scanZoomReceipt => 'Ampliar la foto del recibo';

  @override
  String get quickAddScanCode => 'Escanear un código';

  @override
  String get codeScanTitle => 'Escanear un código';

  @override
  String get codeScanHint => 'Apunte la cámara a un código de barras o QR';

  @override
  String get codeManual => 'Introducir código manualmente';

  @override
  String get codeManualLabel => 'Código';

  @override
  String get codeFlashTooltip => 'Flash';

  @override
  String get codeCameraError =>
      'No se pudo iniciar la cámara. Aún puedes introducir el código a mano.';

  @override
  String codeMatchTitle(String name) {
    return 'Ya guardó $name';
  }

  @override
  String get codeUseAsSerial => '¿Usar como número de serie?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'El código parece un número de serie: $serial';
  }

  @override
  String get codeNotSerial => 'No';

  @override
  String get codePrimerBody =>
      '¿Permitir el acceso a la cámara para escanear códigos? Nada sale de su dispositivo.';

  @override
  String get codeDeniedBody =>
      'No se concedió el acceso a la cámara, por lo que no se pueden escanear códigos.';

  @override
  String get codeBlockedBody =>
      'El acceso a la cámara está desactivado. Actívelo en los ajustes del sistema para escanear códigos.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle =>
      'Protección completa para los bienes de su hogar';

  @override
  String get benefitItems => 'Artículos ilimitados';

  @override
  String get benefitPdf => 'Informes PDF para el seguro';

  @override
  String get benefitBackup => 'Copias de seguridad con fotos y recibos';

  @override
  String get benefitAppLock => 'Bloqueo de la aplicación';

  @override
  String get benefitOcr => 'Escaneo de recibos ilimitado';

  @override
  String get benefitAttachments => 'Archivos ilimitados por artículo';

  @override
  String get benefitCsv => 'Exportación CSV';

  @override
  String get planYearly => 'Plan anual';

  @override
  String get planMonthly => 'Plan mensual';

  @override
  String get planLifetime => 'De por vida';

  @override
  String pricePerYear(String price) {
    return '$price/año';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/mes';
  }

  @override
  String paywallSave(int percent) {
    return 'Ahorre un $percent %';
  }

  @override
  String paywallTrialDays(int days) {
    return '$days días de prueba gratuita';
  }

  @override
  String get paywallTrialGeneric => 'Prueba gratuita';

  @override
  String paywallCtaTrialDays(int days) {
    return 'Pruebe gratis $days días';
  }

  @override
  String get paywallCtaTrial => 'Probar gratis';

  @override
  String get paywallCtaBuy => 'Comprar';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'Tras $days días de prueba, se renueva automáticamente por $price hasta que cancele. Cancele cuando quiera en Google Play.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'Tras la prueba gratuita, se renueva automáticamente por $price hasta que cancele. Cancele cuando quiera en Google Play.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. Se renueva automáticamente hasta que cancele. Cancele cuando quiera en Google Play.';
  }

  @override
  String get paywallLifetimeTerms => 'Pago único, sin renovación automática.';

  @override
  String get paywallClose => 'Cerrar';

  @override
  String get paywallRestore => 'Restaurar compras';

  @override
  String get paywallTerms => 'Términos';

  @override
  String get paywallPrivacy => 'Privacidad';

  @override
  String get paywallOfferingError => 'No se pudieron cargar los planes.';

  @override
  String get paywallBuying => 'Procesando su compra';

  @override
  String get paywallPending =>
      'Su compra está pendiente. Premium se activará cuando se complete.';

  @override
  String get paywallFailed => 'La compra no se realizó. Inténtelo más tarde.';

  @override
  String get paywallWelcomeTitle => 'Bienvenido a Premium';

  @override
  String get paywallContinue => 'Continuar';

  @override
  String get restoreDone => 'Premium restaurado.';

  @override
  String get restoreNone => 'No se encontró ninguna compra para restaurar.';

  @override
  String get restoreFailed =>
      'La restauración falló. Sus datos no se modificaron.';

  @override
  String get purchaseRestoreFailed =>
      'No se pudieron restaurar las compras. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get restoreBackupAction => 'Restaurar una copia de seguridad';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Ver Premium';

  @override
  String itemsLimitTitle(int limit) {
    return 'Ha usado $limit/$limit artículos gratuitos';
  }

  @override
  String get itemsLimitBody =>
      'Pase a Premium para añadir tantos artículos como quiera. Los que tiene se quedan como están.';

  @override
  String get settingsSecuritySection => 'Seguridad';

  @override
  String get lockSettingTitle => 'Bloqueo de la aplicación';

  @override
  String get lockAutoLockTitle => 'Bloquear después de';

  @override
  String get lockTimeoutImmediate => 'Inmediatamente';

  @override
  String get lockTimeout1m => '1 minuto';

  @override
  String get lockTimeout5m => '5 minutos';

  @override
  String get lockScreenTitle => 'Smart Warranty está bloqueada';

  @override
  String get lockScreenBody =>
      'Use su huella, su rostro o el bloqueo de pantalla para abrir. El contenido se oculta en la pantalla de aplicaciones recientes.';

  @override
  String get lockUnlock => 'Desbloquear';

  @override
  String get lockAuthReasonUnlock => 'Desbloquear Smart Warranty';

  @override
  String get lockAuthReasonEnable =>
      'Confirme para activar el bloqueo de la aplicación';

  @override
  String get lockAuthReasonDisable =>
      'Confirme para desactivar el bloqueo de la aplicación';

  @override
  String get lockEnableTitle => 'Activar el bloqueo de la aplicación';

  @override
  String get lockEnableBody =>
      'Las notificaciones no mostrarán los nombres de los artículos mientras el bloqueo esté activado. El bloqueo solo impide que otras personas abran la aplicación; no añade cifrado adicional.';

  @override
  String get lockEnableConfirm => 'Activar';

  @override
  String get lockNoScreenLockTitle =>
      'Configure primero un bloqueo de pantalla';

  @override
  String get lockNoScreenLockBody =>
      'El bloqueo de la aplicación usa el bloqueo de pantalla de su teléfono. Configure uno en los ajustes del sistema e inténtelo de nuevo.';

  @override
  String get lockOpenSecuritySettings => 'Abrir ajustes de seguridad';

  @override
  String get lockTurnedOffTitle => 'Bloqueo de la aplicación desactivado';

  @override
  String get lockTurnedOffBody =>
      'Su teléfono ya no tiene bloqueo de pantalla, así que se desactivó el bloqueo de la aplicación. Configure un bloqueo de pantalla y vuelva a activarlo en Ajustes.';

  @override
  String get settingsUpgradeShort => 'Mejorar';

  @override
  String get settingsManageShort => 'Gestionar';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '$used/$limit artículos gratis usados';
  }

  @override
  String get backupLastToday => 'Hoy';

  @override
  String backupLastDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String get backupLastNever => 'Nunca';

  @override
  String get settingsPremiumActive => 'Premium está activo';

  @override
  String get settingsPremiumLifetime => 'De por vida';

  @override
  String settingsPremiumUntil(String date) {
    return 'Válido hasta el $date';
  }

  @override
  String get settingsAppearanceSection => 'Apariencia';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsComfortTitle => 'Vista cómoda';

  @override
  String get settingsComfortHint =>
      'Texto y botones más grandes, etiquetas bajo los iconos, tarjetas más sencillas.';

  @override
  String get settingsDynamicColorTitle => 'Color dinámico';

  @override
  String get settingsDynamicColorHint =>
      'Usar el color de acento del sistema. Requiere Android 12 o posterior. Los colores del estado de la garantía no cambian.';

  @override
  String get comfortPreviewItemName => 'Lavadora';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Lavadero';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingStart => 'Empezar';

  @override
  String get onboardingStep1Title => 'Todos sus recibos en un solo lugar';

  @override
  String get onboardingStep1Body =>
      'Fotografíe recibos y tarjetas de garantía y encuéntrelos de nuevo en 2 segundos';

  @override
  String get onboardingStep2Title => 'No pierda nunca un plazo de garantía';

  @override
  String get onboardingStep2Body =>
      'Recordatorios 30 y 7 días antes, y el día del vencimiento';

  @override
  String get onboardingStep3Title => 'Privado en su teléfono';

  @override
  String get onboardingStep3Body =>
      'No hace falta cuenta. Los recibos, números de serie y notas están cifrados y se quedan solo en este teléfono';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get quickSetupTitle => 'Configuración rápida';

  @override
  String get quickSetupSubtitle => 'Elige una moneda y un estilo de pantalla.';

  @override
  String get quickSetupCurrencyHint =>
      'Se usa para artículos nuevos y totales. Elegida según tu idioma.';

  @override
  String get onboardingStep1Note =>
      'No necesitas cuenta · los datos se quedan en tu teléfono';

  @override
  String get onboardingStep2Note =>
      'Puedes cambiar los avisos cuando quieras en Ajustes';

  @override
  String get onboardingStep3Note => 'Bloquea la app con huella o rostro';

  @override
  String get quickSetupBadge => 'Último paso';

  @override
  String get quickSetupNote => 'Puedes cambiarlo después en Ajustes';

  @override
  String get quickSetupPreview => 'Vista previa';

  @override
  String get settingsCurrencyTitle => 'Moneda';

  @override
  String get currencyPickerTitle => 'Elegir moneda';

  @override
  String get currencySearchHint => 'Buscar por código de moneda';

  @override
  String get settingsBackupSection => 'Copia y traslado de datos';

  @override
  String get settingsOrganizeSection => 'Organizar';

  @override
  String get settingsBackupSub => 'Guarda tus artículos en un archivo';

  @override
  String get settingsRestoreSub =>
      'Recupera artículos desde una copia de seguridad';

  @override
  String get settingsImportSub => 'Añade artículos desde una hoja de cálculo';

  @override
  String get settingsExportSub =>
      'Guarda tu lista de artículos como hoja de cálculo';

  @override
  String get backupTitle => 'Copia de seguridad';

  @override
  String get restoreTitle => 'Restaurar';

  @override
  String get backupStepContent => 'Contenido';

  @override
  String get backupStepPassword => 'Contraseña';

  @override
  String get backupStepSave => 'Guardar';

  @override
  String backupFreeWarning(int files) {
    return 'Esta copia de seguridad no incluirá $files fotos y recibos. Los recibos son su prueba al reclamar una garantía. Premium lo guarda todo.';
  }

  @override
  String get backupThumbsOnly => 'Guardar solo miniaturas';

  @override
  String get backupTooLarge =>
      'Esta copia de seguridad supera los 2 GB. Conserve solo las miniaturas para reducirla.';

  @override
  String get backupTooLargeThumbs =>
      'Esta copia sigue superando los 2 GB porque los recibos y documentos conservan sus originales.';

  @override
  String get backupContinue => 'Continuar';

  @override
  String get backupPasswordLabel => 'Contraseña';

  @override
  String get backupPasswordConfirm => 'Confirmar contraseña';

  @override
  String get backupPasswordShow => 'Mostrar contraseña';

  @override
  String get backupPasswordHide => 'Ocultar contraseña';

  @override
  String get backupPasswordHelp => 'Al menos 8 caracteres';

  @override
  String get backupPasswordTooShort => 'Use al menos 8 caracteres';

  @override
  String get backupPasswordMismatch => 'Las contraseñas no coinciden';

  @override
  String get backupStrengthWeak => 'Débil';

  @override
  String get backupStrengthFair => 'Aceptable';

  @override
  String get backupStrengthStrong => 'Fuerte';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty no puede recuperar esta contraseña. Guárdela en un lugar seguro.';

  @override
  String get backupPasswordSaved =>
      'He guardado la contraseña en un lugar seguro';

  @override
  String get backupNotEstimated => 'Sin estimar';

  @override
  String get backupMissingLength =>
      'Introduzca una contraseña de al menos 8 caracteres.';

  @override
  String get backupMissingConfirm => 'Vuelva a introducir la misma contraseña.';

  @override
  String get backupMissingTick =>
      'Marque la casilla cuando haya guardado la contraseña.';

  @override
  String get backupSaving => 'Creando la copia de seguridad…';

  @override
  String backupProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String get backupPicking => 'Elija dónde guardar el archivo';

  @override
  String get backupNotSavedTitle => 'Aún no se ha guardado';

  @override
  String get backupNotSavedBody =>
      'La copia de seguridad está lista, pero no ha elegido dónde guardarla.';

  @override
  String get backupChooseLocation => 'Elegir ubicación';

  @override
  String get backupLeave => 'Salir';

  @override
  String backupDoneTitle(int items) {
    return 'Se guardaron $items artículos';
  }

  @override
  String get backupDoneTip =>
      'Guarde el archivo en otro lugar que no sea este teléfono, como Google Drive o un ordenador. Si pierde el teléfono, podrá restaurar igualmente.';

  @override
  String backupDoneSkippedFields(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron leer $count campos y quedaron vacíos',
      one: 'No se pudo leer 1 campo y quedó vacío',
    );
    return '$_temp0';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No se pudieron leer $count archivos y no están en la copia de seguridad',
      one: 'No se pudo leer 1 archivo y no está en la copia de seguridad',
    );
    return '$_temp0';
  }

  @override
  String get backupDone => 'Listo';

  @override
  String get backupFailedStorage =>
      'No hay suficiente espacio libre para la copia de seguridad.';

  @override
  String get backupFailedGeneric => 'No se pudo crear la copia de seguridad.';

  @override
  String get backupTryAgain => 'Intentar de nuevo';

  @override
  String get backupStopTitle => '¿Detener la copia de seguridad?';

  @override
  String get backupStopBody => 'El archivo sin terminar se eliminará.';

  @override
  String get backupStopConfirm => 'Detener';

  @override
  String get backupKeepGoing => 'Continuar';

  @override
  String get backupContentHeading => '¿Qué se copiará?';

  @override
  String get backupStatItems => 'artículos';

  @override
  String get backupStatFiles => 'fotos y documentos';

  @override
  String backupLastAt(String when) {
    return 'Última copia: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'Archivo más pequeño, unos $size. Los recibos se guardan completos.';
  }

  @override
  String get backupEncryptedNote =>
      'El archivo de copia se cifra con la contraseña que defina en el siguiente paso.';

  @override
  String get backupPasswordHeading => 'Defina una contraseña para la copia';

  @override
  String get backupBack => 'Atrás';

  @override
  String get backupDoneBody =>
      'Las fotos y los recibos están en el archivo, cifrados con su contraseña.';

  @override
  String get backupDoneBodyNoFiles =>
      'Las fotos y los recibos no están en este archivo. Está cifrado con su contraseña.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items artículos · $files archivos · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items artículos · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Elija el archivo de copia de seguridad (.swbackup) que quiere restaurar.';

  @override
  String get restoreChooseFile => 'Elegir archivo';

  @override
  String restorePasswordPrompt(String name) {
    return 'Introduzca la contraseña de $name';
  }

  @override
  String get restoreOpen => 'Abrir';

  @override
  String get restoreWrongPassword => 'Contraseña incorrecta';

  @override
  String get restoreErrCorrupted =>
      'El archivo de copia de seguridad está dañado o incompleto. No se cambió nada en este teléfono.';

  @override
  String get restoreErrNotBackup =>
      'Esto no es una copia de seguridad de Smart Warranty.';

  @override
  String get restoreErrNewer =>
      'Esta copia de seguridad la creó una versión más reciente de la aplicación. Actualice la aplicación e inténtelo de nuevo.';

  @override
  String get restoreNoFiles =>
      'Esta copia de seguridad no tiene fotos ni recibos.';

  @override
  String get restoreThumbsOnly =>
      'Algunas fotos de esta copia son solo miniaturas.';

  @override
  String get restoreUpdateExisting =>
      'Actualizar los artículos que ya tengo si la copia de seguridad es más reciente';

  @override
  String get restoreAction => 'Restaurar';

  @override
  String get restoring => 'Restaurando…';

  @override
  String get restoreKeepOpenNote =>
      'Mantén la app abierta hasta que termine la restauración.';

  @override
  String restoreDoneTitle(int added) {
    return 'Se restauraron $added artículos';
  }

  @override
  String restoreDoneSkipped(int count) {
    return 'Se omitieron $count artículos que ya estaban aquí';
  }

  @override
  String restoreDoneReplaced(int count) {
    return 'Se actualizaron $count artículos';
  }

  @override
  String restoreDoneFiles(int count) {
    return 'No se pudieron restaurar $count archivos';
  }

  @override
  String restoreDamaged(int count) {
    return 'No se pueden restaurar $count registros dañados';
  }

  @override
  String get restoreFailedStorage =>
      'No hay suficiente espacio libre para restaurar. Libere espacio en este teléfono y vuelva a intentarlo. Sus datos no se modificaron.';

  @override
  String get restoreRetryNote =>
      'La última restauración no terminó. Sus datos no se modificaron. Introduzca la contraseña para volver a intentarlo.';

  @override
  String get restoreChooseOther => 'Elegir otro archivo';

  @override
  String get backupBannerTitle =>
      'Haga una copia de seguridad de sus artículos';

  @override
  String get backupBannerBody =>
      'Han pasado más de 30 días. Guarde una copia de seguridad para que perder el teléfono no suponga perder sus recibos.';

  @override
  String get backupBannerAction => 'Hacer copia';

  @override
  String get backupBannerDismiss => 'Descartar';

  @override
  String get csvImportTitle => 'Importar CSV';

  @override
  String get csvExportTitle => 'Exportar CSV';

  @override
  String get csvPickPrompt =>
      'Elija un archivo CSV. Las columnas se asocian automáticamente y podrá ajustarlas a continuación.';

  @override
  String get csvPickAction => 'Elegir archivo';

  @override
  String get csvErrTooLarge => 'El archivo supera los 5 MB.';

  @override
  String get csvErrUnreadable => 'No se pudo leer el archivo.';

  @override
  String get csvErrEmpty => 'El archivo no tiene filas de datos.';

  @override
  String csvFileSummary(int rows, int columns) {
    String _temp0 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows filas',
      one: '1 fila',
    );
    String _temp1 = intl.Intl.pluralLogic(
      columns,
      locale: localeName,
      other: '$columns columnas',
      one: '1 columna',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get csvAutoDetected => 'detectado automáticamente';

  @override
  String get csvMapTitle =>
      'Asocie las columnas con los campos de Smart Warranty';

  @override
  String get csvMapSkip => 'Omitir';

  @override
  String get csvMapUnrecognized => 'No reconocida';

  @override
  String get csvMapFileColumn => 'Columna del archivo';

  @override
  String get csvMapNameRequired => 'Asocie una columna a Nombre para continuar';

  @override
  String get csvPreviewTitle => 'Vista previa de la primera fila';

  @override
  String csvPreviewRow(int row) {
    return 'Fila $row';
  }

  @override
  String csvImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count filas',
      one: 'Importar 1 fila',
    );
    return '$_temp0';
  }

  @override
  String get csvImportFailed => 'No se pudo importar. No se añadió nada.';

  @override
  String csvOverLimitTitle(int count) {
    return '$count artículos más requieren Premium';
  }

  @override
  String get csvOverLimitBody =>
      'El plan gratuito admite 25 artículos. Pase a Premium para añadir el resto.';

  @override
  String get csvViewErrors => 'Ver filas con errores';

  @override
  String get csvErrorsTitle => 'Filas con errores';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Fila $row: $reasons';
  }

  @override
  String get csvShareErrors => 'Compartir';

  @override
  String get csvDone => 'Listo';

  @override
  String get csvRowDateInvalid => 'La fecha no es válida';

  @override
  String get csvRowPriceUnreadable => 'No se puede leer el precio';

  @override
  String get csvRowMonthsUnreadable =>
      'No se pueden leer los meses de garantía';

  @override
  String get csvRowCategoryTooLong =>
      'El nombre de la categoría es demasiado largo';

  @override
  String get csvRowRoomTooLong =>
      'El nombre de la habitación es demasiado largo';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'Nombre';

  @override
  String get csvFieldCategory => 'Categoría';

  @override
  String get csvFieldRoom => 'Habitación';

  @override
  String get csvFieldBrand => 'Marca';

  @override
  String get csvFieldModel => 'Modelo';

  @override
  String get csvFieldSerial => 'Número de serie';

  @override
  String get csvFieldBarcode => 'Código de barras';

  @override
  String get csvFieldPurchaseDate => 'Fecha de compra';

  @override
  String get csvFieldPrice => 'Precio';

  @override
  String get csvFieldCurrency => 'Moneda';

  @override
  String get csvFieldRetailer => 'Tienda';

  @override
  String get csvFieldInvoiceNo => 'Número de factura';

  @override
  String get csvFieldWarrantyMonths => 'Meses de garantía';

  @override
  String get csvFieldWarrantyEnd => 'Fin de la garantía';

  @override
  String get csvFieldStatus => 'Estado';

  @override
  String get csvFieldNotes => 'Notas';

  @override
  String get csvExportDelimiter => 'Separador';

  @override
  String get csvDelimComma => 'Coma ( , )';

  @override
  String get csvDelimSemicolon => 'Punto y coma ( ; )';

  @override
  String get csvExportHint =>
      'Use punto y coma si su hoja de cálculo abre todo en una sola columna.';

  @override
  String get csvExportAction => 'Exportar';

  @override
  String get csvExportFailed => 'No se pudo exportar el archivo.';

  @override
  String get settingsVersionTitle => 'Versión';

  @override
  String get diagnosticsTitle => 'Diagnóstico';

  @override
  String get diagnosticsScheduled => 'Recordatorios programados';

  @override
  String get diagnosticsSchedulerError => 'Último error del programador';

  @override
  String get diagnosticsAppError => 'Último error de la aplicación';

  @override
  String get diagnosticsNone => 'Ninguno';

  @override
  String get diagnosticsDataSize => 'Tamaño de los datos';

  @override
  String get galleryTitle => 'Galería de diseño';

  @override
  String get galleryItemFridge => 'Refrigerador';

  @override
  String get galleryItemWasher => 'Lavadora';

  @override
  String get galleryItemMicrowave => 'Microondas';

  @override
  String get galleryItemFan => 'Ventilador de pie';

  @override
  String get galleryRoom => 'Cocina';

  @override
  String get galleryPaywallTitle => 'Límite de 25 artículos';

  @override
  String get galleryPaywallBody =>
      'Pase a Premium para añadir tantos como quiera.';

  @override
  String get galleryButtonSave => 'Guardar';

  @override
  String get galleryButtonTonal => 'Tonal';

  @override
  String get galleryButtonCancel => 'Cancelar';

  @override
  String get galleryButtonText => 'Texto';

  @override
  String get galleryEmptyTitle => 'Aún no hay artículos';

  @override
  String get galleryEmptyBody =>
      'Añada su primer artículo para seguir su garantía.';

  @override
  String get galleryEmptyAction => 'Añadir artículo';

  @override
  String get settingsSupportSection => 'Soporte';

  @override
  String get feedbackTitle => 'Enviar comentarios';

  @override
  String get feedbackSubtitle => 'Escríbanos con los datos de su dispositivo';

  @override
  String get feedbackPreviewTitle => 'Vista previa de su correo';

  @override
  String get feedbackPreviewNote =>
      'Su correo incluirá solo esta información. Sus artículos nunca se incluyen.';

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
    return 'Versión de la aplicación: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'Idioma: $value';
  }

  @override
  String get feedbackSend => 'Enviar';

  @override
  String get feedbackSubject => 'Comentarios sobre Smart Warranty';

  @override
  String feedbackNoMail(String email) {
    return 'No se encontró ninguna aplicación de correo. Dirección copiada: $email';
  }

  @override
  String get rateTitle => 'Valorar la aplicación';

  @override
  String get shareTitle => 'Recomendar a un amigo';

  @override
  String shareText(String url) {
    return 'Guardo mis garantías en Smart Warranty. Es privada y funciona sin conexión: $url';
  }

  @override
  String get settingsLegalSection => 'Legal';

  @override
  String get privacyPolicyTitle => 'Política de privacidad';

  @override
  String get termsTitle => 'Términos del servicio';

  @override
  String get licensesTitle => 'Licencias de código abierto';

  @override
  String get settingsDangerSection => 'Zona de peligro';

  @override
  String get wipeTitle => 'Eliminar todos los datos';

  @override
  String get wipeSubtitle =>
      'Borrar todos los artículos, archivos y ajustes de este dispositivo';

  @override
  String get wipeDialogTitle => '¿Eliminar todos los datos?';

  @override
  String get wipeDialogBody =>
      'Todos los artículos, fotos, documentos, recordatorios y ajustes de este dispositivo se borrarán y no se podrán recuperar. Las copias de seguridad (.swbackup) y los archivos CSV que ya exportó se quedan donde los guardó. Su plan Premium pertenece a su cuenta de Google Play y no se ve afectado.';

  @override
  String get wipeConfirmWord => 'BORRAR';

  @override
  String wipeTypePrompt(String word) {
    return 'Escriba $word para confirmar';
  }

  @override
  String get wipeConfirmButton => 'Eliminar todo';

  @override
  String get wipeRunning => 'Eliminando…';

  @override
  String get wipeFailed => 'No se pudo borrar todo. Inténtelo de nuevo.';

  @override
  String get wipeRetry => 'Intentar de nuevo';

  @override
  String get actionRetry => 'Intentar de nuevo';

  @override
  String get actionGoBack => 'Volver';

  @override
  String get unreadableTitle => 'Se perdió la clave de cifrado';

  @override
  String get unreadableBody =>
      'Los números de serie, números de factura, notas y adjuntos ya no se pueden leer. Todo lo demás se puede conservar.';

  @override
  String get unreadableAction => 'Restablecer clave';

  @override
  String get keyResetDialogTitle => '¿Restablecer la clave de cifrado?';

  @override
  String get keyResetDialogLost =>
      'Se eliminarán: números de serie, números de factura, notas, adjuntos y borradores.';

  @override
  String get keyResetDialogKept =>
      'Se conservarán: nombres, marcas, modelos, fechas de compra, precios, fechas de garantía, recordatorios, categorías y habitaciones.';

  @override
  String get keyResetFailed =>
      'No se pudo restablecer la clave. Inténtelo de nuevo.';

  @override
  String get keyResetBannerTitle => 'Se restableció la clave de cifrado';

  @override
  String get keyResetBannerBody =>
      'Si tiene una copia de seguridad, restáurela para recuperar números de serie, notas y adjuntos.';

  @override
  String restoreDoneRepaired(int count) {
    return '$count artículos recuperaron sus números de serie, notas y archivos';
  }

  @override
  String get dbUnavailableTitle => 'No se pueden abrir sus datos';

  @override
  String get dbUnavailableBody =>
      'Sus datos siguen en este teléfono, pero la app no pudo abrirlos. Reinicie la app para volver a intentarlo.';

  @override
  String get dbUnavailableAction => 'Reiniciar la app';

  @override
  String get keystoreStuckBody =>
      'La app sigue sin poder leer su clave de cifrado. Reinicie el teléfono y vuelva a intentarlo. Si no funciona, puede restablecer la clave: se eliminarán los números de serie, las notas y los adjuntos, y se conservará todo lo demás.';

  @override
  String get dbMigrationFailedBody =>
      'Esta actualización no pudo abrir tus datos. Tus datos siguen seguros en este teléfono. Vuelve a actualizar la app cuando haya una corrección.';

  @override
  String dbCorruptBody(String date) {
    return 'Tu archivo de datos está dañado. Una copia del $date, hecha antes de la última actualización, sigue en este teléfono.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Restaurar copia anterior';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return '¿Restaurar la copia del $date?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'Se perderán los artículos y archivos añadidos después del $date. La app se reiniciará después.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Restaurar y reiniciar';

  @override
  String get dbCorruptNoCopyBody =>
      'Tu archivo de datos está dañado y no se puede abrir. Se conserva en este teléfono. Si tienes un archivo de copia de seguridad, puedes restaurar desde él.';

  @override
  String get dbBackupRestoreAction => 'Restaurar desde una copia';

  @override
  String get dbBackupRestoreTitle => '¿Restaurar desde una copia de seguridad?';

  @override
  String get dbBackupRestoreBody =>
      'Los datos dañados se guardan aparte, no se eliminan. La app se reinicia con datos vacíos y abre Restaurar, que solo recupera lo que contiene tu copia. Ten a mano tu archivo .swbackup y su contraseña. Ajustes como idioma, apariencia y bloqueo de la app deben configurarse de nuevo. Si sales de Restaurar, empiezas con datos vacíos.';

  @override
  String get dbBackupRestoreConfirm => 'Continuar y reiniciar';

  @override
  String get settingsLanguageTitle => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Predeterminado del sistema';

  @override
  String get supportTitle => 'Soporte de la marca';

  @override
  String get supportCall => 'Llamar por garantía';

  @override
  String supportCallNumber(String phone) {
    return 'Llamar al $phone';
  }

  @override
  String get supportWebsite => 'Sitio web';

  @override
  String get supportEmailAction => 'Enviar correo';

  @override
  String supportVerifiedOn(String date) {
    return 'Verificado el $date';
  }

  @override
  String supportSource(String date) {
    return 'Directorio de soporte de Smart Warranty, actualizado el $date';
  }

  @override
  String get supportStale =>
      'No se pudo obtener una versión más reciente. Se muestran los datos guardados.';

  @override
  String get supportNeedsBrand => 'Este artículo aún no tiene marca.';

  @override
  String supportNoBrand(String brand) {
    return 'Aún no hay datos de soporte para $brand.';
  }

  @override
  String get supportNotPublished =>
      'Aún no hay directorio de soporte para este país.';

  @override
  String get supportOffline =>
      'No se pudo cargar el directorio de soporte. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get supportCountry => 'País';

  @override
  String get supportCountryNeeded =>
      'Elige tu país para ver el soporte de la marca.';

  @override
  String supportCountryChange(String country) {
    return '$country · Cambiar';
  }

  @override
  String get supportEditBrand => 'Editar marca';

  @override
  String get supportCountrySearch => 'Buscar país';

  @override
  String get supportChooseCountry => 'Elegir país';

  @override
  String get restoreStepFile => 'Archivo';

  @override
  String get restoreStepReview => 'Revisar';

  @override
  String get restorePreviewNew => 'Artículos nuevos';

  @override
  String get restorePreviewExisting => 'Ya existentes';

  @override
  String get restorePreviewMissing => 'Archivos que faltan o están dañados';

  @override
  String get restorePreviewKept => 'Se mantienen igual';

  @override
  String get restorePreviewUpdated =>
      'Se actualizan si la copia de seguridad es más reciente';

  @override
  String get csvResultToAdd => 'Por añadir';

  @override
  String get csvDiscardTitle => '¿Descartar los datos sin guardar?';

  @override
  String get csvResultAdded => 'Añadidos';

  @override
  String get csvResultDuplicates => 'Duplicados';

  @override
  String get csvResultErrors => 'Errores';

  @override
  String get csvExporting => 'Exportando…';

  @override
  String get paywallLoading => 'Cargando planes…';

  @override
  String get lockTimeoutNeedsLock =>
      'Activa el bloqueo de la aplicación para elegir este tiempo';

  @override
  String get reportsEmptyTitle => 'Aún no hay datos para informes';

  @override
  String get reportsEmptyBody =>
      'Añade artículos y sus precios para ver el valor total y cuándo terminan las garantías.';

  @override
  String get csvPickHint =>
      'La columna del nombre es obligatoria. Verás una vista previa antes de guardar nada.';

  @override
  String get wizardStepBasic => 'Básico';

  @override
  String get wizardNext => 'Siguiente';

  @override
  String get wizardBasicHint =>
      'Con el nombre y la garantía basta para guardar.';

  @override
  String get wizardAttachHint =>
      'Una foto del recibo facilita reclamar la garantía.';

  @override
  String get wizardOptionalHint => 'Opcional. Puedes rellenarlo más tarde.';

  @override
  String get detailSectionEmpty => 'Aún no hay datos';

  @override
  String get detailSectionAdd => 'Añadir';

  @override
  String get codeOpenExisting => 'Abrir artículo existente';

  @override
  String get codeKeepCode => 'Usar este código igualmente';

  @override
  String get noWarrantyTitle => 'Aún sin periodo de garantía';

  @override
  String get noWarrantyBody =>
      'La app no te recordará nada sobre este artículo.';

  @override
  String get noWarrantySave => 'Guardar igualmente';

  @override
  String get fieldResponsible => 'Persona responsable';

  @override
  String get noResponsible => 'Sin asignar';

  @override
  String get householdTitle => 'Miembros del hogar';

  @override
  String get householdLocalNote =>
      'Se guarda solo en este teléfono, sin sincronizar.';

  @override
  String get householdEmpty => 'Aún no hay miembros';

  @override
  String get householdEmptyBody =>
      'Añade a las personas de tu hogar para indicar quién se encarga de cada artículo.';

  @override
  String get householdAdd => 'Añadir miembro';

  @override
  String get newMemberTitle => 'Nuevo miembro';

  @override
  String get editMemberTitle => 'Editar miembro';

  @override
  String get memberRoleLabel => 'Función (opcional)';

  @override
  String get errRoleTooLong =>
      'La función debe tener 40 caracteres como máximo';

  @override
  String get csvRowMemberTooLong =>
      'El nombre de la persona responsable es demasiado largo';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos se quedarán sin persona responsable.',
      one: '1 artículo se quedará sin persona responsable.',
      zero: 'No se ve afectado ningún artículo.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Añadir garantía extendida';

  @override
  String get coverageAddReturn => 'Añadir plazo de devolución';

  @override
  String get coverageKindExtended => 'Garantía extendida';

  @override
  String get coverageKindReturn => 'Plazo de devolución';

  @override
  String get coverageNameLabel => 'Nombre (opcional)';

  @override
  String get coverageStartLabel => 'Fecha de inicio';

  @override
  String get coverageEndLabel => 'Fecha de fin';

  @override
  String get coverageReturnEndLabel => 'Devolver antes del';

  @override
  String get coverageProviderLabel => 'Proveedor (opcional)';

  @override
  String get coverageCostLabel => 'Coste (opcional)';

  @override
  String coverageDaysChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String coverageMonthsChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mes',
    );
    return '$_temp0';
  }

  @override
  String coverageUntil(String date) {
    return 'Hasta el $date';
  }

  @override
  String get coverageStateActive => 'Vigente';

  @override
  String get coverageStateEnded => 'Finalizada';

  @override
  String get coverageStateUpcoming => 'Aún no empieza';

  @override
  String get errCoverageEndRequired => 'Elija una fecha de fin';

  @override
  String get errCoverageEndBeforeStart =>
      'La fecha de fin es anterior a la de inicio';

  @override
  String errTooManyCoverages(int max) {
    return 'Máximo $max coberturas por artículo';
  }

  @override
  String get errReturnWindowDuplicate =>
      'Este artículo ya tiene un plazo de devolución';

  @override
  String get detailSectionCoverage => 'Otras coberturas';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Quedan $days días para devolver',
      one: 'Queda 1 día para devolver',
      zero: 'Último día para devolver',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item se puede devolver hasta el $date.';
  }

  @override
  String get notifHiddenReturnBody =>
      'Un plazo de devolución vence pronto. Abra la aplicación para verlo.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'Archivos compartidos';

  @override
  String sharedCount(int count) {
    return 'Archivos: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'Archivos omitidos: $count.';
  }

  @override
  String get sharedLimits =>
      'Hasta 10 imágenes o PDF por envío, de 25 MB cada uno.';

  @override
  String get sharedCreate => 'Crear un artículo nuevo';

  @override
  String get sharedAttach => 'Adjuntar a un artículo existente';

  @override
  String get sharedPickItem => 'Elegir un artículo';

  @override
  String get sharedAttachAction => 'Adjuntar';

  @override
  String get sharedWaiting =>
      'Hay archivos compartidos en espera. Aparecerán cuando termines aquí.';

  @override
  String sharedAttached(String name, int count) {
    return 'Archivos adjuntados a $name: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'Archivos adjuntados: $saved de $total';
  }

  @override
  String get sweepTitle => 'Añadir por habitaciones';

  @override
  String get sweepHint =>
      'Recorra la casa y fotografíe los artículos uno tras otro';

  @override
  String get sweepPickRoom => '¿En qué habitación está?';

  @override
  String get sweepNext => 'Siguiente artículo';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos añadidos',
      one: '1 artículo añadido',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count artículos aún no tienen garantía. Añádala para recibir un aviso antes de que venza.',
      one: '1 artículo aún no tiene garantía. Añádala para recibir un aviso antes de que venza.',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'Ir a Inicio';

  @override
  String get sweepAnotherRoom => 'Añadir otra habitación';

  @override
  String get sameReceiptTitle => 'Añadir artículo de este recibo';

  @override
  String sameReceiptPriceOf(String name) {
    return 'Precio de $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'Puede que sea el total del recibo. Cámbielo por el precio de este artículo.';

  @override
  String get scanLabelAction => 'Escanear etiqueta del aparato';

  @override
  String get readAgainAction => 'Volver a leer';

  @override
  String get readSheetTitle => 'Datos encontrados';

  @override
  String get readCheckHint =>
      'Compara cada código con el original: 0 y O, 1 e I se confunden fácilmente.';

  @override
  String readCurrentValue(String value) {
    return 'Guardado: $value';
  }

  @override
  String get readReceiptTotal => 'Total del recibo';

  @override
  String get readApply => 'Aplicar';

  @override
  String get readNothing =>
      'No se pudo leer ningún dato. Una foto nítida y de cerca funciona mejor.';

  @override
  String get readNothingNew => 'Nada nuevo: estos datos ya están guardados.';

  @override
  String get missingLabel => 'Falta';

  @override
  String get missingWarranty => 'Sin garantía';

  @override
  String get missingReceipt => 'Sin recibo';

  @override
  String get missingPhoto => 'Sin foto';

  @override
  String get missingSerial => 'Sin número de serie';

  @override
  String healthScore(int percent) {
    return 'Datos completos al $percent %';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos sin garantía',
      one: '1 artículo sin garantía',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos sin recibo',
      one: '1 artículo sin recibo',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos sin foto',
      one: '1 artículo sin foto',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'Su resumen mensual';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count garantías vencen en los próximos $days días',
      one: '1 garantía vence en los próximos $days días',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos con datos incompletos',
      one: '1 artículo con datos incompletos',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => 'Más de 30 días sin copia de seguridad';

  @override
  String get setDigest => 'Resumen mensual';

  @override
  String get setDigestHint => 'El día 1; se omite si no hay nada que avisar';

  @override
  String get checkupTitle => 'Revisar antes de que termine la garantía';

  @override
  String get checkupOk => 'Bien';

  @override
  String get checkupProblem => 'Problema';

  @override
  String get checkupAllGood => 'Todo bien';

  @override
  String get checkupHint => 'Responda todos los puntos para terminar.';

  @override
  String get checkupClaim => 'Reclamar la garantía';

  @override
  String get checkupContactSeller =>
      'Contacte con la tienda donde lo compró y lleve los papeles de compra que conserve.';

  @override
  String get checkupDisclaimer =>
      'Son sugerencias para su propia revisión. No sustituyen a un técnico ni las condiciones de garantía del fabricante. No abra el aparato.';

  @override
  String get checkupAllGoodSnack => 'Todo parece estar bien';

  @override
  String get notifActionCheck => 'Revisar';

  @override
  String get checkScreen =>
      'La pantalla no tiene píxeles muertos, líneas ni manchas';

  @override
  String get checkTvSpeakers => 'Los altavoces suenan claros, sin crujidos';

  @override
  String get checkTvPorts => 'Los puertos HDMI y USB detectan dispositivos';

  @override
  String get checkTvWifi => 'El wifi se mantiene conectado';

  @override
  String get checkTvRemote => 'El mando y los botones funcionan';

  @override
  String get checkTouch => 'La pantalla táctil responde en todas las esquinas';

  @override
  String get checkBattery => 'La batería no se agota rápido ni está hinchada';

  @override
  String get checkCharging => 'Carga de forma estable';

  @override
  String get checkSoundAndCamera =>
      'El altavoz, el micrófono y la cámara funcionan';

  @override
  String get checkKeyboard => 'El teclado y el panel táctil funcionan';

  @override
  String get checkLaptopPorts => 'La carga y todos los puertos funcionan';

  @override
  String get checkLaptopHeat =>
      'El ventilador es silencioso y no se sobrecalienta';

  @override
  String get checkCooling => 'Enfría rápido y de forma uniforme';

  @override
  String get checkDripping => 'La unidad interior no gotea agua';

  @override
  String get checkNoise => 'No hay ruidos ni vibraciones extraños';

  @override
  String get checkSmell => 'No hay olores extraños';

  @override
  String get checkAcRemote => 'El mando y todos los modos funcionan';

  @override
  String get checkWashCycle => 'Lava, aclara y centrifuga hasta el final';

  @override
  String get checkWaterLeak => 'No hay fugas de agua';

  @override
  String get checkDoorSeal => 'La puerta y su junta cierran bien';

  @override
  String get checkControls => 'Los botones y el panel de control funcionan';

  @override
  String get checkFridgeCold =>
      'El frigorífico y el congelador enfrían lo suficiente';

  @override
  String get checkFrost => 'No hay acumulación extraña de agua ni escarcha';

  @override
  String get checkLightAndPanel => 'La luz y el panel de control funcionan';

  @override
  String get checkLikeNew => 'Funciona tan bien como cuando era nuevo';

  @override
  String get checkDamage => 'No hay nada agrietado, suelto ni deformado';

  @override
  String get checkMovingParts =>
      'Los botones, cierres y partes móviles funcionan';

  @override
  String get checkUnusualSigns => 'No hay ruidos, olores ni calor extraños';

  @override
  String get checkAccessories => 'Los accesorios incluidos siguen funcionando';

  @override
  String get claimTitle => '¿Se ha estropeado?';

  @override
  String claimRow(String status) {
    return 'Reclamación de garantía: $status';
  }

  @override
  String get claimStatusDraft => 'Sin enviar';

  @override
  String get claimStatusSubmitted => 'Enviada';

  @override
  String get claimStatusResolved => 'Resuelta';

  @override
  String get claimStatusRejected => 'Rechazada';

  @override
  String get claimCoverTitle => '¿Sigue en garantía?';

  @override
  String get claimCoverOwn => 'Cubierto por su propia garantía';

  @override
  String claimReturnOpen(String date) {
    return 'Se puede devolver hasta el $date';
  }

  @override
  String get claimPapersTitle => 'Documentos';

  @override
  String get claimPaperHave => 'Disponible';

  @override
  String get claimPaperMissing => 'Falta';

  @override
  String get claimContactTitle => 'Contacto';

  @override
  String claimContactSeller(String retailer) {
    return 'Comprado en $retailer';
  }

  @override
  String get claimFaultTitle => 'Qué falla';

  @override
  String get claimFaultHint => 'Describa el fallo y cuándo ocurre';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Fotos del fallo ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Añadir una foto';

  @override
  String get kindFaultPhoto => 'Foto del fallo';

  @override
  String get claimRecordTitle => 'Registrar la reclamación';

  @override
  String get claimFieldStatus => 'Estado';

  @override
  String get claimFieldDate => 'Fecha de envío';

  @override
  String get claimFieldReference => 'Número de caso';

  @override
  String get claimFollowUp => 'Recordarme hacer seguimiento';

  @override
  String get claimFollowUpDate => 'Fecha del recordatorio';

  @override
  String get claimFollowUpTitle =>
      'Hacer seguimiento de la reclamación de garantía';

  @override
  String get claimMarkSent => 'Marcar como enviada';

  @override
  String get claimSaved => 'Guardado';

  @override
  String get claimClosedSnack => 'Reclamación cerrada';

  @override
  String get claimDelete => 'Eliminar reclamación';

  @override
  String get claimDeleteConfirm =>
      '¿Eliminar esta reclamación y sus fotos del fallo?';

  @override
  String claimCheckFailed(String text) {
    return 'No está bien: $text';
  }

  @override
  String get claimPackTitle => 'Expediente de reclamación de garantía';

  @override
  String get claimPackAction => 'Exportar expediente';

  @override
  String get claimPackMainWarranty => 'Garantía principal';

  @override
  String get claimPackWarning =>
      'Este archivo contiene el número de serie, el recibo y sus fotos del fallo. Compártalo solo con el fabricante o la tienda.';

  @override
  String get claimPackSave => 'Guardar en el dispositivo';

  @override
  String get claimLookup => 'Consultar la garantía en la web del fabricante';

  @override
  String get claimLookupHint => 'Se copiará su número de serie';

  @override
  String get serviceTitle => 'Historial de servicio';

  @override
  String serviceRow(int count) {
    return 'Historial de servicio ($count)';
  }

  @override
  String get serviceEmptyTitle => 'Aún no hay reparaciones';

  @override
  String get serviceEmptyBody =>
      'Registra una reparación para guardar su fecha, coste y factura con este artículo.';

  @override
  String get repairTitle => 'Reparación';

  @override
  String get repairAdd => 'Añadir una reparación';

  @override
  String get repairFieldDate => 'Fecha de reparación';

  @override
  String get repairFieldDescription => 'Qué se hizo';

  @override
  String get repairDescriptionHint =>
      'Por ejemplo: se cambió la placa de alimentación';

  @override
  String get repairErrDescription => 'Describe lo que se hizo';

  @override
  String get repairMoreDetails => 'Añadir detalles';

  @override
  String get repairFieldProvider => 'Reparado por';

  @override
  String get repairFieldCost => 'Coste';

  @override
  String get repairFieldWarrantyEnd => 'Garantía de la reparación hasta';

  @override
  String get repairErrWarrantyEnd =>
      'Debe ser igual o posterior a la fecha de reparación';

  @override
  String repairWarrantyUntil(String date) {
    return 'Garantía de la reparación hasta $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count de $max';
  }

  @override
  String get repairAddBill => 'Añadir una factura';

  @override
  String get repairSaved => 'Reparación guardada';

  @override
  String get repairDelete => 'Eliminar reparación';

  @override
  String get repairDeleteConfirm => '¿Eliminar esta reparación y sus facturas?';

  @override
  String get claimRecordRepairTitle => '¿Registrar la reparación?';

  @override
  String get claimRecordRepairBody =>
      'Guarda la fecha, el coste y la factura de esta reparación con el artículo.';

  @override
  String get claimRecordRepairSkip => 'Ahora no';

  @override
  String get notifRepairTitle => 'La garantía de la reparación termina pronto';

  @override
  String get notifRepairTitleToday =>
      'La garantía de la reparación termina hoy';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: la reparación está cubierta hasta el $date.';
  }

  @override
  String get repairRemindPro => 'Recibe recordatorios con Premium';

  @override
  String get benefitMaintenance => 'Planes de mantenimiento ilimitados';

  @override
  String get maintTitle => 'Mantenimiento';

  @override
  String maintRow(int count) {
    return 'Mantenimiento ($count)';
  }

  @override
  String get maintSuggestRow => 'Ver qué necesita con regularidad';

  @override
  String get maintSuggestHint => 'Sugerencias: puedes cambiarlas';

  @override
  String get maintAdd => 'Añadir';

  @override
  String get maintAddOwn => 'Añadir otra tarea';

  @override
  String maintAdded(String title) {
    return 'Se añadió $title';
  }

  @override
  String get maintEmptyTitle => 'Sin mantenimiento previsto';

  @override
  String get maintEmptyBody =>
      'Añade una tarea que se repite, como una limpieza o una revisión.';

  @override
  String get maintRecordDate => 'Fecha de realización';

  @override
  String get maintRecordPlace => 'Realizado por';

  @override
  String get maintRecordDelete => 'Eliminar registro de mantenimiento';

  @override
  String get maintRecordDeleteConfirm =>
      '¿Eliminar este registro de mantenimiento? El plan se conserva.';

  @override
  String get taskAcFilter => 'Limpiar el filtro de aire';

  @override
  String get taskAcService => 'Revisión completa del aire acondicionado';

  @override
  String get taskWaterFilter => 'Cambiar el filtro de agua';

  @override
  String get taskWaterTank => 'Limpiar el depósito de agua';

  @override
  String get taskWasherDrum => 'Limpiar el tambor';

  @override
  String get taskWasherFilter => 'Limpiar el filtro de desagüe';

  @override
  String get taskFridgeSeal => 'Limpiar la junta de la puerta';

  @override
  String get taskFridgeCoil => 'Limpiar el condensador';

  @override
  String get taskTyres => 'Revisar los neumáticos';

  @override
  String get taskVehicleService => 'Revisión periódica del vehículo';

  @override
  String get taskLaptopVents => 'Limpiar las rejillas de ventilación';

  @override
  String get calendarAdd => 'Añadir al calendario';

  @override
  String calendarEventTitle(String item) {
    return '$item: fin de la garantía';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle =>
      'La copia de seguridad automática no funciona';

  @override
  String get notifAutoBackupBodyAction =>
      'Abra la aplicación para volver a elegir la carpeta de copias o introducir la contraseña de la copia de seguridad.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'No se ha podido guardar ninguna copia de seguridad en 3 días. Abra la aplicación para revisar la carpeta de copias.';

  @override
  String get benefitAutoBackup =>
      'Copias de seguridad automáticas, con varias versiones';

  @override
  String get autoBackupTitle => 'Copia de seguridad automática';

  @override
  String get autoBackupRowOff =>
      'Guarda copias por sí sola en una carpeta que usted elija';

  @override
  String get autoBackupRowPaused => 'En pausa';

  @override
  String get autoBackupRowNotWorking => 'No funciona';

  @override
  String get autoBackupIntro =>
      'Smart Warranty guarda una copia de seguridad cifrada en una carpeta que usted elija, cada día o cada semana, cuando sus datos han cambiado. Nadie puede abrir los archivos sin su contraseña.';

  @override
  String get autoBackupPausedTitle =>
      'En pausa tras restablecer la clave de cifrado';

  @override
  String get autoBackupPausedBody =>
      'Las copias que ya están en la carpeta conservan sus fotos y recibos. Restaure una primero si las necesita: las copias nuevas irán sustituyendo a las antiguas.';

  @override
  String get autoBackupResume => 'Seguir con las copias';

  @override
  String get autoBackupNoPremiumTitle => 'En pausa porque Premium ha terminado';

  @override
  String get autoBackupNoPremiumBody =>
      'Se conservan su carpeta, su contraseña y las copias guardadas. Las copias automáticas se reanudan cuando renueve Premium.';

  @override
  String get autoBackupFolderLostTitle =>
      'No se puede acceder a la carpeta de copias';

  @override
  String get autoBackupFolderLostBody =>
      'La aplicación ya no tiene acceso a la carpeta, o la carpeta se ha eliminado. Vuelva a elegir una carpeta. Su contraseña sigue siendo la misma.';

  @override
  String get autoBackupKeyLostTitle =>
      'Vuelva a establecer la contraseña de las copias';

  @override
  String get autoBackupKeyLostBody =>
      'Este teléfono ya no guarda la clave de sus copias automáticas. Vuelva a establecer la contraseña para continuar.';

  @override
  String get autoBackupFailingBody =>
      'No se ha podido guardar ninguna copia desde hace varios días. Compruebe que la carpeta sigue existiendo y tiene espacio libre, y luego haga una copia ahora.';

  @override
  String get autoBackupRetrying =>
      'No se pudo guardar la última copia. La aplicación volverá a intentarlo por sí sola.';

  @override
  String get autoBackupOnDeviceTitle =>
      'Las copias están en este mismo teléfono';

  @override
  String get autoBackupOnDeviceBody =>
      'Si el teléfono se pierde o se estropea, se pierden con él. Elija una carpeta en una tarjeta de memoria, o una que otra aplicación sincronice con la nube, o guarde de vez en cuando una copia en otro lugar.';

  @override
  String autoBackupVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copias en la carpeta',
      one: '1 copia en la carpeta',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupNow => 'Hacer copia ahora';

  @override
  String get autoBackupRunning => 'Haciendo la copia…';

  @override
  String get autoBackupSaved => 'Copia guardada';

  @override
  String get autoBackupUpToDate => 'Ya está al día';

  @override
  String get autoBackupBusy =>
      'Hay otra copia o restauración en curso. Inténtelo de nuevo en un momento.';

  @override
  String get autoBackupFailed => 'No se pudo guardar la copia';

  @override
  String get autoBackupOptions => 'Programación y contenido';

  @override
  String get autoBackupFrequency => 'Frecuencia';

  @override
  String get autoBackupDaily => 'Cada día';

  @override
  String get autoBackupWeekly => 'Cada semana';

  @override
  String get autoBackupKeep => 'Copias que se conservan';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'Unos $size por copia × $count';
  }

  @override
  String get autoBackupFolderSection => 'Carpeta y contraseña';

  @override
  String get autoBackupFolder => 'Carpeta';

  @override
  String get autoBackupChangeFolderTitle => '¿Cambiar de carpeta?';

  @override
  String get autoBackupChangeFolderBody =>
      'Las copias de la carpeta actual se quedan allí. La aplicación guarda una copia completa en la carpeta nueva.';

  @override
  String get autoBackupChooseFolder => 'Elegir carpeta';

  @override
  String get autoBackupCheckPassword => 'Comprobar la contraseña';

  @override
  String get autoBackupCheckRight => 'La contraseña es correcta';

  @override
  String get autoBackupCheckWrong => 'Esta no es la contraseña de las copias';

  @override
  String get autoBackupChangePassword => 'Cambiar la contraseña';

  @override
  String get autoBackupChangePasswordNote =>
      'La contraseña nueva vale para las copias que se hagan a partir de ahora. Las que ya están en la carpeta se siguen abriendo con la contraseña anterior.';

  @override
  String get autoBackupPasswordChanged => 'Contraseña cambiada';

  @override
  String get autoBackupOffTitle =>
      '¿Desactivar la copia de seguridad automática?';

  @override
  String get autoBackupOffBody =>
      'Las copias guardadas se quedan en la carpeta. Para volver a activarla, tendrá que establecer una contraseña y elegir una carpeta otra vez.';

  @override
  String get autoBackupOffConfirm => 'Desactivar';

  @override
  String get autoBackupFolderHeading => 'Elija dónde se guardan las copias';

  @override
  String get autoBackupFolderHintOwn =>
      'Cree o elija una carpeta propia, por ejemplo Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'Para estar a salvo si pierde el teléfono, elija una carpeta en una tarjeta de memoria, o una que otra aplicación sincronice con la nube.';

  @override
  String get backupBannerBodyOnDevice =>
      'Las copias automáticas se guardan en este teléfono. Guarde una copia más en otro lugar.';

  @override
  String get autoBackupNoticeBody =>
      'No se guardan copias nuevas hasta que lo revise.';

  @override
  String get autoBackupInvite => 'Activar la copia de seguridad automática';

  @override
  String get diagnosticsAutoBackupError =>
      'Error de la copia de seguridad automática';

  @override
  String get ownershipTitle => 'Coste de propiedad';

  @override
  String get ownershipLocked =>
      'Descubre cuánto te cuestan de verdad tus cosas con Premium';

  @override
  String get ownershipOpen => 'Ver detalles';

  @override
  String get ownershipSpent => 'Gasto total';

  @override
  String get ownershipPurchase => 'Compra';

  @override
  String ownershipPerYear(String amount) {
    return '$amount al año';
  }

  @override
  String get ownershipByYear => 'Gasto por año';

  @override
  String get ownershipByCategory => 'Gasto por categoría';

  @override
  String get ownershipNoDate => 'Sin fecha';

  @override
  String ownershipCovered(String percent) {
    return 'El $percent del valor de compra sigue en garantía';
  }

  @override
  String get ownershipItems => 'Artículos por coste anual';

  @override
  String get ownershipEstimate => 'Valor actual estimado';

  @override
  String get ownershipEstimateNote =>
      'Una estimación que reduce el precio de forma uniforme durante la vida útil de su categoría. No es una tasación.';

  @override
  String ownershipUndated(String items) {
    return 'Sin estimar: $items sin fecha de compra';
  }

  @override
  String get ownershipLifetimes => 'Vida útil de los artículos';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count años',
      one: '1 año',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'Las reparaciones han costado el $percent del precio de compra. Compáralo con el precio de uno nuevo.';
  }

  @override
  String get benefitOwnership =>
      'Coste de propiedad: reparaciones, mantenimiento y valor';
}
