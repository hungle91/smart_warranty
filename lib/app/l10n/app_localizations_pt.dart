// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Início';

  @override
  String get homeEmpty => 'Nenhum item ainda';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get categoriesAndRooms => 'Categorias e cômodos';

  @override
  String get categoriesTab => 'Categorias';

  @override
  String get roomsTab => 'Cômodos';

  @override
  String get unnamedItem => 'Sem nome';

  @override
  String get uncategorized => 'Sem categoria';

  @override
  String get createNew => 'Criar novo';

  @override
  String get searchHint => 'Pesquisar';

  @override
  String get noResults => 'Nenhum resultado';

  @override
  String get actionRename => 'Renomear';

  @override
  String get actionHide => 'Ocultar';

  @override
  String get actionUnhide => 'Mostrar';

  @override
  String get actionDelete => 'Excluir';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionSave => 'Salvar';

  @override
  String get hiddenBadge => 'Oculto';

  @override
  String get newCategoryTitle => 'Nova categoria';

  @override
  String get newRoomTitle => 'Novo cômodo';

  @override
  String get renameTitle => 'Renomear';

  @override
  String get nameLabel => 'Nome';

  @override
  String get errNameRequired => 'O nome é obrigatório';

  @override
  String get errNameTooLong => 'O nome deve ter no máximo 40 caracteres';

  @override
  String get errNameDuplicate => 'Este nome já está em uso';

  @override
  String get errGeneric => 'Algo deu errado. Tente novamente.';

  @override
  String deleteTitle(String name) {
    return 'Excluir \"$name\"?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens serão movidos para Sem categoria.',
      one: '1 item será movido para Sem categoria.',
      zero: 'Nenhum item será afetado.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'TV';

  @override
  String get catMobile => 'Celular';

  @override
  String get catLaptop => 'Computador';

  @override
  String get catAirConditioner => 'Ar-condicionado';

  @override
  String get catWashingMachine => 'Máquina de lavar';

  @override
  String get catRefrigerator => 'Geladeira';

  @override
  String get catWaterPurifier => 'Purificador de água';

  @override
  String get catVehicle => 'Veículo';

  @override
  String get catElectrical => 'Elétrica / inversor';

  @override
  String get catFurniture => 'Móveis';

  @override
  String get catTools => 'Ferramentas';

  @override
  String get catJewelry => 'Joias';

  @override
  String get catOther => 'Outros';

  @override
  String get roomLiving => 'Sala de estar';

  @override
  String get roomBedroom => 'Quarto';

  @override
  String get roomKitchen => 'Cozinha';

  @override
  String get roomBathroom => 'Banheiro';

  @override
  String get roomOffice => 'Escritório em casa';

  @override
  String get roomGarage => 'Garagem';

  @override
  String get roomBalcony => 'Varanda';

  @override
  String get itemFormNewTitle => 'Adicionar item';

  @override
  String get itemFormEditTitle => 'Editar item';

  @override
  String get closeTooltip => 'Fechar';

  @override
  String get fieldName => 'Nome do item';

  @override
  String get requiredMark => 'obrigatório';

  @override
  String get fieldCategory => 'Categoria';

  @override
  String get fieldRoom => 'Cômodo';

  @override
  String get sectionPurchase => 'Compra';

  @override
  String get fieldPurchaseDate => 'Data da compra';

  @override
  String get fieldPrice => 'Preço';

  @override
  String get fieldCurrency => 'Moeda';

  @override
  String get fieldRetailer => 'Loja';

  @override
  String get sectionWarranty => 'Garantia';

  @override
  String get modeMonths => 'Meses';

  @override
  String get modeUntil => 'Data de vencimento';

  @override
  String get fieldMonths => 'Meses';

  @override
  String get monthsSuffix => 'meses';

  @override
  String get fieldExpiryDate => 'Garantia vence em';

  @override
  String warrantyExpires(String date) {
    return 'Vence em: $date';
  }

  @override
  String get sectionProduct => 'Detalhes do produto';

  @override
  String get fieldBrand => 'Marca';

  @override
  String get fieldModel => 'Modelo';

  @override
  String get fieldSerial => 'Número de série';

  @override
  String get fieldBarcode => 'Código de barras';

  @override
  String get fieldInvoiceNo => 'Número da nota fiscal';

  @override
  String get fieldNotes => 'Anotações';

  @override
  String get clearDate => 'Limpar data';

  @override
  String get errItemNameTooLong => 'O nome deve ter no máximo 160 caracteres';

  @override
  String get errPurchaseInFuture => 'A data da compra não pode ser futura';

  @override
  String get errNeedPurchaseDate =>
      'A data da compra é necessária para calcular o vencimento';

  @override
  String get errEndBeforePurchase =>
      'O vencimento não pode ser anterior à data da compra';

  @override
  String get errPriceNegative => 'O preço não pode ser negativo';

  @override
  String get errPriceInvalid => 'Informe um valor válido';

  @override
  String get errMonthsRange => 'Informe de 0 a 600 meses';

  @override
  String errFieldTooLong(int max) {
    return 'Muito longo (máx. $max caracteres)';
  }

  @override
  String get discardTitle => 'Descartar alterações?';

  @override
  String get discardKeepEditing => 'Continuar editando';

  @override
  String get discardConfirm => 'Descartar';

  @override
  String get draftFoundTitle => 'Você tem um rascunho não salvo';

  @override
  String get draftRestore => 'Restaurar';

  @override
  String get saveErrNotFound => 'Este item não existe mais.';

  @override
  String get saveErrStale =>
      'Este item foi alterado em outro lugar. Volte e abra-o novamente.';

  @override
  String get saveErrCrypto =>
      'Não foi possível proteger ou ler os dados criptografados.';

  @override
  String get saveErrStorage => 'Espaço de armazenamento insuficiente.';

  @override
  String get loadErrCrypto =>
      'Não é possível ler os dados criptografados. Restaure a partir de um backup.';

  @override
  String get loadErrNotFound => 'Item não encontrado.';

  @override
  String get navReminders => 'Lembretes';

  @override
  String get navReports => 'Relatórios';

  @override
  String get emptyHomeTitle => 'Comece pelo seu item mais caro';

  @override
  String get emptyHomeBody =>
      'Adicione seu primeiro item e o Smart Warranty acompanhará a garantia e lembrará você antes do vencimento.';

  @override
  String get emptyHomeAction => 'Adicionar item';

  @override
  String get homeGreetingMorning => 'Bom dia';

  @override
  String get homeGreetingNoon => 'Bom meio-dia';

  @override
  String get homeGreetingAfternoon => 'Boa tarde';

  @override
  String get homeGreetingEvening => 'Boa noite';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Adicionar um item';

  @override
  String get quickAddScanReceipt => 'Escanear um recibo';

  @override
  String get quickAddScanReceiptHint => 'Preenche nome, data e preço';

  @override
  String get quickAddManual => 'Inserir manualmente';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count escaneamentos grátis restantes neste mês',
      one: '1 escaneamento grátis restante neste mês',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'Nenhum escaneamento grátis restante neste mês';

  @override
  String quickAddOcrBadge(int count) {
    return 'Restam $count';
  }

  @override
  String get quickAddManualHint => 'Basta digitar o nome';

  @override
  String get quickAddPickPhoto => 'Foto';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr =>
      'O arquivo será anexado, sem leitura automática';

  @override
  String get receiptTip =>
      'Coloque o recibo sobre uma superfície escura, com boa iluminação';

  @override
  String get cameraPrimerBody =>
      'Permitir o acesso à câmera para fotografar o recibo? A foto fica no seu dispositivo.';

  @override
  String get cameraDeniedBody =>
      'O acesso à câmera não foi concedido. Você ainda pode escolher uma foto existente.';

  @override
  String get cameraBlockedBody =>
      'O acesso à câmera está desativado. Ative-o nas configurações do sistema ou escolha uma foto existente.';

  @override
  String get cameraAllow => 'Permitir';

  @override
  String get cameraChoosePhoto => 'Escolher foto';

  @override
  String get openSettings => 'Abrir configurações';

  @override
  String get actionClose => 'Fechar';

  @override
  String get fabAddItem => 'Adicionar item';

  @override
  String itemDeleted(String name) {
    return '$name excluído';
  }

  @override
  String get actionUndo => 'Desfazer';

  @override
  String get actionRestore => 'Restaurar';

  @override
  String get recentlyDeletedTitle => 'Excluídos recentemente';

  @override
  String get recentlyDeletedEmpty => 'Nada excluído';

  @override
  String get recentlyDeletedNote =>
      'Os itens excluídos ficam guardados por 30 dias para que você possa restaurá-los.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'faltam $count dias',
      one: 'falta 1 dia',
    );
    return 'Excluído em $date · $_temp0';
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
    return 'Ações para $name';
  }

  @override
  String get menuActions => 'Ações';

  @override
  String get statusActive => 'Na garantia';

  @override
  String get statusExpiringSoon => 'Vence em breve';

  @override
  String get statusExpired => 'Vencida';

  @override
  String get statusNone => 'Sem informações de garantia';

  @override
  String get remainingLastDay => 'Último dia de garantia hoje';

  @override
  String get expiredYesterday => 'Venceu ontem';

  @override
  String get warrantyNoInfo => 'Ainda sem informações de garantia';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mês',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anos',
      one: '1 ano',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return 'Restam $text';
  }

  @override
  String expiredAgo(String text) {
    return 'Venceu há $text';
  }

  @override
  String get attachStripLabel => 'Anexos';

  @override
  String get attachAddPhoto => 'Foto';

  @override
  String get attachAddReceipt => 'Recibo';

  @override
  String get attachSheetTitle => 'Adicionar um arquivo';

  @override
  String get attachKindHeading => 'Tipo de arquivo';

  @override
  String get kindPhoto => 'Foto';

  @override
  String get kindReceipt => 'Recibo';

  @override
  String get kindWarrantyCard => 'Cartão de garantia';

  @override
  String get kindManual => 'Manual';

  @override
  String get kindServiceBill => 'Nota de serviço';

  @override
  String get kindOther => 'Outro';

  @override
  String get attachSourceCamera => 'Tirar uma foto';

  @override
  String get attachSourceGallery => 'Escolher uma foto';

  @override
  String get attachSourcePdf => 'Escolher um PDF';

  @override
  String get attachRemove => 'Remover arquivo';

  @override
  String get attachProcessing => 'Processando arquivo';

  @override
  String get actionProcessing => 'Processando';

  @override
  String get attachErrStorageFull =>
      'O armazenamento está cheio. Libere espaço e tente novamente.';

  @override
  String get attachErrTooLarge =>
      'Este arquivo é grande demais (máximo de 25 MB).';

  @override
  String get attachErrUnsupported =>
      'Só são aceitos arquivos JPEG, PNG, WebP e PDF.';

  @override
  String get attachErrCorrupt => 'Não foi possível ler este arquivo.';

  @override
  String get attachErrNotFound => 'Arquivo não encontrado.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Item salvo, mas $count arquivos não puderam ser anexados.',
      one: 'Item salvo, mas 1 arquivo não pôde ser anexado.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Duplicar';

  @override
  String get actionShareInfo => 'Compartilhar informações';

  @override
  String savedNamed(String name) {
    return '$name salvo';
  }

  @override
  String get itemDuplicated => 'Item duplicado';

  @override
  String get openInvoice => 'Abrir recibo';

  @override
  String get addWarrantyInfo => 'Adicionar garantia';

  @override
  String get detailSectionProduct => 'Produto';

  @override
  String get serialShow => 'Mostrar';

  @override
  String get serialHide => 'Ocultar';

  @override
  String get serialCopy => 'Copiar';

  @override
  String get serialCopied => 'Número de série copiado';

  @override
  String itemCopyName(String name) {
    return '$name (cópia)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Fotos e documentos ($count)';
  }

  @override
  String get viewerActionShare => 'Compartilhar';

  @override
  String get viewerActionChangeKind => 'Alterar tipo';

  @override
  String get viewerChangeKindTitle => 'Alterar tipo de arquivo';

  @override
  String get viewerEncryptedNote =>
      'Os arquivos são criptografados neste dispositivo. Ao compartilhar, uma cópia descriptografada é enviada.';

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
    return 'Mostrando apenas as primeiras $count páginas';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, arquivo $index de $total';
  }

  @override
  String get homeSearchHint => 'Pesquisar itens, marca, série…';

  @override
  String get clearSearch => 'Limpar pesquisa';

  @override
  String get filterAll => 'Todos';

  @override
  String get sortLabel => 'Ordenar';

  @override
  String get sortExpiry => 'Vencimento mais próximo';

  @override
  String get sortName => 'Nome';

  @override
  String get sortPurchaseDate => 'Data da compra';

  @override
  String get sortPrice => 'Preço';

  @override
  String get noMatchesTitle => 'Nenhum item encontrado';

  @override
  String get clearFilters => 'Limpar filtros';

  @override
  String get settingsExpiringTitle => 'Limite para \"Vence em breve\"';

  @override
  String get settingsExpiringHint =>
      'Itens cuja garantia termina dentro deste número de dias são considerados como vencendo em breve.';

  @override
  String get attentionTitle => 'Precisa de atenção';

  @override
  String get overviewSubtitle => 'Todas as suas garantias num só lugar';

  @override
  String get ringCaption => 'em garantia';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent% dos itens com data em garantia, $inWarranty de $tracked: $active com bastante tempo, $soon a expirar, $expired expiradas';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return 'Em garantia: $inWarranty de $tracked com data';
  }

  @override
  String get overviewLegendActive => 'Com bastante tempo';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count, toque para filtrar';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Valor total dos itens comprados';

  @override
  String get reportsAddPrice =>
      'Adicione o preço de compra para ver o valor total';

  @override
  String reportsActive(int count) {
    return '$count na garantia';
  }

  @override
  String get reportsTimelineTitle =>
      'Garantias que vencem nos próximos 12 meses';

  @override
  String reportsTimelinePeak(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return 'Pico: $month, $_temp0';
  }

  @override
  String get reportsTimelineNone =>
      'Nenhuma garantia vence nos próximos 12 meses';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'Gráfico de barras dos vencimentos de garantia nos próximos 12 meses. A tabela abaixo lista todos os meses.';

  @override
  String get reportsTableToggle => 'Ver como tabela';

  @override
  String get reportsTableMonth => 'Mês';

  @override
  String get reportsTableCount => 'Itens vencendo';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count itens';
  }

  @override
  String get reportsBreakdownTitle => 'Por cômodo';

  @override
  String get benefitBreakdown => 'Divisão do valor por cômodo e categoria';

  @override
  String get reportsBreakdownByCategory => 'Por categoria';

  @override
  String get reportsNoRoom => 'Sem cômodo';

  @override
  String reportsBreakdownRest(int count) {
    return 'Outros ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return '$items em outras moedas não incluídos';
  }

  @override
  String get reportsBreakdownLocked =>
      'Veja quanto vale cada cômodo com o Premium';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'Exportar relatório PDF para seguro';

  @override
  String get reportPdfTitle => 'Relatório de garantias para seguro';

  @override
  String reportPdfGenerated(String date) {
    return 'Gerado em $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Proprietário: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Itens: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'Na garantia: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Valor total: $amount';
  }

  @override
  String get reportPdfColumnItem => 'Item';

  @override
  String get reportPdfColumnBrandModel => 'Marca / modelo';

  @override
  String get reportPdfColumnSerial => 'Série';

  @override
  String get reportPdfColumnPurchased => 'Compra';

  @override
  String get reportPdfColumnPrice => 'Preço';

  @override
  String get reportPdfColumnStatus => 'Garantia';

  @override
  String get reportPdfAppendix => 'Anexo: recibos';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Recibo: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return '$count imagens não puderam ser incluídas neste relatório';
  }

  @override
  String get reportPdfFooter => 'Preços conforme registrados pelo proprietário';

  @override
  String reportPdfPage(String page, String total) {
    return 'Página $page / $total';
  }

  @override
  String get reportExportTitle => 'Relatório PDF para seguro';

  @override
  String get reportScopeTitle => 'O que incluir';

  @override
  String get reportScopeStatus => 'Status';

  @override
  String get reportScopePick => 'Escolher…';

  @override
  String get reportOptPhotos => 'Incluir fotos dos itens';

  @override
  String get reportOptReceipts => 'Incluir recibos no anexo';

  @override
  String get reportOptMask => 'Ocultar números de série';

  @override
  String get reportOptMaskHint => 'Apenas os últimos 4 caracteres são exibidos';

  @override
  String get reportOptOwner => 'Nome do proprietário (opcional)';

  @override
  String get reportPreviewTitle => 'Prévia da página 1';

  @override
  String get reportPreviewEmpty => 'Nenhum item neste escopo';

  @override
  String get reportPreviewFailed => 'Não foi possível exibir a prévia';

  @override
  String get reportExportAction => 'Exportar e compartilhar';

  @override
  String reportGenerating(int done, int total) {
    return 'Criando PDF… $done/$total itens';
  }

  @override
  String get reportFontJapanese => 'japonês';

  @override
  String get reportFontKorean => 'coreano';

  @override
  String get reportFontChineseSimplified => 'chinês simplificado';

  @override
  String get reportFontChineseTraditional => 'chinês tradicional';

  @override
  String get reportFontNeededTitle => 'Baixar uma fonte?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'Este relatório precisa da fonte $fonts ($size) para mostrar o texto. Ela é baixada uma vez e guardada neste dispositivo.';
  }

  @override
  String get reportFontDownload => 'Baixar';

  @override
  String reportFontDownloading(int percent) {
    return 'Baixando fonte… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'Fonte não baixada';

  @override
  String get reportFontFailedBody =>
      'Você pode exportar agora, mas alguns caracteres podem aparecer como quadrados.';

  @override
  String get reportFontExportAnyway => 'Exportar mesmo assim';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'A fonte $fonts ($size) será baixada quando você exportar.';
  }

  @override
  String reportSkippedSnack(int count) {
    return '$count imagens não puderam ser incluídas no relatório';
  }

  @override
  String get reportExportFailed => 'Não foi possível criar o PDF';

  @override
  String get notifChannelWarranty => 'Lembretes de garantia';

  @override
  String get notifChannelMaintenance => 'Manutenção';

  @override
  String get notifChannelCustom => 'Lembretes personalizados';

  @override
  String get notifTitleLastDay => 'Último dia de garantia hoje';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faltam $days dias de garantia',
      one: 'Falta 1 dia de garantia',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'Garantia vencendo em breve';

  @override
  String notifBodyLastDay(String item) {
    return '$item: verifique hoje';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: verifique e acione a garantia, se necessário';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: a garantia termina em $date (faltam $days dias). Verificar antes disso?';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count garantias vencendo em breve';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: hoje';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: faltam $days dias';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'Uma garantia vence em breve. Abra o app para ver.';

  @override
  String get notifGroupHiddenBody => 'Abra o app para ver.';

  @override
  String get notifActionView => 'Ver';

  @override
  String get notifActionSnoozeSevenDays => 'Adiar 7 dias';

  @override
  String get notifActionSnoozeToLastDay => 'Adiar até o último dia';

  @override
  String get notifActionDone => 'Concluído';

  @override
  String get notifActionMute => 'Parar de lembrar';

  @override
  String remSegUpcoming(int count) {
    return 'Próximos ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'Atrasados ($count)';
  }

  @override
  String get remSegDone => 'Concluídos';

  @override
  String get remGroupToday => 'Hoje';

  @override
  String get remGroupThisWeek => 'Esta semana';

  @override
  String get remGroupThisMonth => 'Este mês';

  @override
  String get remGroupLater => 'Mais tarde';

  @override
  String remNextDates(String dates) {
    return 'Lembretes seguintes: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'Fim: $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Próximo lembrete: $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Lembrado: $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Marcado como concluído ($milestone)';
  }

  @override
  String get remActionDone => 'Concluir';

  @override
  String get remDoneSnack => 'Marcado como concluído';

  @override
  String get remSnoozedSevenDays => 'Adiado por 7 dias';

  @override
  String get remSnoozedToLastDay => 'Adiado até o último dia';

  @override
  String get remEmptyUpcoming => 'Nenhum lembrete próximo';

  @override
  String get remEmptyUpcomingBody =>
      'Lembretes de garantia e personalizados aparecem aqui.';

  @override
  String get remEmptyOverdue => 'Nenhum lembrete atrasado';

  @override
  String get remEmptyOverdueBody =>
      'Lembretes atrasados e não concluídos aparecem aqui.';

  @override
  String get remEmptyDone => 'Nenhum lembrete concluído';

  @override
  String get remEmptyDoneBody =>
      'Lembretes marcados como feitos aparecem aqui.';

  @override
  String remBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lembretes precisam de atenção',
      one: '1 lembrete precisa de atenção',
    );
    return '$_temp0';
  }

  @override
  String get setRemSection => 'Lembretes';

  @override
  String get setRemEnabled => 'Lembretes de garantia';

  @override
  String get setRemOffsets => 'Dias de lembrete padrão';

  @override
  String get setRemTime => 'Horário do lembrete';

  @override
  String remOffsetsValue(String days) {
    return '$days dias antes';
  }

  @override
  String get remOffsetsSheetHint =>
      'Escolha quando ser lembrado antes de a garantia terminar.';

  @override
  String get remOffsetOnDay => 'No último dia';

  @override
  String get remOffsetsUseDefault => 'Usar padrão';

  @override
  String get remOffsetsNeedOne => 'Escolha pelo menos um';

  @override
  String get formRemSection => 'Lembretes';

  @override
  String get formRemSwitch => 'Lembrar-me desta garantia';

  @override
  String formRemOffsets(String value) {
    return 'Lembrar antes: $value dias';
  }

  @override
  String detailRemRow(int count) {
    return 'Lembretes ($count próximos)';
  }

  @override
  String get detailRemOff => 'Lembretes de garantia: desativados';

  @override
  String get remBannerOff => 'As notificações estão desativadas';

  @override
  String get remBannerEnable => 'Ativar';

  @override
  String get primerTitle => 'Seja lembrado a tempo';

  @override
  String get primerBody =>
      'O Smart Warranty pode notificar você antes de uma garantia terminar. Os lembretes ficam neste dispositivo.';

  @override
  String get primerBodyReminder =>
      'O Smart Warranty pode notificar você quando chegar a data de um lembrete. Os lembretes ficam neste dispositivo.';

  @override
  String get primerAllow => 'Permitir';

  @override
  String get primerLater => 'Agora não';

  @override
  String get notifHiddenCustomBody =>
      'Você tem um lembrete. Abra o app para ver.';

  @override
  String get remAdd => 'Adicionar lembrete';

  @override
  String get remDeletedSnack => 'Lembrete excluído';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return 'Repete a cada $_temp0';
  }

  @override
  String get remFormNewTitle => 'Novo lembrete';

  @override
  String get remFormEditTitle => 'Editar lembrete';

  @override
  String get remFieldItem => 'Item';

  @override
  String get remFieldTitle => 'Título';

  @override
  String get remFieldDate => 'Data';

  @override
  String get remFieldTime => 'Horário';

  @override
  String get remFieldRepeat => 'Repetir';

  @override
  String get remRepeatNone => 'Não repete';

  @override
  String get remRepeatEveryN => 'Intervalo em dias';

  @override
  String get remRepeatDaysField => 'Dias entre os lembretes';

  @override
  String get remErrItem => 'Escolha um item';

  @override
  String get remNoItemsTitle => 'Adicione um item primeiro';

  @override
  String get remNoItemsBody =>
      'Um lembrete pertence a um item. Adicione um e depois crie o lembrete.';

  @override
  String get remErrTitle => 'Informe um título';

  @override
  String get remErrTitleLong => 'Use no máximo 80 caracteres';

  @override
  String get remErrDate => 'Escolha uma data';

  @override
  String get remErrPast => 'Escolha hoje ou uma data posterior';

  @override
  String get remErrRepeat => 'Use um número de 1 a 365';

  @override
  String get scanReviewTitle => 'Revisar detalhes';

  @override
  String get scanDiscardTitle => 'Descartar os dados digitalizados?';

  @override
  String get scanReading => 'Lendo o recibo…';

  @override
  String scanFoundCount(int count) {
    return '$count detalhes encontrados';
  }

  @override
  String get scanFromReceipt => 'Do recibo';

  @override
  String get scanTapToEnter => '—  (toque para inserir)';

  @override
  String scanReceiptSays(String value) {
    return 'No recibo: $value';
  }

  @override
  String get scanUseValue => 'Usar';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'Da última vez, você informou $duration para $name';
  }

  @override
  String get scanNothingRead =>
      'Não foi possível ler nenhum texto no recibo. Você ainda pode inserir manualmente – a foto está anexada.';

  @override
  String get scanRetake => 'Tirar outra';

  @override
  String get scanMoreDetails => 'Mais detalhes';

  @override
  String get scanZoomReceipt => 'Ampliar a foto do recibo';

  @override
  String get quickAddScanCode => 'Escanear um código';

  @override
  String get codeScanTitle => 'Escanear um código';

  @override
  String get codeScanHint =>
      'Aponte a câmera para um código de barras ou QR code';

  @override
  String get codeManual => 'Inserir código manualmente';

  @override
  String get codeManualLabel => 'Código';

  @override
  String get codeFlashTooltip => 'Flash';

  @override
  String get codeCameraError =>
      'Não foi possível iniciar a câmera. Você ainda pode digitar o código à mão.';

  @override
  String codeMatchTitle(String name) {
    return 'Você já salvou $name';
  }

  @override
  String get codeUseAsSerial => 'Usar como número de série?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'O código parece um número de série: $serial';
  }

  @override
  String get codeNotSerial => 'Não';

  @override
  String get codePrimerBody =>
      'Permitir o acesso à câmera para escanear códigos? Nada sai do seu dispositivo.';

  @override
  String get codeDeniedBody =>
      'O acesso à câmera não foi concedido, então não é possível escanear códigos.';

  @override
  String get codeBlockedBody =>
      'O acesso à câmera está desativado. Ative-o nas configurações do sistema para escanear códigos.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'Proteção completa para os bens da sua casa';

  @override
  String get benefitItems => 'Itens ilimitados';

  @override
  String get benefitPdf => 'Relatórios PDF para seguro';

  @override
  String get benefitBackup => 'Backups com fotos e recibos';

  @override
  String get benefitAppLock => 'Bloqueio do app';

  @override
  String get benefitOcr => 'Escaneamento de recibos ilimitado';

  @override
  String get benefitAttachments => 'Arquivos ilimitados por item';

  @override
  String get benefitCsv => 'Exportação CSV';

  @override
  String get planYearly => 'Plano anual';

  @override
  String get planMonthly => 'Plano mensal';

  @override
  String get planLifetime => 'Vitalício';

  @override
  String pricePerYear(String price) {
    return '$price/ano';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/mês';
  }

  @override
  String paywallSave(int percent) {
    return 'Economize $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return '$days dias grátis';
  }

  @override
  String get paywallTrialGeneric => 'Teste grátis';

  @override
  String paywallCtaTrialDays(int days) {
    return 'Testar grátis por $days dias';
  }

  @override
  String get paywallCtaTrial => 'Testar grátis';

  @override
  String get paywallCtaBuy => 'Comprar';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'Após $days dias de teste, renova automaticamente por $price até você cancelar. Cancele quando quiser no Google Play.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'Após o teste grátis, renova automaticamente por $price até você cancelar. Cancele quando quiser no Google Play.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. Renova automaticamente até você cancelar. Cancele quando quiser no Google Play.';
  }

  @override
  String get paywallLifetimeTerms =>
      'Pagamento único, sem renovação automática.';

  @override
  String get paywallClose => 'Fechar';

  @override
  String get paywallRestore => 'Restaurar compras';

  @override
  String get paywallTerms => 'Termos';

  @override
  String get paywallPrivacy => 'Privacidade';

  @override
  String get paywallOfferingError => 'Não foi possível carregar os planos.';

  @override
  String get paywallBuying => 'Processando sua compra';

  @override
  String get paywallPending =>
      'Sua compra está pendente. O Premium será ativado assim que ela for concluída.';

  @override
  String get paywallFailed =>
      'A compra não foi concluída. Tente novamente mais tarde.';

  @override
  String get paywallWelcomeTitle => 'Boas-vindas ao Premium';

  @override
  String get paywallContinue => 'Continuar';

  @override
  String get restoreDone => 'Premium restaurado.';

  @override
  String get restoreNone => 'Nenhuma compra encontrada para restaurar.';

  @override
  String get restoreFailed =>
      'A restauração falhou. Seus dados não foram alterados.';

  @override
  String get purchaseRestoreFailed =>
      'Não foi possível restaurar as compras. Verifique sua conexão e tente novamente.';

  @override
  String get restoreBackupAction => 'Restaurar um backup';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Ver Premium';

  @override
  String itemsLimitTitle(int limit) {
    return 'Você usou $limit/$limit itens grátis';
  }

  @override
  String get itemsLimitBody =>
      'Assine o Premium para adicionar quantos itens quiser. Os que você já tem continuam como estão.';

  @override
  String get settingsSecuritySection => 'Segurança';

  @override
  String get lockSettingTitle => 'Bloqueio do app';

  @override
  String get lockAutoLockTitle => 'Bloquear após';

  @override
  String get lockTimeoutImmediate => 'Imediatamente';

  @override
  String get lockTimeout1m => '1 minuto';

  @override
  String get lockTimeout5m => '5 minutos';

  @override
  String get lockScreenTitle => 'O Smart Warranty está bloqueado';

  @override
  String get lockScreenBody =>
      'Use a impressão digital, o rosto ou o bloqueio de tela para abrir. O conteúdo fica oculto na tela de apps recentes.';

  @override
  String get lockUnlock => 'Desbloquear';

  @override
  String get lockAuthReasonUnlock => 'Desbloquear o Smart Warranty';

  @override
  String get lockAuthReasonEnable => 'Confirme para ativar o bloqueio do app';

  @override
  String get lockAuthReasonDisable =>
      'Confirme para desativar o bloqueio do app';

  @override
  String get lockEnableTitle => 'Ativar bloqueio do app';

  @override
  String get lockEnableBody =>
      'As notificações não mostrarão nomes de itens enquanto o bloqueio do app estiver ativado. O bloqueio apenas impede que outras pessoas abram o app; não adiciona criptografia.';

  @override
  String get lockEnableConfirm => 'Ativar';

  @override
  String get lockNoScreenLockTitle => 'Defina um bloqueio de tela primeiro';

  @override
  String get lockNoScreenLockBody =>
      'O bloqueio do app usa o bloqueio de tela do seu celular. Defina um nas configurações do sistema e tente novamente.';

  @override
  String get lockOpenSecuritySettings => 'Abrir configurações de segurança';

  @override
  String get lockTurnedOffTitle => 'Bloqueio do app desativado';

  @override
  String get lockTurnedOffBody =>
      'Seu celular não tem mais bloqueio de tela, então o bloqueio do app foi desativado. Defina um bloqueio de tela e ative o bloqueio do app de novo em Configurações.';

  @override
  String get settingsUpgradeShort => 'Fazer upgrade';

  @override
  String get settingsManageShort => 'Gerenciar';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '$used/$limit itens gratuitos usados';
  }

  @override
  String get backupLastToday => 'Hoje';

  @override
  String backupLastDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count dias',
      one: 'há 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get backupLastNever => 'Nunca';

  @override
  String get settingsPremiumActive => 'O Premium está ativo';

  @override
  String get settingsPremiumLifetime => 'Vitalício';

  @override
  String settingsPremiumUntil(String date) {
    return 'Válido até $date';
  }

  @override
  String get settingsAppearanceSection => 'Aparência';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get settingsComfortTitle => 'Visualização confortável';

  @override
  String get settingsComfortHint =>
      'Texto e botões maiores, rótulos sob os ícones, cartões mais simples.';

  @override
  String get settingsDynamicColorTitle => 'Cor dinâmica';

  @override
  String get settingsDynamicColorHint =>
      'Usa a cor de destaque do sistema. Requer Android 12 ou superior. As cores de status da garantia permanecem as mesmas.';

  @override
  String get comfortPreviewItemName => 'Máquina de lavar';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Lavanderia';

  @override
  String get onboardingSkip => 'Pular';

  @override
  String get onboardingContinue => 'Continuar';

  @override
  String get onboardingStart => 'Começar';

  @override
  String get onboardingStep1Title => 'Todos os seus recibos em um só lugar';

  @override
  String get onboardingStep1Body =>
      'Fotografe recibos e cartões de garantia e encontre-os de novo em 2 segundos';

  @override
  String get onboardingStep2Title => 'Nunca perca o prazo da garantia';

  @override
  String get onboardingStep2Body =>
      'Lembretes 30 dias e 7 dias antes e no dia do vencimento';

  @override
  String get onboardingStep3Title => 'Privado no seu celular';

  @override
  String get onboardingStep3Body =>
      'Sem necessidade de conta. Recibos, números de série e anotações são criptografados e ficam somente neste celular';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Etapa $current de $total';
  }

  @override
  String get quickSetupTitle => 'Configuração rápida';

  @override
  String get quickSetupSubtitle => 'Escolha uma moeda e um estilo de exibição.';

  @override
  String get quickSetupCurrencyHint =>
      'Usada em novos itens e totais. Escolhida de acordo com seu idioma.';

  @override
  String get onboardingStep1Note =>
      'Sem conta · os dados ficam no seu telefone';

  @override
  String get onboardingStep2Note =>
      'Você pode mudar os lembretes quando quiser em Configurações';

  @override
  String get onboardingStep3Note => 'Bloqueie o app com digital ou rosto';

  @override
  String get quickSetupBadge => 'Última etapa';

  @override
  String get quickSetupNote => 'Você pode mudar isso depois em Configurações';

  @override
  String get quickSetupPreview => 'Pré-visualização';

  @override
  String get settingsCurrencyTitle => 'Moeda';

  @override
  String get currencyPickerTitle => 'Escolher moeda';

  @override
  String get currencySearchHint => 'Pesquisar pelo código da moeda';

  @override
  String get settingsBackupSection => 'Backup e transferência';

  @override
  String get settingsOrganizeSection => 'Organizar';

  @override
  String get settingsBackupSub => 'Salve seus itens em um arquivo';

  @override
  String get settingsRestoreSub => 'Traga os itens de volta de um backup';

  @override
  String get settingsImportSub => 'Adicione itens de uma planilha';

  @override
  String get settingsExportSub => 'Salve sua lista de itens como planilha';

  @override
  String get backupTitle => 'Fazer backup';

  @override
  String get restoreTitle => 'Restaurar';

  @override
  String get backupStepContent => 'Conteúdo';

  @override
  String get backupStepPassword => 'Senha';

  @override
  String get backupStepSave => 'Salvar';

  @override
  String backupFreeWarning(int files) {
    return 'Este backup não incluirá $files fotos e recibos. Os recibos são sua prova ao acionar uma garantia. O Premium faz backup de tudo.';
  }

  @override
  String get backupThumbsOnly => 'Manter só miniaturas';

  @override
  String get backupTooLarge =>
      'Este backup tem mais de 2 GB. Mantenha apenas miniaturas para reduzi-lo.';

  @override
  String get backupTooLargeThumbs =>
      'Este backup ainda passa de 2 GB porque recibos e documentos mantêm os originais.';

  @override
  String get backupContinue => 'Continuar';

  @override
  String get backupPasswordLabel => 'Senha';

  @override
  String get backupPasswordConfirm => 'Confirmar senha';

  @override
  String get backupPasswordShow => 'Mostrar senha';

  @override
  String get backupPasswordHide => 'Ocultar senha';

  @override
  String get backupPasswordHelp => 'Pelo menos 8 caracteres';

  @override
  String get backupPasswordTooShort => 'Use pelo menos 8 caracteres';

  @override
  String get backupPasswordMismatch => 'As senhas não coincidem';

  @override
  String get backupStrengthWeak => 'Fraca';

  @override
  String get backupStrengthFair => 'Razoável';

  @override
  String get backupStrengthStrong => 'Forte';

  @override
  String get backupPasswordWarning =>
      'O Smart Warranty não consegue recuperar esta senha. Guarde-a em um lugar seguro.';

  @override
  String get backupPasswordSaved => 'Guardei a senha em um lugar seguro';

  @override
  String get backupNotEstimated => 'Não estimado';

  @override
  String get backupMissingLength =>
      'Digite uma senha com pelo menos 8 caracteres.';

  @override
  String get backupMissingConfirm => 'Digite a mesma senha novamente.';

  @override
  String get backupMissingTick => 'Marque a caixa depois de guardar a senha.';

  @override
  String get backupSaving => 'Criando o backup…';

  @override
  String backupProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String get backupPicking => 'Escolha onde salvar o arquivo';

  @override
  String get backupNotSavedTitle => 'Ainda não salvo';

  @override
  String get backupNotSavedBody =>
      'O backup está pronto, mas você ainda não escolheu onde salvá-lo.';

  @override
  String get backupChooseLocation => 'Escolher local';

  @override
  String get backupLeave => 'Sair';

  @override
  String backupDoneTitle(int items) {
    return 'Backup de $items itens concluído';
  }

  @override
  String get backupDoneTip =>
      'Guarde o arquivo em outro lugar além deste celular, como o Google Drive ou um computador. Se perder o celular, você ainda poderá restaurar.';

  @override
  String backupDoneSkippedFields(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count campos não puderam ser lidos e ficaram vazios',
      one: '1 campo não pôde ser lido e ficou vazio',
    );
    return '$_temp0';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos não puderam ser lidos e não estão no backup',
      one: '1 arquivo não pôde ser lido e não está no backup',
    );
    return '$_temp0';
  }

  @override
  String get backupDone => 'Concluir';

  @override
  String get backupFailedStorage => 'Espaço livre insuficiente para o backup.';

  @override
  String get backupFailedGeneric => 'Não foi possível fazer o backup.';

  @override
  String get backupTryAgain => 'Tentar novamente';

  @override
  String get backupStopTitle => 'Interromper o backup?';

  @override
  String get backupStopBody => 'O arquivo inacabado será excluído.';

  @override
  String get backupStopConfirm => 'Interromper';

  @override
  String get backupKeepGoing => 'Continuar';

  @override
  String get backupContentHeading => 'O que será salvo no backup?';

  @override
  String get backupStatItems => 'itens';

  @override
  String get backupStatFiles => 'fotos e documentos';

  @override
  String backupLastAt(String when) {
    return 'Último backup: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'Arquivo menor, cerca de $size. Os recibos ficam completos.';
  }

  @override
  String get backupEncryptedNote =>
      'O arquivo de backup é criptografado com a senha que você definir na próxima etapa.';

  @override
  String get backupPasswordHeading => 'Defina uma senha para o backup';

  @override
  String get backupBack => 'Voltar';

  @override
  String get backupDoneBody =>
      'Fotos e recibos estão no arquivo, criptografados com sua senha.';

  @override
  String get backupDoneBodyNoFiles =>
      'Fotos e recibos não estão neste arquivo. Ele é criptografado com sua senha.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items itens · $files arquivos · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items itens · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Escolha o arquivo de backup (.swbackup) que deseja restaurar.';

  @override
  String get restoreChooseFile => 'Escolher arquivo';

  @override
  String restorePasswordPrompt(String name) {
    return 'Digite a senha de $name';
  }

  @override
  String get restoreOpen => 'Abrir';

  @override
  String get restoreWrongPassword => 'Senha incorreta';

  @override
  String get restoreErrCorrupted =>
      'O arquivo de backup está danificado ou incompleto. Nada foi alterado neste celular.';

  @override
  String get restoreErrNotBackup => 'Este não é um backup do Smart Warranty.';

  @override
  String get restoreErrNewer =>
      'Este backup foi criado por uma versão mais recente do app. Atualize o app e tente novamente.';

  @override
  String get restoreNoFiles => 'Este backup não tem fotos nem recibos.';

  @override
  String get restoreThumbsOnly =>
      'Algumas fotos deste backup são apenas miniaturas.';

  @override
  String get restoreUpdateExisting =>
      'Atualizar itens que já tenho se o backup for mais recente';

  @override
  String get restoreAction => 'Restaurar';

  @override
  String get restoring => 'Restaurando…';

  @override
  String get restoreKeepOpenNote =>
      'Mantenha o app aberto até a restauração terminar.';

  @override
  String restoreDoneTitle(int added) {
    return '$added itens restaurados';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '$count itens já existentes foram ignorados';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '$count itens foram atualizados';
  }

  @override
  String restoreDoneFiles(int count) {
    return '$count arquivos não puderam ser restaurados';
  }

  @override
  String restoreDamaged(int count) {
    return '$count registros danificados não podem ser restaurados';
  }

  @override
  String get restoreFailedStorage =>
      'Espaço livre insuficiente para restaurar. Libere espaço neste telefone e tente novamente. Seus dados não foram alterados.';

  @override
  String get restoreRetryNote =>
      'A última restauração não terminou. Seus dados não foram alterados. Digite a senha para tentar novamente.';

  @override
  String get restoreChooseOther => 'Escolher outro arquivo';

  @override
  String get backupBannerTitle => 'Faça backup dos seus itens';

  @override
  String get backupBannerBody =>
      'Já faz mais de 30 dias. Salve um backup para que a perda do celular não leve seus recibos junto.';

  @override
  String get backupBannerAction => 'Fazer backup';

  @override
  String get backupBannerDismiss => 'Dispensar';

  @override
  String get csvImportTitle => 'Importar CSV';

  @override
  String get csvExportTitle => 'Exportar CSV';

  @override
  String get csvPickPrompt =>
      'Escolha um arquivo CSV. As colunas são associadas automaticamente e você poderá ajustá-las a seguir.';

  @override
  String get csvPickAction => 'Escolher arquivo';

  @override
  String get csvErrTooLarge => 'O arquivo tem mais de 5 MB.';

  @override
  String get csvErrUnreadable => 'Não foi possível ler o arquivo.';

  @override
  String get csvErrEmpty => 'O arquivo não tem linhas de dados.';

  @override
  String csvFileSummary(int rows, int columns) {
    String _temp0 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows linhas',
      one: '1 linha',
    );
    String _temp1 = intl.Intl.pluralLogic(
      columns,
      locale: localeName,
      other: '$columns colunas',
      one: '1 coluna',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get csvAutoDetected => 'detectado automaticamente';

  @override
  String get csvMapTitle => 'Associe as colunas aos campos do Smart Warranty';

  @override
  String get csvMapSkip => 'Ignorar';

  @override
  String get csvMapUnrecognized => 'Não reconhecida';

  @override
  String get csvMapFileColumn => 'Coluna no arquivo';

  @override
  String get csvMapNameRequired => 'Associe uma coluna a Nome para continuar';

  @override
  String get csvPreviewTitle => 'Prévia da primeira linha';

  @override
  String csvPreviewRow(int row) {
    return 'Linha $row';
  }

  @override
  String csvImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count linhas',
      one: 'Importar 1 linha',
    );
    return '$_temp0';
  }

  @override
  String get csvImportFailed =>
      'Não foi possível importar. Nada foi adicionado.';

  @override
  String csvOverLimitTitle(int count) {
    return 'Mais $count itens exigem o Premium';
  }

  @override
  String get csvOverLimitBody =>
      'O plano gratuito comporta 25 itens. Assine o Premium para adicionar o restante.';

  @override
  String get csvViewErrors => 'Ver linhas com erro';

  @override
  String get csvErrorsTitle => 'Linhas com erros';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Linha $row: $reasons';
  }

  @override
  String get csvShareErrors => 'Compartilhar';

  @override
  String get csvDone => 'Concluir';

  @override
  String get csvRowDateInvalid => 'A data não é válida';

  @override
  String get csvRowPriceUnreadable => 'Não foi possível ler o preço';

  @override
  String get csvRowMonthsUnreadable =>
      'Não foi possível ler os meses de garantia';

  @override
  String get csvRowCategoryTooLong => 'O nome da categoria é muito longo';

  @override
  String get csvRowRoomTooLong => 'O nome do cômodo é muito longo';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'Nome';

  @override
  String get csvFieldCategory => 'Categoria';

  @override
  String get csvFieldRoom => 'Cômodo';

  @override
  String get csvFieldBrand => 'Marca';

  @override
  String get csvFieldModel => 'Modelo';

  @override
  String get csvFieldSerial => 'Número de série';

  @override
  String get csvFieldBarcode => 'Código de barras';

  @override
  String get csvFieldPurchaseDate => 'Data da compra';

  @override
  String get csvFieldPrice => 'Preço';

  @override
  String get csvFieldCurrency => 'Moeda';

  @override
  String get csvFieldRetailer => 'Loja';

  @override
  String get csvFieldInvoiceNo => 'Número da nota fiscal';

  @override
  String get csvFieldWarrantyMonths => 'Meses de garantia';

  @override
  String get csvFieldWarrantyEnd => 'Fim da garantia';

  @override
  String get csvFieldStatus => 'Status';

  @override
  String get csvFieldNotes => 'Anotações';

  @override
  String get csvExportDelimiter => 'Separador';

  @override
  String get csvDelimComma => 'Vírgula ( , )';

  @override
  String get csvDelimSemicolon => 'Ponto e vírgula ( ; )';

  @override
  String get csvExportHint =>
      'Use ponto e vírgula se sua planilha abrir tudo em uma única coluna.';

  @override
  String get csvExportAction => 'Exportar';

  @override
  String get csvExportFailed => 'Não foi possível exportar o arquivo.';

  @override
  String get settingsVersionTitle => 'Versão';

  @override
  String get diagnosticsTitle => 'Diagnóstico';

  @override
  String get diagnosticsScheduled => 'Lembretes agendados';

  @override
  String get diagnosticsSchedulerError => 'Último erro do agendador';

  @override
  String get diagnosticsAppError => 'Último erro do app';

  @override
  String get diagnosticsNone => 'Nenhum';

  @override
  String get diagnosticsDataSize => 'Tamanho dos dados';

  @override
  String get galleryTitle => 'Galeria de design';

  @override
  String get galleryItemFridge => 'Geladeira';

  @override
  String get galleryItemWasher => 'Máquina de lavar';

  @override
  String get galleryItemMicrowave => 'Micro-ondas';

  @override
  String get galleryItemFan => 'Ventilador de coluna';

  @override
  String get galleryRoom => 'Cozinha';

  @override
  String get galleryPaywallTitle => 'Limite de 25 itens';

  @override
  String get galleryPaywallBody =>
      'Assine o Premium para adicionar quantos quiser.';

  @override
  String get galleryButtonSave => 'Salvar';

  @override
  String get galleryButtonTonal => 'Tonal';

  @override
  String get galleryButtonCancel => 'Cancelar';

  @override
  String get galleryButtonText => 'Texto';

  @override
  String get galleryEmptyTitle => 'Nenhum item ainda';

  @override
  String get galleryEmptyBody =>
      'Adicione seu primeiro item para acompanhar a garantia.';

  @override
  String get galleryEmptyAction => 'Adicionar item';

  @override
  String get settingsSupportSection => 'Suporte';

  @override
  String get feedbackTitle => 'Enviar feedback';

  @override
  String get feedbackSubtitle =>
      'Envie um e-mail com os dados do seu dispositivo';

  @override
  String get feedbackPreviewTitle => 'Prévia do seu e-mail';

  @override
  String get feedbackPreviewNote =>
      'Seu e-mail incluirá apenas estas informações. Seus itens nunca são incluídos.';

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
    return 'Versão do app: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'Idioma: $value';
  }

  @override
  String get feedbackSend => 'Enviar';

  @override
  String get feedbackSubject => 'Feedback do Smart Warranty';

  @override
  String feedbackNoMail(String email) {
    return 'Nenhum app de e-mail encontrado. Endereço copiado: $email';
  }

  @override
  String get rateTitle => 'Avaliar o app';

  @override
  String get shareTitle => 'Indicar a um amigo';

  @override
  String shareText(String url) {
    return 'Guardo minhas garantias no Smart Warranty. É privado e funciona offline: $url';
  }

  @override
  String get settingsLegalSection => 'Legal';

  @override
  String get privacyPolicyTitle => 'Política de privacidade';

  @override
  String get termsTitle => 'Termos de serviço';

  @override
  String get licensesTitle => 'Licenças de código aberto';

  @override
  String get settingsDangerSection => 'Zona de perigo';

  @override
  String get wipeTitle => 'Excluir todos os dados';

  @override
  String get wipeSubtitle =>
      'Apague todos os itens, arquivos e configurações deste dispositivo';

  @override
  String get wipeDialogTitle => 'Excluir todos os dados?';

  @override
  String get wipeDialogBody =>
      'Todos os itens, fotos, documentos, lembretes e configurações deste dispositivo serão apagados e não poderão ser recuperados. Os arquivos de backup (.swbackup) e CSV que você já exportou permanecem onde foram salvos. Seu plano Premium pertence à sua conta do Google Play e não é afetado.';

  @override
  String get wipeConfirmWord => 'EXCLUIR';

  @override
  String wipeTypePrompt(String word) {
    return 'Digite $word para confirmar';
  }

  @override
  String get wipeConfirmButton => 'Excluir tudo';

  @override
  String get wipeRunning => 'Excluindo…';

  @override
  String get wipeFailed => 'Não foi possível apagar tudo. Tente novamente.';

  @override
  String get wipeRetry => 'Tentar novamente';

  @override
  String get actionRetry => 'Tentar novamente';

  @override
  String get actionGoBack => 'Voltar';

  @override
  String get unreadableTitle => 'Chave de criptografia perdida';

  @override
  String get unreadableBody =>
      'Números de série, números de nota fiscal, observações e anexos não podem mais ser lidos. Todo o resto pode ser mantido.';

  @override
  String get unreadableAction => 'Redefinir chave';

  @override
  String get keyResetDialogTitle => 'Redefinir a chave de criptografia?';

  @override
  String get keyResetDialogLost =>
      'Serão removidos: números de série, números de nota fiscal, observações, anexos e rascunhos.';

  @override
  String get keyResetDialogKept =>
      'Serão mantidos: nomes, marcas, modelos, datas de compra, preços, datas de garantia, lembretes, categorias e cômodos.';

  @override
  String get keyResetFailed =>
      'Não foi possível redefinir a chave. Tente novamente.';

  @override
  String get keyResetBannerTitle => 'A chave de criptografia foi redefinida';

  @override
  String get keyResetBannerBody =>
      'Se você tiver um backup, restaure-o para recuperar números de série, observações e anexos.';

  @override
  String restoreDoneRepaired(int count) {
    return '$count itens recuperaram números de série, observações e arquivos';
  }

  @override
  String get dbUnavailableTitle => 'Não foi possível abrir seus dados';

  @override
  String get dbUnavailableBody =>
      'Seus dados ainda estão neste telefone, mas o app não conseguiu abri-los. Reinicie o app para tentar novamente.';

  @override
  String get dbUnavailableAction => 'Reiniciar o app';

  @override
  String get keystoreStuckBody =>
      'O app ainda não consegue ler a chave de criptografia. Reinicie o telefone e tente novamente. Se não resolver, você pode redefinir a chave: números de série, observações e anexos serão removidos, e todo o resto será mantido.';

  @override
  String get dbMigrationFailedBody =>
      'Esta atualização não conseguiu abrir seus dados. Seus dados continuam seguros neste telefone. Atualize o app novamente quando houver uma correção.';

  @override
  String dbCorruptBody(String date) {
    return 'Seu arquivo de dados está danificado. Uma cópia de $date, feita antes da última atualização, ainda está neste telefone.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Restaurar cópia anterior';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'Restaurar a cópia de $date?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'Itens e arquivos adicionados depois de $date serão perdidos. O app será reiniciado em seguida.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Restaurar e reiniciar';

  @override
  String get dbCorruptNoCopyBody =>
      'Seu arquivo de dados está danificado e não pode ser aberto. Ele continua neste telefone. Se você tiver um arquivo de backup, pode restaurar a partir dele.';

  @override
  String get dbBackupRestoreAction => 'Restaurar de um backup';

  @override
  String get dbBackupRestoreTitle => 'Restaurar de um backup?';

  @override
  String get dbBackupRestoreBody =>
      'Os dados danificados são guardados à parte, não excluídos. O app reinicia com dados vazios e abre Restaurar, que recupera apenas o que o backup contém. Tenha em mãos o arquivo .swbackup e a senha dele. Configurações como idioma, aparência e bloqueio do app precisarão ser definidas de novo. Se você sair de Restaurar, começa com dados vazios.';

  @override
  String get dbBackupRestoreConfirm => 'Continuar e reiniciar';

  @override
  String get settingsLanguageTitle => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Padrão do sistema';

  @override
  String get supportTitle => 'Suporte da marca';

  @override
  String get supportCall => 'Ligar para a garantia';

  @override
  String supportCallNumber(String phone) {
    return 'Ligar para $phone';
  }

  @override
  String get supportWebsite => 'Site';

  @override
  String get supportEmailAction => 'Enviar e-mail';

  @override
  String supportVerifiedOn(String date) {
    return 'Verificado em $date';
  }

  @override
  String supportSource(String date) {
    return 'Diretório de suporte do Smart Warranty, atualizado em $date';
  }

  @override
  String get supportStale =>
      'Não foi possível obter uma versão mais recente. Mostrando os dados salvos.';

  @override
  String get supportNeedsBrand => 'Este item ainda não tem marca.';

  @override
  String supportNoBrand(String brand) {
    return 'Ainda não há dados de suporte para $brand.';
  }

  @override
  String get supportNotPublished =>
      'Ainda não há diretório de suporte para este país.';

  @override
  String get supportOffline =>
      'Não foi possível carregar o diretório de suporte. Verifique a conexão e tente novamente.';

  @override
  String get supportCountry => 'País';

  @override
  String get supportCountryNeeded =>
      'Escolha seu país para ver o suporte da marca.';

  @override
  String supportCountryChange(String country) {
    return '$country · Alterar';
  }

  @override
  String get supportEditBrand => 'Editar marca';

  @override
  String get supportCountrySearch => 'Buscar país';

  @override
  String get supportChooseCountry => 'Escolher país';

  @override
  String get restoreStepFile => 'Arquivo';

  @override
  String get restoreStepReview => 'Revisão';

  @override
  String get restorePreviewNew => 'Itens novos';

  @override
  String get restorePreviewExisting => 'Já existentes';

  @override
  String get restorePreviewMissing => 'Arquivos ausentes ou danificados';

  @override
  String get restorePreviewKept => 'Mantidos como estão';

  @override
  String get restorePreviewUpdated =>
      'Atualizados se o backup for mais recente';

  @override
  String get csvResultToAdd => 'A adicionar';

  @override
  String get csvDiscardTitle => 'Descartar os dados não salvos?';

  @override
  String get csvResultAdded => 'Adicionados';

  @override
  String get csvResultDuplicates => 'Duplicados';

  @override
  String get csvResultErrors => 'Erros';

  @override
  String get csvExporting => 'Exportando…';

  @override
  String get paywallLoading => 'Carregando planos…';

  @override
  String get lockTimeoutNeedsLock =>
      'Ative o bloqueio do app para definir esse tempo';

  @override
  String get reportsEmptyTitle => 'Ainda sem dados para relatórios';

  @override
  String get reportsEmptyBody =>
      'Adicione itens e seus preços para ver o valor total e quando as garantias terminam.';

  @override
  String get csvPickHint =>
      'A coluna do nome é obrigatória. Você verá uma prévia antes de salvar.';

  @override
  String get wizardStepBasic => 'Básico';

  @override
  String get wizardNext => 'Avançar';

  @override
  String get wizardBasicHint => 'O nome e a garantia bastam para guardar.';

  @override
  String get wizardAttachHint =>
      'Uma foto do recibo facilita acionar a garantia.';

  @override
  String get wizardOptionalHint => 'Opcional. Pode preencher mais tarde.';

  @override
  String get detailSectionEmpty => 'Ainda sem informações';

  @override
  String get detailSectionAdd => 'Adicionar';

  @override
  String get codeOpenExisting => 'Abrir item existente';

  @override
  String get codeKeepCode => 'Usar este código mesmo assim';

  @override
  String get noWarrantyTitle => 'Ainda sem prazo de garantia';

  @override
  String get noWarrantyBody => 'O app não enviará lembretes sobre este item.';

  @override
  String get noWarrantySave => 'Salvar mesmo assim';

  @override
  String get fieldResponsible => 'Responsável';

  @override
  String get noResponsible => 'Sem responsável';

  @override
  String get householdTitle => 'Membros da casa';

  @override
  String get householdLocalNote =>
      'Salvo apenas neste telefone, sem sincronização.';

  @override
  String get householdEmpty => 'Nenhum membro ainda';

  @override
  String get householdEmptyBody =>
      'Adicione as pessoas da casa para indicar quem cuida de cada item.';

  @override
  String get householdAdd => 'Adicionar membro';

  @override
  String get newMemberTitle => 'Novo membro';

  @override
  String get editMemberTitle => 'Editar membro';

  @override
  String get memberRoleLabel => 'Função (opcional)';

  @override
  String get errRoleTooLong => 'A função deve ter no máximo 40 caracteres';

  @override
  String get csvRowMemberTooLong => 'O nome do responsável é muito longo';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens ficarão sem responsável.',
      one: '1 item ficará sem responsável.',
      zero: 'Nenhum item é afetado.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Adicionar garantia estendida';

  @override
  String get coverageAddReturn => 'Adicionar prazo de devolução';

  @override
  String get coverageKindExtended => 'Garantia estendida';

  @override
  String get coverageKindReturn => 'Prazo de devolução';

  @override
  String get coverageNameLabel => 'Nome (opcional)';

  @override
  String get coverageStartLabel => 'Data de início';

  @override
  String get coverageEndLabel => 'Data de término';

  @override
  String get coverageReturnEndLabel => 'Devolver até';

  @override
  String get coverageProviderLabel => 'Fornecedor (opcional)';

  @override
  String get coverageCostLabel => 'Custo (opcional)';

  @override
  String coverageDaysChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String coverageMonthsChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses',
      one: '1 mês',
    );
    return '$_temp0';
  }

  @override
  String coverageUntil(String date) {
    return 'Até $date';
  }

  @override
  String get coverageStateActive => 'Ativa';

  @override
  String get coverageStateEnded => 'Encerrada';

  @override
  String get coverageStateUpcoming => 'Ainda não começou';

  @override
  String get errCoverageEndRequired => 'Escolha uma data de término';

  @override
  String get errCoverageEndBeforeStart =>
      'A data de término é anterior à de início';

  @override
  String errTooManyCoverages(int max) {
    return 'Máximo de $max coberturas por item';
  }

  @override
  String get errReturnWindowDuplicate =>
      'Este item já tem um prazo de devolução';

  @override
  String get detailSectionCoverage => 'Outras coberturas';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Faltam $days dias para devolver',
      one: 'Falta 1 dia para devolver',
      zero: 'Último dia para devolver',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item pode ser devolvido até $date.';
  }

  @override
  String get notifHiddenReturnBody =>
      'Um prazo de devolução vence em breve. Abra o app para ver.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'Arquivos compartilhados';

  @override
  String sharedCount(int count) {
    return 'Arquivos: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'Arquivos ignorados: $count.';
  }

  @override
  String get sharedLimits => 'Até 10 imagens ou PDFs por envio, 25 MB cada.';

  @override
  String get sharedCreate => 'Criar um novo item';

  @override
  String get sharedAttach => 'Anexar a um item existente';

  @override
  String get sharedPickItem => 'Escolher um item';

  @override
  String get sharedAttachAction => 'Anexar';

  @override
  String get sharedWaiting =>
      'Há arquivos compartilhados aguardando. Eles aparecerão quando você terminar aqui.';

  @override
  String sharedAttached(String name, int count) {
    return 'Arquivos anexados a $name: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'Arquivos anexados: $saved de $total';
  }

  @override
  String get sweepTitle => 'Adicionar cômodo por cômodo';

  @override
  String get sweepHint => 'Ande pela casa e fotografe um item após o outro';

  @override
  String get sweepPickRoom => 'Em qual cômodo você está?';

  @override
  String get sweepNext => 'Próximo item';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens adicionados',
      one: '1 item adicionado',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count itens ainda não têm garantia. Adicione-a para receber um lembrete antes do vencimento.',
      one: '1 item ainda não tem garantia. Adicione-a para receber um lembrete antes do vencimento.',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'Ir para o Início';

  @override
  String get sweepAnotherRoom => 'Adicionar outro cômodo';

  @override
  String get sameReceiptTitle => 'Adicionar item deste recibo';

  @override
  String sameReceiptPriceOf(String name) {
    return 'Preço de $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'Este pode ser o total do recibo. Altere para o preço apenas deste item.';

  @override
  String get scanLabelAction => 'Ler etiqueta do aparelho';

  @override
  String get readAgainAction => 'Ler novamente';

  @override
  String get readSheetTitle => 'Dados encontrados';

  @override
  String get readCheckHint =>
      'Compare cada código com o original: 0 e O, 1 e I são fáceis de confundir.';

  @override
  String readCurrentValue(String value) {
    return 'Salvo: $value';
  }

  @override
  String get readReceiptTotal => 'Total do recibo';

  @override
  String get readApply => 'Aplicar';

  @override
  String get readNothing =>
      'Não foi possível ler nenhum dado. Uma foto nítida e de perto funciona melhor.';

  @override
  String get readNothingNew => 'Nada de novo: estes dados já estão salvos.';

  @override
  String get missingLabel => 'Faltando';

  @override
  String get missingWarranty => 'Sem garantia';

  @override
  String get missingReceipt => 'Sem recibo';

  @override
  String get missingPhoto => 'Sem foto';

  @override
  String get missingSerial => 'Sem número de série';

  @override
  String healthScore(int percent) {
    return 'Dados $percent% completos';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens sem garantia',
      one: '1 item sem garantia',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens sem recibo',
      one: '1 item sem recibo',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens sem foto',
      one: '1 item sem foto',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'Seu resumo mensal';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count garantias vencem nos próximos $days dias',
      one: '1 garantia vence nos próximos $days dias',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens com dados incompletos',
      one: '1 item com dados incompletos',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => 'Mais de 30 dias sem backup';

  @override
  String get setDigest => 'Resumo mensal';

  @override
  String get setDigestHint =>
      'No dia 1; não é enviado se não houver nada a informar';

  @override
  String get checkupTitle => 'Verificar antes do fim da garantia';

  @override
  String get checkupOk => 'Tudo certo';

  @override
  String get checkupProblem => 'Problema';

  @override
  String get checkupAllGood => 'Tudo em ordem';

  @override
  String get checkupHint => 'Responda a todos os itens para concluir.';

  @override
  String get checkupClaim => 'Acionar a garantia';

  @override
  String get checkupContactSeller =>
      'Fale com a loja onde você comprou e leve os documentos de compra que ainda tiver.';

  @override
  String get checkupDisclaimer =>
      'São sugestões para a sua própria verificação. Não substituem um técnico nem os termos de garantia do fabricante. Não abra o aparelho.';

  @override
  String get checkupAllGoodSnack => 'Parece estar tudo em ordem';

  @override
  String get notifActionCheck => 'Verificar';

  @override
  String get checkScreen => 'A tela não tem pixels mortos, linhas nem manchas';

  @override
  String get checkTvSpeakers => 'Os alto-falantes estão nítidos, sem chiado';

  @override
  String get checkTvPorts => 'As portas HDMI e USB detectam dispositivos';

  @override
  String get checkTvWifi => 'O Wi-Fi permanece conectado';

  @override
  String get checkTvRemote => 'O controle remoto e os botões funcionam';

  @override
  String get checkTouch => 'O toque responde em todos os cantos';

  @override
  String get checkBattery => 'A bateria não descarrega rápido nem está inchada';

  @override
  String get checkCharging => 'O carregamento é estável';

  @override
  String get checkSoundAndCamera =>
      'O alto-falante, o microfone e a câmera funcionam';

  @override
  String get checkKeyboard => 'O teclado e o touchpad funcionam';

  @override
  String get checkLaptopPorts => 'O carregamento e todas as portas funcionam';

  @override
  String get checkLaptopHeat =>
      'A ventoinha é silenciosa e não há superaquecimento';

  @override
  String get checkCooling => 'Resfria rápido e por igual';

  @override
  String get checkDripping => 'A unidade interna não pinga água';

  @override
  String get checkNoise => 'Não há ruído nem vibração incomuns';

  @override
  String get checkSmell => 'Não há cheiro incomum';

  @override
  String get checkAcRemote => 'O controle remoto e todos os modos funcionam';

  @override
  String get checkWashCycle => 'Lava, enxágua e centrifuga até o fim';

  @override
  String get checkWaterLeak => 'Não há vazamento de água';

  @override
  String get checkDoorSeal => 'A porta e a vedação fecham bem';

  @override
  String get checkControls => 'Os botões e o painel de controle funcionam';

  @override
  String get checkFridgeCold =>
      'A geladeira e o freezer estão frios o suficiente';

  @override
  String get checkFrost => 'Não há acúmulo incomum de água ou gelo';

  @override
  String get checkLightAndPanel => 'A luz e o painel de controle funcionam';

  @override
  String get checkLikeNew => 'Funciona tão bem quanto quando era novo';

  @override
  String get checkDamage => 'Nada está rachado, solto ou deformado';

  @override
  String get checkMovingParts => 'Botões, travas e partes móveis funcionam';

  @override
  String get checkUnusualSigns => 'Não há ruído, cheiro nem calor incomuns';

  @override
  String get checkAccessories =>
      'Os acessórios que vieram junto ainda funcionam';

  @override
  String get claimTitle => 'Algo quebrou?';

  @override
  String claimRow(String status) {
    return 'Pedido de garantia: $status';
  }

  @override
  String get claimStatusDraft => 'Não enviado';

  @override
  String get claimStatusSubmitted => 'Enviado';

  @override
  String get claimStatusResolved => 'Concluído';

  @override
  String get claimStatusRejected => 'Recusado';

  @override
  String get claimCoverTitle => 'Ainda está na garantia?';

  @override
  String get claimCoverOwn => 'Coberto pela própria garantia';

  @override
  String claimReturnOpen(String date) {
    return 'Ainda pode ser devolvido até $date';
  }

  @override
  String get claimPapersTitle => 'Documentos';

  @override
  String get claimPaperHave => 'Disponível';

  @override
  String get claimPaperMissing => 'Faltando';

  @override
  String get claimContactTitle => 'Contato';

  @override
  String claimContactSeller(String retailer) {
    return 'Comprado em $retailer';
  }

  @override
  String get claimFaultTitle => 'O que está errado';

  @override
  String get claimFaultHint => 'Descreva o defeito e quando ele acontece';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Fotos do defeito ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Adicionar uma foto';

  @override
  String get kindFaultPhoto => 'Foto do defeito';

  @override
  String get claimRecordTitle => 'Registrar o pedido';

  @override
  String get claimFieldStatus => 'Status';

  @override
  String get claimFieldDate => 'Data de envio';

  @override
  String get claimFieldReference => 'Número do protocolo';

  @override
  String get claimFollowUp => 'Lembrar-me de acompanhar';

  @override
  String get claimFollowUpDate => 'Data do lembrete';

  @override
  String get claimFollowUpTitle => 'Acompanhar o pedido de garantia';

  @override
  String get claimMarkSent => 'Marcar como enviado';

  @override
  String get claimSaved => 'Salvo';

  @override
  String get claimClosedSnack => 'Pedido encerrado';

  @override
  String get claimDelete => 'Excluir pedido';

  @override
  String get claimDeleteConfirm => 'Excluir este pedido e as fotos do defeito?';

  @override
  String claimCheckFailed(String text) {
    return 'Com problema: $text';
  }

  @override
  String get claimPackTitle => 'Dossiê do pedido de garantia';

  @override
  String get claimPackAction => 'Exportar dossiê';

  @override
  String get claimPackMainWarranty => 'Garantia principal';

  @override
  String get claimPackWarning =>
      'Este arquivo contém o número de série, o recibo e as fotos do defeito. Compartilhe apenas com o fabricante ou a loja.';

  @override
  String get claimPackSave => 'Salvar no dispositivo';

  @override
  String get claimLookup => 'Consultar a garantia no site do fabricante';

  @override
  String get claimLookupHint => 'Seu número de série é copiado para você';

  @override
  String get serviceTitle => 'Histórico de serviço';

  @override
  String serviceRow(int count) {
    return 'Histórico de serviço ($count)';
  }

  @override
  String get serviceEmptyTitle => 'Ainda não há reparos';

  @override
  String get serviceEmptyBody =>
      'Registre um reparo para guardar a data, o custo e a nota junto com este item.';

  @override
  String get repairTitle => 'Reparo';

  @override
  String get repairAdd => 'Adicionar um reparo';

  @override
  String get repairFieldDate => 'Data do reparo';

  @override
  String get repairFieldDescription => 'O que foi feito';

  @override
  String get repairDescriptionHint =>
      'Por exemplo: placa de alimentação trocada';

  @override
  String get repairErrDescription => 'Descreva o que foi feito';

  @override
  String get repairMoreDetails => 'Adicionar detalhes';

  @override
  String get repairFieldProvider => 'Reparado por';

  @override
  String get repairFieldCost => 'Custo';

  @override
  String get repairFieldWarrantyEnd => 'Garantia do reparo até';

  @override
  String get repairErrWarrantyEnd =>
      'Deve ser igual ou posterior à data do reparo';

  @override
  String repairWarrantyUntil(String date) {
    return 'Garantia do reparo até $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count de $max';
  }

  @override
  String get repairAddBill => 'Adicionar uma nota';

  @override
  String get repairSaved => 'Reparo salvo';

  @override
  String get repairDelete => 'Excluir reparo';

  @override
  String get repairDeleteConfirm => 'Excluir este reparo e suas notas?';

  @override
  String get claimRecordRepairTitle => 'Registrar o reparo?';

  @override
  String get claimRecordRepairBody =>
      'Guarde a data, o custo e a nota deste reparo junto com o item.';

  @override
  String get claimRecordRepairSkip => 'Agora não';

  @override
  String get notifRepairTitle => 'A garantia do reparo termina em breve';

  @override
  String get notifRepairTitleToday => 'A garantia do reparo termina hoje';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: o reparo está coberto até $date.';
  }

  @override
  String get repairRemindPro => 'Receba lembretes com o Premium';

  @override
  String get benefitMaintenance => 'Planos de manutenção ilimitados';

  @override
  String get maintTitle => 'Manutenção';

  @override
  String maintRow(int count) {
    return 'Manutenção ($count)';
  }

  @override
  String get maintSuggestRow => 'Ver o que este item precisa regularmente';

  @override
  String get maintSuggestHint => 'Sugestões – você pode alterar';

  @override
  String get maintAdd => 'Adicionar';

  @override
  String get maintAddOwn => 'Adicionar outra tarefa';

  @override
  String maintAdded(String title) {
    return '$title: adicionado';
  }

  @override
  String get maintEmptyTitle => 'Nenhuma manutenção planejada';

  @override
  String get maintEmptyBody =>
      'Adicione uma tarefa que se repete, como uma limpeza ou verificação.';

  @override
  String get maintRecordDate => 'Data em que foi feito';

  @override
  String get maintRecordPlace => 'Feito por';

  @override
  String get maintRecordDelete => 'Excluir registro de manutenção';

  @override
  String get maintRecordDeleteConfirm =>
      'Excluir este registro de manutenção? O plano será mantido.';

  @override
  String get taskAcFilter => 'Limpar o filtro de ar';

  @override
  String get taskAcService => 'Revisão completa do ar-condicionado';

  @override
  String get taskWaterFilter => 'Trocar o filtro de água';

  @override
  String get taskWaterTank => 'Limpar o reservatório de água';

  @override
  String get taskWasherDrum => 'Limpar o tambor';

  @override
  String get taskWasherFilter => 'Limpar o filtro de drenagem';

  @override
  String get taskFridgeSeal => 'Limpar a borracha da porta';

  @override
  String get taskFridgeCoil => 'Limpar o condensador';

  @override
  String get taskTyres => 'Verificar os pneus';

  @override
  String get taskVehicleService => 'Revisão periódica do veículo';

  @override
  String get taskLaptopVents => 'Limpar as saídas de ventilação';

  @override
  String get calendarAdd => 'Adicionar ao calendário';

  @override
  String calendarEventTitle(String item) {
    return '$item: fim da garantia';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => 'O backup automático não está funcionando';

  @override
  String get notifAutoBackupBodyAction =>
      'Abra o app para escolher a pasta de backup de novo ou digitar a senha do backup.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'Nenhum backup pôde ser salvo há 3 dias. Abra o app para verificar a pasta de backup.';

  @override
  String get benefitAutoBackup =>
      'Backups automáticos, com várias versões guardadas';

  @override
  String get autoBackupTitle => 'Backup automático';

  @override
  String get autoBackupRowOff =>
      'Salva backups sozinho em uma pasta que você escolhe';

  @override
  String get autoBackupRowPaused => 'Em pausa';

  @override
  String get autoBackupRowNotWorking => 'Não está funcionando';

  @override
  String get autoBackupIntro =>
      'O Smart Warranty salva um backup criptografado em uma pasta que você escolhe, todo dia ou toda semana, quando seus dados mudaram. Ninguém consegue abrir os arquivos sem a sua senha.';

  @override
  String get autoBackupPausedTitle =>
      'Em pausa depois que a chave de criptografia foi redefinida';

  @override
  String get autoBackupPausedBody =>
      'Os backups que já estão na pasta ainda guardam suas fotos e recibos. Restaure um deles antes, se precisar: os backups novos vão substituindo os antigos.';

  @override
  String get autoBackupResume => 'Continuar os backups';

  @override
  String get autoBackupNoPremiumTitle => 'Em pausa porque o Premium terminou';

  @override
  String get autoBackupNoPremiumBody =>
      'Sua pasta, sua senha e os backups salvos continuam guardados. Os backups automáticos voltam quando você renovar o Premium.';

  @override
  String get autoBackupFolderLostTitle =>
      'Não foi possível acessar a pasta de backup';

  @override
  String get autoBackupFolderLostBody =>
      'O app não tem mais acesso à pasta, ou a pasta foi removida. Escolha uma pasta de novo. Sua senha continua a mesma.';

  @override
  String get autoBackupKeyLostTitle => 'Defina de novo a senha do backup';

  @override
  String get autoBackupKeyLostBody =>
      'Este celular não guarda mais a chave dos seus backups automáticos. Defina a senha de novo para continuar.';

  @override
  String get autoBackupFailingBody =>
      'Há vários dias nenhum backup pôde ser salvo. Verifique se a pasta ainda existe e tem espaço livre e depois faça o backup agora.';

  @override
  String get autoBackupRetrying =>
      'O último backup não pôde ser salvo. O app vai tentar de novo sozinho.';

  @override
  String get autoBackupOnDeviceTitle => 'Os backups estão neste mesmo celular';

  @override
  String get autoBackupOnDeviceBody =>
      'Se o celular for perdido ou quebrar, eles se perdem junto. Escolha uma pasta em um cartão de memória, ou uma que outro app sincronize com a nuvem, ou salve de vez em quando um backup em outro lugar.';

  @override
  String autoBackupVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count backups na pasta',
      one: '1 backup na pasta',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupNow => 'Fazer backup agora';

  @override
  String get autoBackupRunning => 'Fazendo backup…';

  @override
  String get autoBackupSaved => 'Backup salvo';

  @override
  String get autoBackupUpToDate => 'Já está atualizado';

  @override
  String get autoBackupBusy =>
      'Outro backup ou restauração está em andamento. Tente de novo daqui a pouco.';

  @override
  String get autoBackupFailed => 'Não foi possível salvar o backup';

  @override
  String get autoBackupOptions => 'Agenda e conteúdo';

  @override
  String get autoBackupFrequency => 'Frequência';

  @override
  String get autoBackupDaily => 'Todo dia';

  @override
  String get autoBackupWeekly => 'Toda semana';

  @override
  String get autoBackupKeep => 'Backups a manter';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'Cerca de $size por backup × $count';
  }

  @override
  String get autoBackupFolderSection => 'Pasta e senha';

  @override
  String get autoBackupFolder => 'Pasta';

  @override
  String get autoBackupChangeFolderTitle => 'Trocar de pasta?';

  @override
  String get autoBackupChangeFolderBody =>
      'Os backups da pasta atual continuam lá. O app salva um backup completo na pasta nova.';

  @override
  String get autoBackupChooseFolder => 'Escolher pasta';

  @override
  String get autoBackupCheckPassword => 'Conferir a senha';

  @override
  String get autoBackupCheckRight => 'A senha está certa';

  @override
  String get autoBackupCheckWrong => 'Esta não é a senha do backup';

  @override
  String get autoBackupChangePassword => 'Trocar a senha';

  @override
  String get autoBackupChangePasswordNote =>
      'A senha nova vale para os backups feitos a partir de agora. Os que já estão na pasta continuam abrindo com a senha antiga.';

  @override
  String get autoBackupPasswordChanged => 'Senha alterada';

  @override
  String get autoBackupOffTitle => 'Desativar o backup automático?';

  @override
  String get autoBackupOffBody =>
      'Os backups salvos continuam na pasta. Para ativar de novo, você vai definir uma senha e escolher uma pasta outra vez.';

  @override
  String get autoBackupOffConfirm => 'Desativar';

  @override
  String get autoBackupFolderHeading => 'Escolha para onde vão os backups';

  @override
  String get autoBackupFolderHintOwn =>
      'Crie ou escolha uma pasta só para isso, por exemplo Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'Para ficar seguro se perder o celular, escolha uma pasta em um cartão de memória, ou uma que outro app sincronize com a nuvem.';

  @override
  String get backupBannerBodyOnDevice =>
      'Os backups automáticos estão salvos neste celular. Salve mais um backup em outro lugar.';

  @override
  String get autoBackupNoticeBody =>
      'Nenhum backup novo é salvo até você dar uma olhada.';

  @override
  String get autoBackupInvite => 'Ativar o backup automático';

  @override
  String get diagnosticsAutoBackupError => 'Erro do backup automático';

  @override
  String get ownershipTitle => 'Custo de propriedade';

  @override
  String get ownershipLocked =>
      'Veja quanto suas coisas realmente custam com o Premium';

  @override
  String get ownershipOpen => 'Ver detalhes';

  @override
  String get ownershipSpent => 'Total gasto';

  @override
  String get ownershipPurchase => 'Compra';

  @override
  String ownershipPerYear(String amount) {
    return '$amount por ano';
  }

  @override
  String get ownershipByYear => 'Gastos por ano';

  @override
  String get ownershipByCategory => 'Gastos por categoria';

  @override
  String get ownershipNoDate => 'Sem data';

  @override
  String ownershipCovered(String percent) {
    return '$percent do valor de compra ainda está na garantia';
  }

  @override
  String get ownershipItems => 'Itens por custo anual';

  @override
  String get ownershipEstimate => 'Valor atual estimado';

  @override
  String get ownershipEstimateNote =>
      'Uma estimativa que reduz o preço por igual ao longo da vida útil da categoria. Não é uma avaliação.';

  @override
  String ownershipUndated(String items) {
    return 'Sem estimativa: $items sem data de compra';
  }

  @override
  String get ownershipLifetimes => 'Vida útil dos itens';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anos',
      one: '1 ano',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'Os reparos já custaram $percent do preço de compra. Compare com o preço de um novo.';
  }

  @override
  String get benefitOwnership =>
      'Custo de propriedade: reparos, manutenção e valor';
}
