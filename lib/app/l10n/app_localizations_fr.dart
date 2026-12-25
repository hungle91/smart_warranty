// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Accueil';

  @override
  String get homeEmpty => 'Aucun article pour le moment';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get categoriesAndRooms => 'Catégories et pièces';

  @override
  String get categoriesTab => 'Catégories';

  @override
  String get roomsTab => 'Pièces';

  @override
  String get unnamedItem => 'Sans nom';

  @override
  String get uncategorized => 'Sans catégorie';

  @override
  String get createNew => 'Créer';

  @override
  String get searchHint => 'Rechercher';

  @override
  String get noResults => 'Aucun résultat';

  @override
  String get actionRename => 'Renommer';

  @override
  String get actionHide => 'Masquer';

  @override
  String get actionUnhide => 'Afficher';

  @override
  String get actionDelete => 'Supprimer';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get actionSave => 'Enregistrer';

  @override
  String get hiddenBadge => 'Masqué';

  @override
  String get newCategoryTitle => 'Nouvelle catégorie';

  @override
  String get newRoomTitle => 'Nouvelle pièce';

  @override
  String get renameTitle => 'Renommer';

  @override
  String get nameLabel => 'Nom';

  @override
  String get errNameRequired => 'Le nom est obligatoire';

  @override
  String get errNameTooLong => 'Le nom doit comporter 40 caractères au maximum';

  @override
  String get errNameDuplicate => 'Ce nom est déjà utilisé';

  @override
  String get errGeneric => 'Une erreur s’est produite. Veuillez réessayer.';

  @override
  String deleteTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles seront déplacés vers Sans catégorie.',
      one: '1 article sera déplacé vers Sans catégorie.',
      zero: 'Aucun article n’est concerné.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'Téléviseur';

  @override
  String get catMobile => 'Téléphone';

  @override
  String get catLaptop => 'Ordinateur';

  @override
  String get catAirConditioner => 'Climatiseur';

  @override
  String get catWashingMachine => 'Lave-linge';

  @override
  String get catRefrigerator => 'Réfrigérateur';

  @override
  String get catWaterPurifier => 'Purificateur d’eau';

  @override
  String get catVehicle => 'Véhicule';

  @override
  String get catElectrical => 'Électricité / onduleur';

  @override
  String get catFurniture => 'Meubles';

  @override
  String get catTools => 'Outils';

  @override
  String get catJewelry => 'Bijoux';

  @override
  String get catOther => 'Autre';

  @override
  String get roomLiving => 'Salon';

  @override
  String get roomBedroom => 'Chambre';

  @override
  String get roomKitchen => 'Cuisine';

  @override
  String get roomBathroom => 'Salle de bain';

  @override
  String get roomOffice => 'Bureau';

  @override
  String get roomGarage => 'Garage';

  @override
  String get roomBalcony => 'Balcon';

  @override
  String get itemFormNewTitle => 'Ajouter un article';

  @override
  String get itemFormEditTitle => 'Modifier l’article';

  @override
  String get closeTooltip => 'Fermer';

  @override
  String get fieldName => 'Nom de l’article';

  @override
  String get requiredMark => 'obligatoire';

  @override
  String get fieldCategory => 'Catégorie';

  @override
  String get fieldRoom => 'Pièce';

  @override
  String get sectionPurchase => 'Achat';

  @override
  String get fieldPurchaseDate => 'Date d’achat';

  @override
  String get fieldPrice => 'Prix';

  @override
  String get fieldCurrency => 'Devise';

  @override
  String get fieldRetailer => 'Vendeur';

  @override
  String get sectionWarranty => 'Garantie';

  @override
  String get modeMonths => 'Mois';

  @override
  String get modeUntil => 'Date d’expiration';

  @override
  String get fieldMonths => 'Mois';

  @override
  String get monthsSuffix => 'mois';

  @override
  String get fieldExpiryDate => 'La garantie expire le';

  @override
  String warrantyExpires(String date) {
    return 'Expire le : $date';
  }

  @override
  String get sectionProduct => 'Détails du produit';

  @override
  String get fieldBrand => 'Marque';

  @override
  String get fieldModel => 'Modèle';

  @override
  String get fieldSerial => 'Numéro de série';

  @override
  String get fieldBarcode => 'Code-barres';

  @override
  String get fieldInvoiceNo => 'Numéro de facture';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get clearDate => 'Effacer la date';

  @override
  String get errItemNameTooLong =>
      'Le nom doit comporter 160 caractères au maximum';

  @override
  String get errPurchaseInFuture =>
      'La date d’achat ne peut pas être dans le futur';

  @override
  String get errNeedPurchaseDate =>
      'La date d’achat est nécessaire pour calculer l’expiration';

  @override
  String get errEndBeforePurchase =>
      'L’expiration ne peut pas précéder la date d’achat';

  @override
  String get errPriceNegative => 'Le prix ne peut pas être négatif';

  @override
  String get errPriceInvalid => 'Saisissez un montant valide';

  @override
  String get errMonthsRange => 'Saisissez de 0 à 600 mois';

  @override
  String errFieldTooLong(int max) {
    return 'Trop long ($max caractères maximum)';
  }

  @override
  String get discardTitle => 'Abandonner les modifications ?';

  @override
  String get discardKeepEditing => 'Continuer la modification';

  @override
  String get discardConfirm => 'Abandonner';

  @override
  String get draftFoundTitle => 'Vous avez un brouillon non enregistré';

  @override
  String get draftRestore => 'Restaurer';

  @override
  String get saveErrNotFound => 'Cet article n’existe plus.';

  @override
  String get saveErrStale =>
      'Cet article a été modifié ailleurs. Revenez en arrière et rouvrez-le.';

  @override
  String get saveErrCrypto =>
      'Impossible de protéger ou de lire les données chiffrées.';

  @override
  String get saveErrStorage => 'Espace de stockage insuffisant.';

  @override
  String get loadErrCrypto =>
      'Impossible de lire les données chiffrées. Restaurez une sauvegarde.';

  @override
  String get loadErrNotFound => 'Article introuvable.';

  @override
  String get navReminders => 'Rappels';

  @override
  String get navReports => 'Rapports';

  @override
  String get emptyHomeTitle => 'Commencez par votre article le plus cher';

  @override
  String get emptyHomeBody =>
      'Ajoutez votre premier article : Smart Warranty suivra sa garantie et vous préviendra avant son expiration.';

  @override
  String get emptyHomeAction => 'Ajouter un article';

  @override
  String get homeGreetingMorning => 'Bonjour';

  @override
  String get homeGreetingNoon => 'Bon midi';

  @override
  String get homeGreetingAfternoon => 'Bon après-midi';

  @override
  String get homeGreetingEvening => 'Bonsoir';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'Ajouter un article';

  @override
  String get quickAddScanReceipt => 'Scanner un reçu';

  @override
  String get quickAddScanReceiptHint => 'Renseigne le nom, la date et le prix';

  @override
  String get quickAddManual => 'Saisir manuellement';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scans gratuits restants ce mois-ci',
      one: '1 scan gratuit restant ce mois-ci',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'Plus de scan gratuit ce mois-ci';

  @override
  String quickAddOcrBadge(int count) {
    return 'Encore $count';
  }

  @override
  String get quickAddManualHint => 'Saisissez juste le nom';

  @override
  String get quickAddPickPhoto => 'Photo';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr =>
      'Le fichier sera joint, sans lecture automatique';

  @override
  String get receiptTip =>
      'Posez le reçu sur une surface sombre, avec un bon éclairage';

  @override
  String get cameraPrimerBody =>
      'Autoriser l’accès à l’appareil photo pour photographier le reçu ? La photo reste sur votre appareil.';

  @override
  String get cameraDeniedBody =>
      'L’accès à l’appareil photo n’a pas été accordé. Vous pouvez toujours choisir une photo existante.';

  @override
  String get cameraBlockedBody =>
      'L’accès à l’appareil photo est désactivé. Activez-le dans les réglages du système ou choisissez une photo existante.';

  @override
  String get cameraAllow => 'Autoriser';

  @override
  String get cameraChoosePhoto => 'Choisir une photo';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get actionClose => 'Fermer';

  @override
  String get fabAddItem => 'Ajouter un article';

  @override
  String itemDeleted(String name) {
    return '$name supprimé';
  }

  @override
  String get actionUndo => 'Annuler';

  @override
  String get actionRestore => 'Restaurer';

  @override
  String get recentlyDeletedTitle => 'Supprimés récemment';

  @override
  String get recentlyDeletedEmpty => 'Rien n’a été supprimé';

  @override
  String get recentlyDeletedNote =>
      'Les articles supprimés sont conservés 30 jours pour que vous puissiez les restaurer.';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours restants',
      one: '1 jour restant',
    );
    return 'Supprimé le $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return '$name restauré';
  }

  @override
  String restoreItemSemantics(String name) {
    return 'Restaurer $name';
  }

  @override
  String get actionEdit => 'Modifier';

  @override
  String menuActionsFor(String name) {
    return 'Actions pour $name';
  }

  @override
  String get menuActions => 'Actions';

  @override
  String get statusActive => 'Sous garantie';

  @override
  String get statusExpiringSoon => 'Expire bientôt';

  @override
  String get statusExpired => 'Garantie expirée';

  @override
  String get statusNone => 'Aucune information de garantie';

  @override
  String get remainingLastDay => 'Dernier jour de garantie aujourd’hui';

  @override
  String get expiredYesterday => 'Expirée hier';

  @override
  String get warrantyNoInfo => 'Aucune information de garantie pour le moment';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: '1 mois',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return '$text restant(s)';
  }

  @override
  String expiredAgo(String text) {
    return 'Expirée il y a $text';
  }

  @override
  String get attachStripLabel => 'Pièces jointes';

  @override
  String get attachAddPhoto => 'Photo';

  @override
  String get attachAddReceipt => 'Reçu';

  @override
  String get attachSheetTitle => 'Ajouter un fichier';

  @override
  String get attachKindHeading => 'Type de fichier';

  @override
  String get kindPhoto => 'Photo';

  @override
  String get kindReceipt => 'Reçu';

  @override
  String get kindWarrantyCard => 'Carte de garantie';

  @override
  String get kindManual => 'Notice';

  @override
  String get kindServiceBill => 'Facture de service';

  @override
  String get kindOther => 'Autre';

  @override
  String get attachSourceCamera => 'Prendre une photo';

  @override
  String get attachSourceGallery => 'Choisir une photo';

  @override
  String get attachSourcePdf => 'Choisir un PDF';

  @override
  String get attachRemove => 'Retirer le fichier';

  @override
  String get attachProcessing => 'Traitement du fichier';

  @override
  String get actionProcessing => 'Traitement en cours';

  @override
  String get attachErrStorageFull =>
      'Le stockage est plein. Libérez de l’espace et réessayez.';

  @override
  String get attachErrTooLarge =>
      'Ce fichier est trop volumineux (25 Mo maximum).';

  @override
  String get attachErrUnsupported =>
      'Seuls les fichiers JPEG, PNG, WebP et PDF sont pris en charge.';

  @override
  String get attachErrCorrupt => 'Ce fichier n’a pas pu être lu.';

  @override
  String get attachErrNotFound => 'Fichier introuvable.';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Article enregistré, mais $count fichiers n’ont pas pu être joints.',
      one: 'Article enregistré, mais 1 fichier n’a pas pu être joint.',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'Dupliquer';

  @override
  String get actionShareInfo => 'Partager les infos';

  @override
  String savedNamed(String name) {
    return '$name enregistré';
  }

  @override
  String get itemDuplicated => 'Article dupliqué';

  @override
  String get openInvoice => 'Ouvrir le reçu';

  @override
  String get addWarrantyInfo => 'Ajouter une garantie';

  @override
  String get detailSectionProduct => 'Produit';

  @override
  String get serialShow => 'Afficher';

  @override
  String get serialHide => 'Masquer';

  @override
  String get serialCopy => 'Copier';

  @override
  String get serialCopied => 'Numéro de série copié';

  @override
  String itemCopyName(String name) {
    return '$name (copie)';
  }

  @override
  String attachGridTitle(int count) {
    return 'Photos et documents ($count)';
  }

  @override
  String get viewerActionShare => 'Partager';

  @override
  String get viewerActionChangeKind => 'Changer le type';

  @override
  String get viewerChangeKindTitle => 'Changer le type de fichier';

  @override
  String get viewerEncryptedNote =>
      'Les fichiers sont chiffrés sur cet appareil. Lors d’un partage, une copie déchiffrée est envoyée.';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'Page $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'Page $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return 'Page $page sur $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'Seules les $count premières pages sont affichées';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, fichier $index sur $total';
  }

  @override
  String get homeSearchHint => 'Rechercher article, marque, série…';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get filterAll => 'Tous';

  @override
  String get sortLabel => 'Trier';

  @override
  String get sortExpiry => 'Expiration proche d’abord';

  @override
  String get sortName => 'Nom';

  @override
  String get sortPurchaseDate => 'Date d’achat';

  @override
  String get sortPrice => 'Prix';

  @override
  String get noMatchesTitle => 'Aucun article trouvé';

  @override
  String get clearFilters => 'Effacer les filtres';

  @override
  String get settingsExpiringTitle => 'Seuil pour « Expire bientôt »';

  @override
  String get settingsExpiringHint =>
      'Les articles dont la garantie se termine dans ce nombre de jours sont considérés comme expirant bientôt.';

  @override
  String get attentionTitle => 'À surveiller';

  @override
  String get overviewSubtitle => 'Toutes vos garanties au même endroit';

  @override
  String get ringCaption => 'sous garantie';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent % des articles datés sous garantie, $inWarranty sur $tracked : $active encore longtemps, $soon bientôt expirées, $expired expirées';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return 'Sous garantie : $inWarranty sur $tracked avec date';
  }

  @override
  String get overviewLegendActive => 'Encore longtemps';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status : $count, touchez pour filtrer';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'Valeur totale des articles achetés';

  @override
  String get reportsAddPrice =>
      'Ajoutez un prix d’achat pour voir la valeur totale';

  @override
  String reportsActive(int count) {
    return '$count sous garantie';
  }

  @override
  String get reportsTimelineTitle =>
      'Garanties qui expirent dans les 12 prochains mois';

  @override
  String reportsTimelinePeak(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return 'Pic : $month, $_temp0';
  }

  @override
  String get reportsTimelineNone =>
      'Aucune garantie n’expire dans les 12 prochains mois';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'Diagramme à barres des expirations de garantie sur les 12 prochains mois. Le tableau ci-dessous liste chaque mois.';

  @override
  String get reportsTableToggle => 'Afficher en tableau';

  @override
  String get reportsTableMonth => 'Mois';

  @override
  String get reportsTableCount => 'Articles expirant';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month : $count articles';
  }

  @override
  String get reportsBreakdownTitle => 'Par pièce';

  @override
  String get benefitBreakdown =>
      'Répartition de la valeur par pièce et catégorie';

  @override
  String get reportsBreakdownByCategory => 'Par catégorie';

  @override
  String get reportsNoRoom => 'Sans pièce';

  @override
  String reportsBreakdownRest(int count) {
    return 'Autres ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return '$items dans d’autres devises non inclus';
  }

  @override
  String get reportsBreakdownLocked =>
      'Voyez la valeur de chaque pièce avec Premium';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name : $amount, $items';
  }

  @override
  String get reportsExportPdf => 'Exporter le rapport PDF pour l’assurance';

  @override
  String get reportPdfTitle => 'Rapport de garantie pour l’assurance';

  @override
  String reportPdfGenerated(String date) {
    return 'Généré le $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'Propriétaire : $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'Articles : $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'Sous garantie : $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'Valeur totale : $amount';
  }

  @override
  String get reportPdfColumnItem => 'Article';

  @override
  String get reportPdfColumnBrandModel => 'Marque / modèle';

  @override
  String get reportPdfColumnSerial => 'N° de série';

  @override
  String get reportPdfColumnPurchased => 'Acheté le';

  @override
  String get reportPdfColumnPrice => 'Prix';

  @override
  String get reportPdfColumnStatus => 'Garantie';

  @override
  String get reportPdfAppendix => 'Annexe : reçus';

  @override
  String reportPdfReceiptOf(String name) {
    return 'Reçu : $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return '$count images n’ont pas pu être incluses dans ce rapport';
  }

  @override
  String get reportPdfFooter => 'Prix tels qu’indiqués par le propriétaire';

  @override
  String reportPdfPage(String page, String total) {
    return 'Page $page / $total';
  }

  @override
  String get reportExportTitle => 'Rapport PDF pour l’assurance';

  @override
  String get reportScopeTitle => 'Contenu à inclure';

  @override
  String get reportScopeStatus => 'Statut';

  @override
  String get reportScopePick => 'Choisir…';

  @override
  String get reportOptPhotos => 'Inclure les photos des articles';

  @override
  String get reportOptReceipts => 'Inclure les reçus en annexe';

  @override
  String get reportOptMask => 'Masquer les numéros de série';

  @override
  String get reportOptMaskHint =>
      'Seuls les 4 derniers caractères sont affichés';

  @override
  String get reportOptOwner => 'Nom du propriétaire (facultatif)';

  @override
  String get reportPreviewTitle => 'Aperçu de la page 1';

  @override
  String get reportPreviewEmpty => 'Aucun article dans cette sélection';

  @override
  String get reportPreviewFailed => 'L’aperçu n’a pas pu être affiché';

  @override
  String get reportExportAction => 'Exporter et partager';

  @override
  String reportGenerating(int done, int total) {
    return 'Création du PDF… $done/$total articles';
  }

  @override
  String get reportFontJapanese => 'japonais';

  @override
  String get reportFontKorean => 'coréen';

  @override
  String get reportFontChineseSimplified => 'chinois simplifié';

  @override
  String get reportFontChineseTraditional => 'chinois traditionnel';

  @override
  String get reportFontNeededTitle => 'Télécharger une police ?';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'Ce rapport a besoin de la police $fonts ($size) pour afficher son texte. Elle est téléchargée une seule fois et conservée sur cet appareil.';
  }

  @override
  String get reportFontDownload => 'Télécharger';

  @override
  String reportFontDownloading(int percent) {
    return 'Téléchargement de la police… $percent %';
  }

  @override
  String get reportFontFailedTitle => 'Police non téléchargée';

  @override
  String get reportFontFailedBody =>
      'Vous pouvez exporter maintenant, mais certains caractères peuvent apparaître sous forme de carrés.';

  @override
  String get reportFontExportAnyway => 'Exporter quand même';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'La police $fonts ($size) sera téléchargée lors de l’export.';
  }

  @override
  String reportSkippedSnack(int count) {
    return '$count images n’ont pas pu être incluses dans le rapport';
  }

  @override
  String get reportExportFailed => 'Le PDF n’a pas pu être créé';

  @override
  String get notifChannelWarranty => 'Rappels de garantie';

  @override
  String get notifChannelMaintenance => 'Entretien';

  @override
  String get notifChannelCustom => 'Rappels personnalisés';

  @override
  String get notifTitleLastDay => 'Dernier jour de garantie aujourd’hui';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Plus que $days jours de garantie',
      one: 'Plus qu’1 jour de garantie',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'La garantie expire bientôt';

  @override
  String notifBodyLastDay(String item) {
    return '$item : vérifiez-le aujourd’hui';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item : vérifiez-le et faites jouer la garantie si nécessaire';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item : la garantie se termine le $date ($days jours restants). Le vérifier avant ?';
  }

  @override
  String notifGroupTitle(int count) {
    return '$count garanties expirent bientôt';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item : aujourd’hui';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item : $days jours restants';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody =>
      'Une garantie expire bientôt. Ouvrez l’application pour la consulter.';

  @override
  String get notifGroupHiddenBody => 'Ouvrez l’application pour consulter.';

  @override
  String get notifActionView => 'Voir';

  @override
  String get notifActionSnoozeSevenDays => 'Reporter de 7 jours';

  @override
  String get notifActionSnoozeToLastDay => 'Reporter au dernier jour';

  @override
  String get notifActionDone => 'Terminé';

  @override
  String get notifActionMute => 'Ne plus me rappeler';

  @override
  String remSegUpcoming(int count) {
    return 'À venir ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'En retard ($count)';
  }

  @override
  String get remSegDone => 'Terminés';

  @override
  String get remGroupToday => 'Aujourd’hui';

  @override
  String get remGroupThisWeek => 'Cette semaine';

  @override
  String get remGroupThisMonth => 'Ce mois-ci';

  @override
  String get remGroupLater => 'Plus tard';

  @override
  String remNextDates(String dates) {
    return 'Rappels suivants : $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'Fin : $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'Prochain rappel : $date, $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'Rappel envoyé : $date, $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'Marqué comme terminé ($milestone)';
  }

  @override
  String get remActionDone => 'Terminé';

  @override
  String get remDoneSnack => 'Marqué comme terminé';

  @override
  String get remSnoozedSevenDays => 'Reporté de 7 jours';

  @override
  String get remSnoozedToLastDay => 'Reporté au dernier jour';

  @override
  String get remEmptyUpcoming => 'Aucun rappel à venir';

  @override
  String get remEmptyUpcomingBody =>
      'Les rappels de garantie et personnalisés s’affichent ici.';

  @override
  String get remEmptyOverdue => 'Aucun rappel en retard';

  @override
  String get remEmptyOverdueBody =>
      'Les rappels en retard non terminés s’affichent ici.';

  @override
  String get remEmptyDone => 'Aucun rappel terminé';

  @override
  String get remEmptyDoneBody =>
      'Les rappels marqués comme faits s’affichent ici.';

  @override
  String remBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rappels nécessitent votre attention',
      one: '1 rappel nécessite votre attention',
    );
    return '$_temp0';
  }

  @override
  String get setRemSection => 'Rappels';

  @override
  String get setRemEnabled => 'Rappels de garantie';

  @override
  String get setRemOffsets => 'Jours de rappel par défaut';

  @override
  String get setRemTime => 'Heure du rappel';

  @override
  String remOffsetsValue(String days) {
    return '$days jours avant';
  }

  @override
  String get remOffsetsSheetHint =>
      'Choisissez quand être prévenu avant la fin de la garantie.';

  @override
  String get remOffsetOnDay => 'Le dernier jour';

  @override
  String get remOffsetsUseDefault => 'Utiliser la valeur par défaut';

  @override
  String get remOffsetsNeedOne => 'Choisissez-en au moins un';

  @override
  String get formRemSection => 'Rappels';

  @override
  String get formRemSwitch => 'Me rappeler cette garantie';

  @override
  String formRemOffsets(String value) {
    return 'Rappeler avant : $value jours';
  }

  @override
  String detailRemRow(int count) {
    return 'Rappels ($count à venir)';
  }

  @override
  String get detailRemOff => 'Rappels de garantie : désactivés';

  @override
  String get remBannerOff => 'Les notifications sont désactivées';

  @override
  String get remBannerEnable => 'Activer';

  @override
  String get primerTitle => 'Soyez prévenu à temps';

  @override
  String get primerBody =>
      'Smart Warranty peut vous envoyer une notification avant la fin d’une garantie. Les rappels restent sur cet appareil.';

  @override
  String get primerBodyReminder =>
      'Smart Warranty peut vous envoyer une notification quand un rappel arrive à échéance. Les rappels restent sur cet appareil.';

  @override
  String get primerAllow => 'Autoriser';

  @override
  String get primerLater => 'Plus tard';

  @override
  String get notifHiddenCustomBody =>
      'Vous avez un rappel. Ouvrez l’application pour le consulter.';

  @override
  String get remAdd => 'Ajouter un rappel';

  @override
  String get remDeletedSnack => 'Rappel supprimé';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'tous les $days jours',
      one: 'tous les jours',
    );
    return 'Se répète $_temp0';
  }

  @override
  String get remFormNewTitle => 'Nouveau rappel';

  @override
  String get remFormEditTitle => 'Modifier le rappel';

  @override
  String get remFieldItem => 'Article';

  @override
  String get remFieldTitle => 'Titre';

  @override
  String get remFieldDate => 'Date';

  @override
  String get remFieldTime => 'Heure';

  @override
  String get remFieldRepeat => 'Répétition';

  @override
  String get remRepeatNone => 'Ne se répète pas';

  @override
  String get remRepeatEveryN => 'Intervalle en jours';

  @override
  String get remRepeatDaysField => 'Jours entre les rappels';

  @override
  String get remErrItem => 'Choisissez un article';

  @override
  String get remNoItemsTitle => 'Ajoutez d’abord un article';

  @override
  String get remNoItemsBody =>
      'Un rappel appartient à un article. Ajoutez-en un, puis créez le rappel.';

  @override
  String get remErrTitle => 'Saisissez un titre';

  @override
  String get remErrTitleLong => 'Utilisez 80 caractères au maximum';

  @override
  String get remErrDate => 'Choisissez une date';

  @override
  String get remErrPast => 'Choisissez aujourd’hui ou une date ultérieure';

  @override
  String get remErrRepeat => 'Utilisez un nombre de 1 à 365';

  @override
  String get scanReviewTitle => 'Vérifier les détails';

  @override
  String get scanDiscardTitle => 'Abandonner les informations numérisées ?';

  @override
  String get scanReading => 'Lecture du reçu…';

  @override
  String scanFoundCount(int count) {
    return '$count informations trouvées';
  }

  @override
  String get scanFromReceipt => 'Depuis le reçu';

  @override
  String get scanTapToEnter => '—  (touchez pour saisir)';

  @override
  String scanReceiptSays(String value) {
    return 'Le reçu indique : $value';
  }

  @override
  String get scanUseValue => 'Utiliser';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'La dernière fois, vous avez saisi $duration pour $name';
  }

  @override
  String get scanNothingRead =>
      'Aucun texte n’a pu être lu sur le reçu. Vous pouvez quand même le saisir à la main : la photo est jointe.';

  @override
  String get scanRetake => 'Reprendre';

  @override
  String get scanMoreDetails => 'Plus de détails';

  @override
  String get scanZoomReceipt => 'Agrandir la photo du reçu';

  @override
  String get quickAddScanCode => 'Scanner un code';

  @override
  String get codeScanTitle => 'Scanner un code';

  @override
  String get codeScanHint =>
      'Pointez l’appareil photo vers un code-barres ou un code QR';

  @override
  String get codeManual => 'Saisir le code manuellement';

  @override
  String get codeManualLabel => 'Code';

  @override
  String get codeFlashTooltip => 'Flash';

  @override
  String get codeCameraError =>
      'La caméra n’a pas pu démarrer. Vous pouvez toujours saisir le code à la main.';

  @override
  String codeMatchTitle(String name) {
    return 'Vous avez déjà enregistré $name';
  }

  @override
  String get codeUseAsSerial => 'Utiliser comme numéro de série ?';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'Le code ressemble à un numéro de série : $serial';
  }

  @override
  String get codeNotSerial => 'Non';

  @override
  String get codePrimerBody =>
      'Autoriser l’accès à l’appareil photo pour scanner des codes ? Rien ne quitte votre appareil.';

  @override
  String get codeDeniedBody =>
      'L’accès à l’appareil photo n’a pas été accordé, les codes ne peuvent donc pas être scannés.';

  @override
  String get codeBlockedBody =>
      'L’accès à l’appareil photo est désactivé. Activez-le dans les réglages du système pour scanner des codes.';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle =>
      'Une protection complète pour vos biens du foyer';

  @override
  String get benefitItems => 'Articles illimités';

  @override
  String get benefitPdf => 'Rapports PDF pour l’assurance';

  @override
  String get benefitBackup => 'Sauvegardes avec photos et reçus';

  @override
  String get benefitAppLock => 'Verrouillage de l’application';

  @override
  String get benefitOcr => 'Scan de reçus illimité';

  @override
  String get benefitAttachments => 'Fichiers illimités par article';

  @override
  String get benefitCsv => 'Export CSV';

  @override
  String get planYearly => 'Abonnement annuel';

  @override
  String get planMonthly => 'Abonnement mensuel';

  @override
  String get planLifetime => 'À vie';

  @override
  String pricePerYear(String price) {
    return '$price/an';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/mois';
  }

  @override
  String paywallSave(int percent) {
    return 'Économisez $percent %';
  }

  @override
  String paywallTrialDays(int days) {
    return 'Essai gratuit de $days jours';
  }

  @override
  String get paywallTrialGeneric => 'Essai gratuit';

  @override
  String paywallCtaTrialDays(int days) {
    return 'Essayer gratuitement pendant $days jours';
  }

  @override
  String get paywallCtaTrial => 'Essayer gratuitement';

  @override
  String get paywallCtaBuy => 'Acheter';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'Après $days jours d’essai, renouvellement automatique à $price jusqu’à résiliation. Résiliable à tout moment sur Google Play.';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'Après l’essai gratuit, renouvellement automatique à $price jusqu’à résiliation. Résiliable à tout moment sur Google Play.';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price. Renouvellement automatique jusqu’à résiliation. Résiliable à tout moment sur Google Play.';
  }

  @override
  String get paywallLifetimeTerms =>
      'Paiement unique, sans renouvellement automatique.';

  @override
  String get paywallClose => 'Fermer';

  @override
  String get paywallRestore => 'Restaurer les achats';

  @override
  String get paywallTerms => 'Conditions';

  @override
  String get paywallPrivacy => 'Confidentialité';

  @override
  String get paywallOfferingError => 'Impossible de charger les offres.';

  @override
  String get paywallBuying => 'Traitement de votre achat';

  @override
  String get paywallPending =>
      'Votre achat est en attente. Premium s’activera dès qu’il sera terminé.';

  @override
  String get paywallFailed =>
      'L’achat n’a pas abouti. Veuillez réessayer plus tard.';

  @override
  String get paywallWelcomeTitle => 'Bienvenue dans Premium';

  @override
  String get paywallContinue => 'Continuer';

  @override
  String get restoreDone => 'Premium restauré.';

  @override
  String get restoreNone => 'Aucun achat à restaurer.';

  @override
  String get restoreFailed =>
      'La restauration a échoué. Vos données n’ont pas été modifiées.';

  @override
  String get purchaseRestoreFailed =>
      'Impossible de restaurer les achats. Vérifiez votre connexion et réessayez.';

  @override
  String get restoreBackupAction => 'Restaurer une sauvegarde';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'Découvrir Premium';

  @override
  String itemsLimitTitle(int limit) {
    return 'Vous avez utilisé $limit/$limit articles gratuits';
  }

  @override
  String get itemsLimitBody =>
      'Passez à Premium pour ajouter autant d’articles que vous le souhaitez. Ceux que vous avez restent inchangés.';

  @override
  String get settingsSecuritySection => 'Sécurité';

  @override
  String get lockSettingTitle => 'Verrouillage de l’application';

  @override
  String get lockAutoLockTitle => 'Verrouiller après';

  @override
  String get lockTimeoutImmediate => 'Immédiatement';

  @override
  String get lockTimeout1m => '1 minute';

  @override
  String get lockTimeout5m => '5 minutes';

  @override
  String get lockScreenTitle => 'Smart Warranty est verrouillé';

  @override
  String get lockScreenBody =>
      'Utilisez votre empreinte, votre visage ou le verrouillage d’écran pour ouvrir. Le contenu est masqué dans l’écran des applications récentes.';

  @override
  String get lockUnlock => 'Déverrouiller';

  @override
  String get lockAuthReasonUnlock => 'Déverrouiller Smart Warranty';

  @override
  String get lockAuthReasonEnable =>
      'Confirmez pour activer le verrouillage de l’application';

  @override
  String get lockAuthReasonDisable =>
      'Confirmez pour désactiver le verrouillage de l’application';

  @override
  String get lockEnableTitle => 'Activer le verrouillage de l’application';

  @override
  String get lockEnableBody =>
      'Les notifications n’afficheront pas le nom des articles tant que le verrouillage est activé. Le verrouillage empêche seulement d’autres personnes d’ouvrir l’application ; il n’ajoute aucun chiffrement.';

  @override
  String get lockEnableConfirm => 'Activer';

  @override
  String get lockNoScreenLockTitle =>
      'Définissez d’abord un verrouillage d’écran';

  @override
  String get lockNoScreenLockBody =>
      'Le verrouillage de l’application utilise le verrouillage d’écran de votre téléphone. Définissez-en un dans les réglages du système, puis réessayez.';

  @override
  String get lockOpenSecuritySettings => 'Ouvrir les réglages de sécurité';

  @override
  String get lockTurnedOffTitle => 'Verrouillage de l’application désactivé';

  @override
  String get lockTurnedOffBody =>
      'Votre téléphone n’a plus de verrouillage d’écran, le verrouillage de l’application a donc été désactivé. Définissez un verrouillage d’écran, puis réactivez-le dans les Réglages.';

  @override
  String get settingsUpgradeShort => 'Améliorer';

  @override
  String get settingsManageShort => 'Gérer';

  @override
  String settingsFreeUsage(int used, int limit) {
    return '$used/$limit articles gratuits utilisés';
  }

  @override
  String get backupLastToday => 'Aujourd’hui';

  @override
  String backupLastDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count jours',
      one: 'il y a 1 jour',
    );
    return '$_temp0';
  }

  @override
  String get backupLastNever => 'Jamais';

  @override
  String get settingsPremiumActive => 'Premium est actif';

  @override
  String get settingsPremiumLifetime => 'À vie';

  @override
  String settingsPremiumUntil(String date) {
    return 'Valable jusqu’au $date';
  }

  @override
  String get settingsAppearanceSection => 'Apparence';

  @override
  String get settingsThemeTitle => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get settingsComfortTitle => 'Affichage confort';

  @override
  String get settingsComfortHint =>
      'Texte et boutons plus grands, libellés sous les icônes, cartes plus simples.';

  @override
  String get settingsDynamicColorTitle => 'Couleurs dynamiques';

  @override
  String get settingsDynamicColorHint =>
      'Utiliser la couleur d’accent du système. Nécessite Android 12 ou version ultérieure. Les couleurs d’état de la garantie ne changent pas.';

  @override
  String get comfortPreviewItemName => 'Lave-linge';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'Buanderie';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String get onboardingStart => 'Commencer';

  @override
  String get onboardingStep1Title => 'Tous vos reçus au même endroit';

  @override
  String get onboardingStep1Body =>
      'Photographiez reçus et cartes de garantie, retrouvez-les en 2 secondes';

  @override
  String get onboardingStep2Title => 'Ne manquez plus jamais une échéance';

  @override
  String get onboardingStep2Body =>
      'Rappels 30 jours et 7 jours avant, puis le jour de l’expiration';

  @override
  String get onboardingStep3Title => 'Privé, sur votre téléphone';

  @override
  String get onboardingStep3Body =>
      'Aucun compte requis. Reçus, numéros de série et notes sont chiffrés et restent uniquement sur ce téléphone';

  @override
  String onboardingPageOf(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get quickSetupTitle => 'Configuration rapide';

  @override
  String get quickSetupSubtitle =>
      'Choisissez une devise et un style d’affichage.';

  @override
  String get quickSetupCurrencyHint =>
      'Utilisée pour les nouveaux articles et les totaux. Choisie selon votre langue.';

  @override
  String get onboardingStep1Note =>
      'Aucun compte requis · les données restent sur votre téléphone';

  @override
  String get onboardingStep2Note =>
      'Vous pouvez modifier les rappels à tout moment dans les Réglages';

  @override
  String get onboardingStep3Note => 'Verrouillez l’app par empreinte ou visage';

  @override
  String get quickSetupBadge => 'Dernière étape';

  @override
  String get quickSetupNote =>
      'Vous pourrez le modifier plus tard dans les Réglages';

  @override
  String get quickSetupPreview => 'Aperçu';

  @override
  String get settingsCurrencyTitle => 'Devise';

  @override
  String get currencyPickerTitle => 'Choisir la devise';

  @override
  String get currencySearchHint => 'Rechercher par code de devise';

  @override
  String get settingsBackupSection => 'Sauvegarde et transfert';

  @override
  String get settingsOrganizeSection => 'Organiser';

  @override
  String get settingsBackupSub => 'Enregistrez vos articles dans un fichier';

  @override
  String get settingsRestoreSub =>
      'Récupérez vos articles depuis une sauvegarde';

  @override
  String get settingsImportSub => 'Ajoutez des articles depuis un tableur';

  @override
  String get settingsExportSub =>
      'Enregistrez votre liste d’articles sous forme de tableur';

  @override
  String get backupTitle => 'Sauvegarder';

  @override
  String get restoreTitle => 'Restaurer';

  @override
  String get backupStepContent => 'Contenu';

  @override
  String get backupStepPassword => 'Mot de passe';

  @override
  String get backupStepSave => 'Enregistrer';

  @override
  String backupFreeWarning(int files) {
    return 'Cette sauvegarde n’inclura pas $files photos et reçus. Les reçus sont votre preuve lors d’une demande de garantie. Premium sauvegarde tout.';
  }

  @override
  String get backupThumbsOnly => 'Garder seulement les miniatures';

  @override
  String get backupTooLarge =>
      'Cette sauvegarde dépasse 2 Go. Conservez uniquement les miniatures pour l’alléger.';

  @override
  String get backupTooLargeThumbs =>
      'Cette sauvegarde dépasse toujours 2 Go, car les reçus et documents gardent leurs originaux.';

  @override
  String get backupContinue => 'Continuer';

  @override
  String get backupPasswordLabel => 'Mot de passe';

  @override
  String get backupPasswordConfirm => 'Confirmer le mot de passe';

  @override
  String get backupPasswordShow => 'Afficher le mot de passe';

  @override
  String get backupPasswordHide => 'Masquer le mot de passe';

  @override
  String get backupPasswordHelp => '8 caractères au minimum';

  @override
  String get backupPasswordTooShort => 'Utilisez au moins 8 caractères';

  @override
  String get backupPasswordMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get backupStrengthWeak => 'Faible';

  @override
  String get backupStrengthFair => 'Moyen';

  @override
  String get backupStrengthStrong => 'Fort';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty ne peut pas récupérer ce mot de passe. Conservez-le en lieu sûr.';

  @override
  String get backupPasswordSaved => 'J’ai gardé le mot de passe en lieu sûr';

  @override
  String get backupNotEstimated => 'Non estimé';

  @override
  String get backupMissingLength =>
      'Saisissez un mot de passe d’au moins 8 caractères.';

  @override
  String get backupMissingConfirm =>
      'Saisissez à nouveau le même mot de passe.';

  @override
  String get backupMissingTick =>
      'Cochez la case après avoir conservé le mot de passe.';

  @override
  String get backupSaving => 'Création de la sauvegarde…';

  @override
  String backupProgress(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get backupPicking => 'Choisissez où enregistrer le fichier';

  @override
  String get backupNotSavedTitle => 'Pas encore enregistrée';

  @override
  String get backupNotSavedBody =>
      'La sauvegarde est prête, mais vous n’avez pas choisi où l’enregistrer.';

  @override
  String get backupChooseLocation => 'Choisir l’emplacement';

  @override
  String get backupLeave => 'Quitter';

  @override
  String backupDoneTitle(int items) {
    return '$items articles sauvegardés';
  }

  @override
  String get backupDoneTip =>
      'Gardez le fichier ailleurs que sur ce téléphone, par exemple sur Google Drive ou un ordinateur. Si vous perdez le téléphone, vous pourrez quand même restaurer.';

  @override
  String backupDoneSkippedFields(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count champs n’ont pas pu être lus et sont restés vides',
      one: '1 champ n’a pas pu être lu et est resté vide',
    );
    return '$_temp0';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count fichiers n’ont pas pu être lus et ne sont pas dans la sauvegarde',
      one: '1 fichier n’a pas pu être lu et n’est pas dans la sauvegarde',
    );
    return '$_temp0';
  }

  @override
  String get backupDone => 'Terminé';

  @override
  String get backupFailedStorage =>
      'Espace libre insuffisant pour la sauvegarde.';

  @override
  String get backupFailedGeneric => 'La sauvegarde n’a pas pu être créée.';

  @override
  String get backupTryAgain => 'Réessayer';

  @override
  String get backupStopTitle => 'Arrêter la sauvegarde ?';

  @override
  String get backupStopBody => 'Le fichier inachevé sera supprimé.';

  @override
  String get backupStopConfirm => 'Arrêter';

  @override
  String get backupKeepGoing => 'Continuer';

  @override
  String get backupContentHeading => 'Que va-t-on sauvegarder ?';

  @override
  String get backupStatItems => 'articles';

  @override
  String get backupStatFiles => 'photos et documents';

  @override
  String backupLastAt(String when) {
    return 'Dernière sauvegarde : $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'Fichier plus petit, environ $size. Les reçus restent en taille réelle.';
  }

  @override
  String get backupEncryptedNote =>
      'Le fichier de sauvegarde est chiffré avec le mot de passe que vous définirez à l’étape suivante.';

  @override
  String get backupPasswordHeading =>
      'Définissez un mot de passe pour la sauvegarde';

  @override
  String get backupBack => 'Retour';

  @override
  String get backupDoneBody =>
      'Les photos et les reçus sont dans le fichier, chiffrés avec votre mot de passe.';

  @override
  String get backupDoneBodyNoFiles =>
      'Les photos et les reçus ne sont pas dans ce fichier. Il est chiffré avec votre mot de passe.';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items articles · $files fichiers · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items articles · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'Choisissez le fichier de sauvegarde (.swbackup) à restaurer.';

  @override
  String get restoreChooseFile => 'Choisir un fichier';

  @override
  String restorePasswordPrompt(String name) {
    return 'Saisissez le mot de passe de $name';
  }

  @override
  String get restoreOpen => 'Ouvrir';

  @override
  String get restoreWrongPassword => 'Mot de passe incorrect';

  @override
  String get restoreErrCorrupted =>
      'Le fichier de sauvegarde est endommagé ou incomplet. Rien n’a été modifié sur ce téléphone.';

  @override
  String get restoreErrNotBackup =>
      'Ce n’est pas une sauvegarde Smart Warranty.';

  @override
  String get restoreErrNewer =>
      'Cette sauvegarde a été créée par une version plus récente de l’application. Mettez l’application à jour et réessayez.';

  @override
  String get restoreNoFiles =>
      'Cette sauvegarde ne contient ni photos ni reçus.';

  @override
  String get restoreThumbsOnly =>
      'Certaines photos de cette sauvegarde ne sont que des miniatures.';

  @override
  String get restoreUpdateExisting =>
      'Mettre à jour les articles que j’ai déjà si la sauvegarde est plus récente';

  @override
  String get restoreAction => 'Restaurer';

  @override
  String get restoring => 'Restauration…';

  @override
  String get restoreKeepOpenNote =>
      'Gardez l’application ouverte jusqu’à la fin de la restauration.';

  @override
  String restoreDoneTitle(int added) {
    return '$added articles restaurés';
  }

  @override
  String restoreDoneSkipped(int count) {
    return '$count articles déjà présents ont été ignorés';
  }

  @override
  String restoreDoneReplaced(int count) {
    return '$count articles ont été mis à jour';
  }

  @override
  String restoreDoneFiles(int count) {
    return '$count fichiers n’ont pas pu être restaurés';
  }

  @override
  String restoreDamaged(int count) {
    return '$count enregistrements endommagés ne peuvent pas être restaurés';
  }

  @override
  String get restoreFailedStorage =>
      'Espace libre insuffisant pour restaurer. Libérez de l’espace sur ce téléphone, puis réessayez. Vos données n’ont pas été modifiées.';

  @override
  String get restoreRetryNote =>
      'La dernière restauration n’a pas abouti. Vos données n’ont pas été modifiées. Saisissez le mot de passe pour réessayer.';

  @override
  String get restoreChooseOther => 'Choisir un autre fichier';

  @override
  String get backupBannerTitle => 'Sauvegardez vos articles';

  @override
  String get backupBannerBody =>
      'Plus de 30 jours se sont écoulés. Enregistrez une sauvegarde pour qu’un téléphone perdu n’emporte pas vos reçus.';

  @override
  String get backupBannerAction => 'Sauvegarder';

  @override
  String get backupBannerDismiss => 'Ignorer';

  @override
  String get csvImportTitle => 'Importer un CSV';

  @override
  String get csvExportTitle => 'Exporter en CSV';

  @override
  String get csvPickPrompt =>
      'Choisissez un fichier CSV. Les colonnes sont associées automatiquement et vous pourrez les ajuster ensuite.';

  @override
  String get csvPickAction => 'Choisir un fichier';

  @override
  String get csvErrTooLarge => 'Le fichier dépasse 5 Mo.';

  @override
  String get csvErrUnreadable => 'Le fichier n’a pas pu être lu.';

  @override
  String get csvErrEmpty => 'Le fichier ne contient aucune ligne de données.';

  @override
  String csvFileSummary(int rows, int columns) {
    String _temp0 = intl.Intl.pluralLogic(
      rows,
      locale: localeName,
      other: '$rows lignes',
      one: '1 ligne',
    );
    String _temp1 = intl.Intl.pluralLogic(
      columns,
      locale: localeName,
      other: '$columns colonnes',
      one: '1 colonne',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get csvAutoDetected => 'détecté automatiquement';

  @override
  String get csvMapTitle =>
      'Associer les colonnes aux champs de Smart Warranty';

  @override
  String get csvMapSkip => 'Ignorer';

  @override
  String get csvMapUnrecognized => 'Non reconnu';

  @override
  String get csvMapFileColumn => 'Colonne du fichier';

  @override
  String get csvMapNameRequired => 'Associez une colonne à Nom pour continuer';

  @override
  String get csvPreviewTitle => 'Aperçu de la première ligne';

  @override
  String csvPreviewRow(int row) {
    return 'Ligne $row';
  }

  @override
  String csvImportRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importer $count lignes',
      one: 'Importer 1 ligne',
    );
    return '$_temp0';
  }

  @override
  String get csvImportFailed => 'Importation impossible. Rien n’a été ajouté.';

  @override
  String csvOverLimitTitle(int count) {
    return '$count articles supplémentaires nécessitent Premium';
  }

  @override
  String get csvOverLimitBody =>
      'L’offre gratuite contient 25 articles. Passez à Premium pour ajouter le reste.';

  @override
  String get csvViewErrors => 'Voir les lignes en erreur';

  @override
  String get csvErrorsTitle => 'Lignes en erreur';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'Ligne $row : $reasons';
  }

  @override
  String get csvShareErrors => 'Partager';

  @override
  String get csvDone => 'Terminé';

  @override
  String get csvRowDateInvalid => 'La date n’est pas valide';

  @override
  String get csvRowPriceUnreadable => 'Le prix est illisible';

  @override
  String get csvRowMonthsUnreadable => 'Les mois de garantie sont illisibles';

  @override
  String get csvRowCategoryTooLong => 'Le nom de la catégorie est trop long';

  @override
  String get csvRowRoomTooLong => 'Le nom de la pièce est trop long';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'Nom';

  @override
  String get csvFieldCategory => 'Catégorie';

  @override
  String get csvFieldRoom => 'Pièce';

  @override
  String get csvFieldBrand => 'Marque';

  @override
  String get csvFieldModel => 'Modèle';

  @override
  String get csvFieldSerial => 'Numéro de série';

  @override
  String get csvFieldBarcode => 'Code-barres';

  @override
  String get csvFieldPurchaseDate => 'Date d’achat';

  @override
  String get csvFieldPrice => 'Prix';

  @override
  String get csvFieldCurrency => 'Devise';

  @override
  String get csvFieldRetailer => 'Vendeur';

  @override
  String get csvFieldInvoiceNo => 'Numéro de facture';

  @override
  String get csvFieldWarrantyMonths => 'Mois de garantie';

  @override
  String get csvFieldWarrantyEnd => 'Fin de garantie';

  @override
  String get csvFieldStatus => 'Statut';

  @override
  String get csvFieldNotes => 'Notes';

  @override
  String get csvExportDelimiter => 'Séparateur';

  @override
  String get csvDelimComma => 'Virgule ( , )';

  @override
  String get csvDelimSemicolon => 'Point-virgule ( ; )';

  @override
  String get csvExportHint =>
      'Utilisez un point-virgule si votre tableur ouvre tout dans une seule colonne.';

  @override
  String get csvExportAction => 'Exporter';

  @override
  String get csvExportFailed => 'Le fichier n’a pas pu être exporté.';

  @override
  String get settingsVersionTitle => 'Version';

  @override
  String get diagnosticsTitle => 'Diagnostic';

  @override
  String get diagnosticsScheduled => 'Rappels planifiés';

  @override
  String get diagnosticsSchedulerError => 'Dernière erreur du planificateur';

  @override
  String get diagnosticsAppError => 'Dernière erreur de l’application';

  @override
  String get diagnosticsNone => 'Aucune';

  @override
  String get diagnosticsDataSize => 'Taille des données';

  @override
  String get galleryTitle => 'Galerie de design';

  @override
  String get galleryItemFridge => 'Réfrigérateur';

  @override
  String get galleryItemWasher => 'Lave-linge';

  @override
  String get galleryItemMicrowave => 'Micro-ondes';

  @override
  String get galleryItemFan => 'Ventilateur sur pied';

  @override
  String get galleryRoom => 'Cuisine';

  @override
  String get galleryPaywallTitle => 'Limite de 25 articles';

  @override
  String get galleryPaywallBody =>
      'Passez à Premium pour en ajouter autant que vous le souhaitez.';

  @override
  String get galleryButtonSave => 'Enregistrer';

  @override
  String get galleryButtonTonal => 'Tonal';

  @override
  String get galleryButtonCancel => 'Annuler';

  @override
  String get galleryButtonText => 'Texte';

  @override
  String get galleryEmptyTitle => 'Aucun article pour le moment';

  @override
  String get galleryEmptyBody =>
      'Ajoutez votre premier article pour suivre sa garantie.';

  @override
  String get galleryEmptyAction => 'Ajouter un article';

  @override
  String get settingsSupportSection => 'Assistance';

  @override
  String get feedbackTitle => 'Envoyer un avis';

  @override
  String get feedbackSubtitle =>
      'Écrivez-nous avec les informations de votre appareil';

  @override
  String get feedbackPreviewTitle => 'Aperçu de votre e-mail';

  @override
  String get feedbackPreviewNote =>
      'Votre e-mail ne contiendra que ces informations. Vos articles n’y sont jamais inclus.';

  @override
  String feedbackDevice(String value) {
    return 'Appareil : $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android : $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'Version de l’application : $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'Langue : $value';
  }

  @override
  String get feedbackSend => 'Envoyer';

  @override
  String get feedbackSubject => 'Avis sur Smart Warranty';

  @override
  String feedbackNoMail(String email) {
    return 'Aucune application de messagerie trouvée. Adresse copiée : $email';
  }

  @override
  String get rateTitle => 'Noter l’application';

  @override
  String get shareTitle => 'En parler à un ami';

  @override
  String shareText(String url) {
    return 'Je garde mes garanties dans Smart Warranty. C’est privé et ça fonctionne hors ligne : $url';
  }

  @override
  String get settingsLegalSection => 'Mentions légales';

  @override
  String get privacyPolicyTitle => 'Politique de confidentialité';

  @override
  String get termsTitle => 'Conditions d’utilisation';

  @override
  String get licensesTitle => 'Licences open source';

  @override
  String get settingsDangerSection => 'Zone de danger';

  @override
  String get wipeTitle => 'Supprimer toutes les données';

  @override
  String get wipeSubtitle =>
      'Effacer tous les articles, fichiers et réglages de cet appareil';

  @override
  String get wipeDialogTitle => 'Supprimer toutes les données ?';

  @override
  String get wipeDialogBody =>
      'Tous les articles, photos, documents, rappels et réglages de cet appareil seront effacés et ne pourront pas être récupérés. Les sauvegardes (.swbackup) et les fichiers CSV déjà exportés restent là où vous les avez enregistrés. Votre abonnement Premium est lié à votre compte Google Play et n’est pas affecté.';

  @override
  String get wipeConfirmWord => 'SUPPRIMER';

  @override
  String wipeTypePrompt(String word) {
    return 'Saisissez $word pour confirmer';
  }

  @override
  String get wipeConfirmButton => 'Tout supprimer';

  @override
  String get wipeRunning => 'Suppression…';

  @override
  String get wipeFailed => 'Impossible de tout effacer. Veuillez réessayer.';

  @override
  String get wipeRetry => 'Réessayer';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get actionGoBack => 'Retour';

  @override
  String get unreadableTitle => 'Clé de chiffrement perdue';

  @override
  String get unreadableBody =>
      'Les numéros de série, numéros de facture, notes et pièces jointes ne peuvent plus être lus. Tout le reste peut être conservé.';

  @override
  String get unreadableAction => 'Réinitialiser la clé';

  @override
  String get keyResetDialogTitle => 'Réinitialiser la clé de chiffrement ?';

  @override
  String get keyResetDialogLost =>
      'Supprimés : numéros de série, numéros de facture, notes, pièces jointes et brouillons.';

  @override
  String get keyResetDialogKept =>
      'Conservés : noms, marques, modèles, dates d\'achat, prix, dates de garantie, rappels, catégories et pièces.';

  @override
  String get keyResetFailed => 'Impossible de réinitialiser la clé. Réessayez.';

  @override
  String get keyResetBannerTitle => 'La clé de chiffrement a été réinitialisée';

  @override
  String get keyResetBannerBody =>
      'Si vous avez une sauvegarde, restaurez-la pour récupérer les numéros de série, les notes et les pièces jointes.';

  @override
  String restoreDoneRepaired(int count) {
    return '$count articles ont récupéré leurs numéros de série, notes et fichiers';
  }

  @override
  String get dbUnavailableTitle => 'Impossible d\'ouvrir vos données';

  @override
  String get dbUnavailableBody =>
      'Vos données sont toujours sur ce téléphone, mais l\'application n\'a pas pu les ouvrir. Redémarrez l\'application pour réessayer.';

  @override
  String get dbUnavailableAction => 'Redémarrer l\'application';

  @override
  String get keystoreStuckBody =>
      'L\'application ne parvient toujours pas à lire sa clé de chiffrement. Redémarrez votre téléphone et réessayez. Si cela ne suffit pas, vous pouvez réinitialiser la clé : les numéros de série, les notes et les pièces jointes seront supprimés, tout le reste sera conservé.';

  @override
  String get dbMigrationFailedBody =>
      'Cette mise à jour n\'a pas pu ouvrir vos données. Vos données sont toujours en sécurité sur ce téléphone. Mettez à jour l\'application lorsqu\'un correctif sera disponible.';

  @override
  String dbCorruptBody(String date) {
    return 'Votre fichier de données est endommagé. Une copie du $date, faite avant la dernière mise à jour, est toujours sur ce téléphone.';
  }

  @override
  String get dbSnapshotRestoreAction => 'Restaurer la copie précédente';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'Restaurer la copie du $date ?';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'Les articles et fichiers ajoutés après le $date seront perdus. L\'application redémarrera ensuite.';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'Restaurer et redémarrer';

  @override
  String get dbCorruptNoCopyBody =>
      'Votre fichier de données est endommagé et ne peut pas être ouvert. Il reste sur ce téléphone. Si vous avez un fichier de sauvegarde, vous pouvez restaurer à partir de celui-ci.';

  @override
  String get dbBackupRestoreAction => 'Restaurer une sauvegarde';

  @override
  String get dbBackupRestoreTitle => 'Restaurer depuis une sauvegarde ?';

  @override
  String get dbBackupRestoreBody =>
      'Les données endommagées sont mises de côté, pas supprimées. L’app redémarre avec des données vides et ouvre Restaurer, qui ne récupère que le contenu de votre sauvegarde. Préparez votre fichier .swbackup et son mot de passe. Les réglages comme la langue, l’apparence et le verrouillage de l’app devront être redéfinis. Si vous quittez Restaurer, vous repartez avec des données vides.';

  @override
  String get dbBackupRestoreConfirm => 'Continuer et redémarrer';

  @override
  String get settingsLanguageTitle => 'Langue';

  @override
  String get settingsLanguageSystem => 'Par défaut du système';

  @override
  String get supportTitle => 'Assistance de la marque';

  @override
  String get supportCall => 'Appeler pour la garantie';

  @override
  String supportCallNumber(String phone) {
    return 'Appeler le $phone';
  }

  @override
  String get supportWebsite => 'Site web';

  @override
  String get supportEmailAction => 'Envoyer un e-mail';

  @override
  String supportVerifiedOn(String date) {
    return 'Vérifié le $date';
  }

  @override
  String supportSource(String date) {
    return 'Annuaire d\'assistance Smart Warranty, mis à jour le $date';
  }

  @override
  String get supportStale =>
      'Impossible d\'obtenir une version plus récente. Données enregistrées affichées.';

  @override
  String get supportNeedsBrand => 'Cet article n’a pas encore de marque.';

  @override
  String supportNoBrand(String brand) {
    return 'Pas encore d\'informations d\'assistance pour $brand.';
  }

  @override
  String get supportNotPublished =>
      'Pas encore d\'annuaire d\'assistance pour ce pays.';

  @override
  String get supportOffline =>
      'Impossible de charger l\'annuaire d\'assistance. Vérifiez la connexion et réessayez.';

  @override
  String get supportCountry => 'Pays';

  @override
  String get supportCountryNeeded =>
      'Choisissez votre pays pour voir l\'assistance de la marque.';

  @override
  String supportCountryChange(String country) {
    return '$country · Modifier';
  }

  @override
  String get supportEditBrand => 'Modifier la marque';

  @override
  String get supportCountrySearch => 'Rechercher un pays';

  @override
  String get supportChooseCountry => 'Choisir le pays';

  @override
  String get restoreStepFile => 'Fichier';

  @override
  String get restoreStepReview => 'Vérification';

  @override
  String get restorePreviewNew => 'Nouveaux articles';

  @override
  String get restorePreviewExisting => 'Déjà présents';

  @override
  String get restorePreviewMissing => 'Fichiers manquants ou endommagés';

  @override
  String get restorePreviewKept => 'Conservés tels quels';

  @override
  String get restorePreviewUpdated =>
      'Mis à jour si la sauvegarde est plus récente';

  @override
  String get csvResultToAdd => 'À ajouter';

  @override
  String get csvDiscardTitle => 'Abandonner les données non enregistrées ?';

  @override
  String get csvResultAdded => 'Ajoutés';

  @override
  String get csvResultDuplicates => 'Doublons';

  @override
  String get csvResultErrors => 'Erreurs';

  @override
  String get csvExporting => 'Exportation…';

  @override
  String get paywallLoading => 'Chargement des offres…';

  @override
  String get lockTimeoutNeedsLock =>
      'Activez le verrouillage de l’application pour choisir ce délai';

  @override
  String get reportsEmptyTitle => 'Pas encore de données';

  @override
  String get reportsEmptyBody =>
      'Ajoutez des articles et leur prix pour voir la valeur totale et la fin des garanties.';

  @override
  String get csvPickHint =>
      'La colonne du nom est obligatoire. Un aperçu s’affiche avant tout enregistrement.';

  @override
  String get wizardStepBasic => 'Essentiel';

  @override
  String get wizardNext => 'Suivant';

  @override
  String get wizardBasicHint =>
      'Un nom et la garantie suffisent pour enregistrer.';

  @override
  String get wizardAttachHint =>
      'Une photo du reçu facilite la demande de garantie.';

  @override
  String get wizardOptionalHint =>
      'Facultatif. Vous pourrez le remplir plus tard.';

  @override
  String get detailSectionEmpty => 'Aucune information pour l’instant';

  @override
  String get detailSectionAdd => 'Ajouter';

  @override
  String get codeOpenExisting => 'Ouvrir l’objet existant';

  @override
  String get codeKeepCode => 'Utiliser quand même ce code';

  @override
  String get noWarrantyTitle => 'Aucune durée de garantie';

  @override
  String get noWarrantyBody =>
      'L’application ne vous enverra aucun rappel pour cet objet.';

  @override
  String get noWarrantySave => 'Enregistrer quand même';

  @override
  String get fieldResponsible => 'Responsable';

  @override
  String get noResponsible => 'Aucun responsable';

  @override
  String get householdTitle => 'Membres du foyer';

  @override
  String get householdLocalNote =>
      'Enregistré uniquement sur ce téléphone, sans synchronisation.';

  @override
  String get householdEmpty => 'Aucun membre pour l’instant';

  @override
  String get householdEmptyBody =>
      'Ajoutez les membres du foyer pour indiquer qui s’occupe de chaque article.';

  @override
  String get householdAdd => 'Ajouter un membre';

  @override
  String get newMemberTitle => 'Nouveau membre';

  @override
  String get editMemberTitle => 'Modifier le membre';

  @override
  String get memberRoleLabel => 'Rôle (facultatif)';

  @override
  String get errRoleTooLong => 'Le rôle ne doit pas dépasser 40 caractères';

  @override
  String get csvRowMemberTooLong => 'Le nom du responsable est trop long';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles n’auront plus de responsable.',
      one: '1 article n’aura plus de responsable.',
      zero: 'Aucun article n’est concerné.',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'Ajouter une extension de garantie';

  @override
  String get coverageAddReturn => 'Ajouter un délai de retour';

  @override
  String get coverageKindExtended => 'Extension de garantie';

  @override
  String get coverageKindReturn => 'Délai de retour';

  @override
  String get coverageNameLabel => 'Nom (facultatif)';

  @override
  String get coverageStartLabel => 'Date de début';

  @override
  String get coverageEndLabel => 'Date de fin';

  @override
  String get coverageReturnEndLabel => 'Retour possible jusqu’au';

  @override
  String get coverageProviderLabel => 'Fournisseur (facultatif)';

  @override
  String get coverageCostLabel => 'Coût (facultatif)';

  @override
  String coverageDaysChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String coverageMonthsChip(int count) {
    return '$count mois';
  }

  @override
  String coverageUntil(String date) {
    return 'Jusqu’au $date';
  }

  @override
  String get coverageStateActive => 'En cours';

  @override
  String get coverageStateEnded => 'Terminée';

  @override
  String get coverageStateUpcoming => 'Pas encore commencée';

  @override
  String get errCoverageEndRequired => 'Choisissez une date de fin';

  @override
  String get errCoverageEndBeforeStart =>
      'La date de fin précède la date de début';

  @override
  String errTooManyCoverages(int max) {
    return '$max couvertures au maximum par objet';
  }

  @override
  String get errReturnWindowDuplicate => 'Cet objet a déjà un délai de retour';

  @override
  String get detailSectionCoverage => 'Autres couvertures';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Encore $days jours pour le retour',
      one: 'Encore 1 jour pour le retour',
      zero: 'Dernier jour pour le retour',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item peut être retourné jusqu’au $date.';
  }

  @override
  String get notifHiddenReturnBody =>
      'Un délai de retour expire bientôt. Ouvrez l’application pour le consulter.';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'Fichiers partagés';

  @override
  String sharedCount(int count) {
    return 'Fichiers : $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'Fichiers ignorés : $count.';
  }

  @override
  String get sharedLimits =>
      'Jusqu’à 10 images ou PDF par partage, 25 Mo chacun.';

  @override
  String get sharedCreate => 'Créer un article';

  @override
  String get sharedAttach => 'Joindre à un article existant';

  @override
  String get sharedPickItem => 'Choisir un article';

  @override
  String get sharedAttachAction => 'Joindre';

  @override
  String get sharedWaiting =>
      'Des fichiers partagés sont en attente. Ils s’afficheront quand vous aurez terminé ici.';

  @override
  String sharedAttached(String name, int count) {
    return 'Fichiers joints à $name : $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'Fichiers joints : $saved sur $total';
  }

  @override
  String get sweepTitle => 'Ajouter pièce par pièce';

  @override
  String get sweepHint =>
      'Faites le tour de la maison et photographiez vos articles un par un';

  @override
  String get sweepPickRoom => 'Dans quelle pièce êtes-vous ?';

  @override
  String get sweepNext => 'Article suivant';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles ajoutés',
      one: '1 article ajouté',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count articles n’ont pas encore de garantie. Ajoutez-la pour recevoir un rappel avant son expiration.',
      one: '1 article n’a pas encore de garantie. Ajoutez-la pour recevoir un rappel avant son expiration.',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'Aller à l’accueil';

  @override
  String get sweepAnotherRoom => 'Ajouter une autre pièce';

  @override
  String get sameReceiptTitle => 'Ajouter un article de ce reçu';

  @override
  String sameReceiptPriceOf(String name) {
    return 'Prix de $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'Il s’agit peut-être du total du reçu. Remplacez-le par le prix de cet article seul.';

  @override
  String get scanLabelAction => 'Scanner l’étiquette de l’appareil';

  @override
  String get readAgainAction => 'Relire';

  @override
  String get readSheetTitle => 'Informations trouvées';

  @override
  String get readCheckHint =>
      'Comparez chaque code à l’original : 0 et O, 1 et I se confondent facilement.';

  @override
  String readCurrentValue(String value) {
    return 'Enregistré : $value';
  }

  @override
  String get readReceiptTotal => 'Total du reçu';

  @override
  String get readApply => 'Appliquer';

  @override
  String get readNothing =>
      'Aucune information n’a pu être lue. Une photo nette et rapprochée fonctionne mieux.';

  @override
  String get readNothingNew =>
      'Rien de nouveau : ces informations sont déjà enregistrées.';

  @override
  String get missingLabel => 'Manquant';

  @override
  String get missingWarranty => 'Sans garantie';

  @override
  String get missingReceipt => 'Sans reçu';

  @override
  String get missingPhoto => 'Sans photo';

  @override
  String get missingSerial => 'Sans numéro de série';

  @override
  String healthScore(int percent) {
    return 'Fiches complètes à $percent %';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles sans garantie',
      one: '1 article sans garantie',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles sans reçu',
      one: '1 article sans reçu',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles sans photo',
      one: '1 article sans photo',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'Votre résumé mensuel';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count garanties expirent dans les $days prochains jours',
      one: '1 garantie expire dans les $days prochains jours',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles à compléter',
      one: '1 article à compléter',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => 'Aucune sauvegarde depuis plus de 30 jours';

  @override
  String get setDigest => 'Résumé mensuel';

  @override
  String get setDigestHint => 'Le 1er du mois, sauf s’il n’y a rien à signaler';

  @override
  String get checkupTitle => 'Vérifier avant la fin de la garantie';

  @override
  String get checkupOk => 'OK';

  @override
  String get checkupProblem => 'Problème';

  @override
  String get checkupAllGood => 'Tout va bien';

  @override
  String get checkupHint => 'Répondez à tous les points pour terminer.';

  @override
  String get checkupClaim => 'Faire jouer la garantie';

  @override
  String get checkupContactSeller =>
      'Contactez le magasin où vous l’avez acheté et apportez les papiers d’achat que vous avez encore.';

  @override
  String get checkupDisclaimer =>
      'Ces suggestions servent à votre propre vérification. Elles ne remplacent ni un technicien ni les conditions de garantie du fabricant. N’ouvrez pas l’appareil.';

  @override
  String get checkupAllGoodSnack => 'Tout semble en bon état';

  @override
  String get notifActionCheck => 'Vérifier';

  @override
  String get checkScreen => 'L’écran n’a ni pixels morts, ni lignes, ni taches';

  @override
  String get checkTvSpeakers =>
      'Les haut-parleurs sont clairs, sans grésillement';

  @override
  String get checkTvPorts => 'Les ports HDMI et USB détectent les appareils';

  @override
  String get checkTvWifi => 'Le Wi-Fi reste connecté';

  @override
  String get checkTvRemote => 'La télécommande et les boutons fonctionnent';

  @override
  String get checkTouch => 'L’écran tactile répond dans tous les coins';

  @override
  String get checkBattery =>
      'La batterie ne se vide pas vite et n’est pas gonflée';

  @override
  String get checkCharging => 'La charge est stable';

  @override
  String get checkSoundAndCamera =>
      'Le haut-parleur, le micro et l’appareil photo fonctionnent';

  @override
  String get checkKeyboard => 'Le clavier et le pavé tactile fonctionnent';

  @override
  String get checkLaptopPorts => 'La charge et tous les ports fonctionnent';

  @override
  String get checkLaptopHeat =>
      'Le ventilateur est silencieux et rien ne surchauffe';

  @override
  String get checkCooling => 'Le froid arrive vite et de façon uniforme';

  @override
  String get checkDripping => 'L’unité intérieure ne goutte pas';

  @override
  String get checkNoise => 'Aucun bruit ni vibration inhabituels';

  @override
  String get checkSmell => 'Aucune odeur inhabituelle';

  @override
  String get checkAcRemote => 'La télécommande et tous les modes fonctionnent';

  @override
  String get checkWashCycle =>
      'Le lavage, le rinçage et l’essorage vont jusqu’au bout';

  @override
  String get checkWaterLeak => 'Aucune fuite d’eau';

  @override
  String get checkDoorSeal => 'La porte et son joint ferment bien';

  @override
  String get checkControls =>
      'Les boutons et le panneau de commande fonctionnent';

  @override
  String get checkFridgeCold =>
      'Le réfrigérateur et le congélateur sont assez froids';

  @override
  String get checkFrost => 'Pas d’accumulation inhabituelle d’eau ou de givre';

  @override
  String get checkLightAndPanel =>
      'L’éclairage et le panneau de commande fonctionnent';

  @override
  String get checkLikeNew => 'Il fonctionne aussi bien qu’à l’état neuf';

  @override
  String get checkDamage => 'Rien n’est fissuré, desserré ou déformé';

  @override
  String get checkMovingParts =>
      'Les boutons, serrures et pièces mobiles fonctionnent';

  @override
  String get checkUnusualSigns => 'Aucun bruit, odeur ou chaleur inhabituels';

  @override
  String get checkAccessories => 'Les accessoires fournis fonctionnent encore';

  @override
  String get claimTitle => 'Quelque chose est en panne ?';

  @override
  String claimRow(String status) {
    return 'Demande de garantie : $status';
  }

  @override
  String get claimStatusDraft => 'Non envoyée';

  @override
  String get claimStatusSubmitted => 'Envoyée';

  @override
  String get claimStatusResolved => 'Terminée';

  @override
  String get claimStatusRejected => 'Refusée';

  @override
  String get claimCoverTitle => 'Encore sous garantie ?';

  @override
  String get claimCoverOwn => 'Couvert par sa propre garantie';

  @override
  String claimReturnOpen(String date) {
    return 'Retour encore possible jusqu’au $date';
  }

  @override
  String get claimPapersTitle => 'Documents';

  @override
  String get claimPaperHave => 'Disponible';

  @override
  String get claimPaperMissing => 'Manquant';

  @override
  String get claimContactTitle => 'Contact';

  @override
  String claimContactSeller(String retailer) {
    return 'Acheté chez $retailer';
  }

  @override
  String get claimFaultTitle => 'Ce qui ne va pas';

  @override
  String get claimFaultHint => 'Décrivez la panne et quand elle se produit';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'Photos de la panne ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'Ajouter une photo';

  @override
  String get kindFaultPhoto => 'Photo de la panne';

  @override
  String get claimRecordTitle => 'Enregistrer la demande';

  @override
  String get claimFieldStatus => 'État';

  @override
  String get claimFieldDate => 'Date d’envoi';

  @override
  String get claimFieldReference => 'Numéro de dossier';

  @override
  String get claimFollowUp => 'Me rappeler de faire le suivi';

  @override
  String get claimFollowUpDate => 'Date du rappel';

  @override
  String get claimFollowUpTitle => 'Suivre la demande de garantie';

  @override
  String get claimMarkSent => 'Marquer comme envoyée';

  @override
  String get claimSaved => 'Enregistré';

  @override
  String get claimClosedSnack => 'Demande clôturée';

  @override
  String get claimDelete => 'Supprimer la demande';

  @override
  String get claimDeleteConfirm =>
      'Supprimer cette demande et ses photos de la panne ?';

  @override
  String claimCheckFailed(String text) {
    return 'Pas correct : $text';
  }

  @override
  String get claimPackTitle => 'Dossier de demande de garantie';

  @override
  String get claimPackAction => 'Exporter le dossier';

  @override
  String get claimPackMainWarranty => 'Garantie principale';

  @override
  String get claimPackWarning =>
      'Ce fichier contient le numéro de série, le reçu et vos photos de la panne. Ne le partagez qu’avec le fabricant ou le magasin.';

  @override
  String get claimPackSave => 'Enregistrer sur l’appareil';

  @override
  String get claimLookup => 'Vérifier la garantie sur le site du fabricant';

  @override
  String get claimLookupHint => 'Votre numéro de série est copié pour vous';

  @override
  String get serviceTitle => 'Historique d\'entretien';

  @override
  String serviceRow(int count) {
    return 'Historique d\'entretien ($count)';
  }

  @override
  String get serviceEmptyTitle => 'Aucune réparation pour l\'instant';

  @override
  String get serviceEmptyBody =>
      'Enregistrez une réparation pour garder sa date, son coût et sa facture avec cet article.';

  @override
  String get repairTitle => 'Réparation';

  @override
  String get repairAdd => 'Ajouter une réparation';

  @override
  String get repairFieldDate => 'Date de la réparation';

  @override
  String get repairFieldDescription => 'Ce qui a été fait';

  @override
  String get repairDescriptionHint =>
      'Par exemple : carte d\'alimentation remplacée';

  @override
  String get repairErrDescription => 'Décrivez ce qui a été fait';

  @override
  String get repairMoreDetails => 'Ajouter des détails';

  @override
  String get repairFieldProvider => 'Réparé par';

  @override
  String get repairFieldCost => 'Coût';

  @override
  String get repairFieldWarrantyEnd => 'Garantie de la réparation jusqu\'au';

  @override
  String get repairErrWarrantyEnd =>
      'Doit être égale ou postérieure à la date de la réparation';

  @override
  String repairWarrantyUntil(String date) {
    return 'Garantie de la réparation jusqu\'au $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count sur $max';
  }

  @override
  String get repairAddBill => 'Ajouter une facture';

  @override
  String get repairSaved => 'Réparation enregistrée';

  @override
  String get repairDelete => 'Supprimer la réparation';

  @override
  String get repairDeleteConfirm =>
      'Supprimer cette réparation et ses factures ?';

  @override
  String get claimRecordRepairTitle => 'Enregistrer la réparation ?';

  @override
  String get claimRecordRepairBody =>
      'Gardez la date, le coût et la facture de cette réparation avec l\'article.';

  @override
  String get claimRecordRepairSkip => 'Plus tard';

  @override
  String get notifRepairTitle =>
      'La garantie de la réparation se termine bientôt';

  @override
  String get notifRepairTitleToday =>
      'La garantie de la réparation se termine aujourd\'hui';

  @override
  String notifRepairBody(String item, String date) {
    return '$item : la réparation est couverte jusqu\'au $date.';
  }

  @override
  String get repairRemindPro => 'Recevez un rappel avec Premium';

  @override
  String get benefitMaintenance => 'Plans d’entretien illimités';

  @override
  String get maintTitle => 'Entretien';

  @override
  String maintRow(int count) {
    return 'Entretien ($count)';
  }

  @override
  String get maintSuggestRow => 'Voir l’entretien régulier conseillé';

  @override
  String get maintSuggestHint => 'Suggestions – vous pouvez les modifier';

  @override
  String get maintAdd => 'Ajouter';

  @override
  String get maintAddOwn => 'Ajouter une autre tâche';

  @override
  String maintAdded(String title) {
    return '$title : ajouté';
  }

  @override
  String get maintEmptyTitle => 'Aucun entretien prévu';

  @override
  String get maintEmptyBody =>
      'Ajoutez une tâche qui revient, comme un nettoyage ou un contrôle.';

  @override
  String get maintRecordDate => 'Date de réalisation';

  @override
  String get maintRecordPlace => 'Réalisé par';

  @override
  String get maintRecordDelete => 'Supprimer l’entretien effectué';

  @override
  String get maintRecordDeleteConfirm =>
      'Supprimer cet entretien effectué ? Le plan est conservé.';

  @override
  String get taskAcFilter => 'Nettoyer le filtre à air';

  @override
  String get taskAcService => 'Entretien complet du climatiseur';

  @override
  String get taskWaterFilter => 'Remplacer le filtre à eau';

  @override
  String get taskWaterTank => 'Nettoyer le réservoir d’eau';

  @override
  String get taskWasherDrum => 'Nettoyer le tambour';

  @override
  String get taskWasherFilter => 'Nettoyer le filtre de vidange';

  @override
  String get taskFridgeSeal => 'Nettoyer le joint de porte';

  @override
  String get taskFridgeCoil => 'Nettoyer le condenseur';

  @override
  String get taskTyres => 'Contrôler les pneus';

  @override
  String get taskVehicleService => 'Entretien périodique du véhicule';

  @override
  String get taskLaptopVents => 'Nettoyer les grilles d’aération';

  @override
  String get calendarAdd => 'Ajouter au calendrier';

  @override
  String calendarEventTitle(String item) {
    return '$item : fin de la garantie';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item : $task';
  }

  @override
  String get notifAutoBackupTitle =>
      'La sauvegarde automatique ne fonctionne pas';

  @override
  String get notifAutoBackupBodyAction =>
      'Ouvrez l’application pour choisir à nouveau le dossier de sauvegarde ou saisir le mot de passe de sauvegarde.';

  @override
  String get notifAutoBackupBodyWaiting =>
      'Aucune sauvegarde n’a pu être enregistrée depuis 3 jours. Ouvrez l’application pour vérifier le dossier de sauvegarde.';

  @override
  String get benefitAutoBackup =>
      'Sauvegardes automatiques, plusieurs versions conservées';

  @override
  String get autoBackupTitle => 'Sauvegarde automatique';

  @override
  String get autoBackupRowOff =>
      'Enregistre seule des sauvegardes dans un dossier de votre choix';

  @override
  String get autoBackupRowPaused => 'En pause';

  @override
  String get autoBackupRowNotWorking => 'Ne fonctionne pas';

  @override
  String get autoBackupIntro =>
      'Smart Warranty enregistre une sauvegarde chiffrée dans un dossier de votre choix, chaque jour ou chaque semaine, lorsque vos données ont changé. Personne ne peut ouvrir les fichiers sans votre mot de passe.';

  @override
  String get autoBackupPausedTitle =>
      'En pause après la réinitialisation de la clé de chiffrement';

  @override
  String get autoBackupPausedBody =>
      'Les sauvegardes déjà présentes dans le dossier contiennent encore vos photos et vos reçus. Restaurez-en une d’abord si vous en avez besoin : les nouvelles sauvegardes remplaceront peu à peu les anciennes.';

  @override
  String get autoBackupResume => 'Reprendre les sauvegardes';

  @override
  String get autoBackupNoPremiumTitle => 'En pause, car Premium a pris fin';

  @override
  String get autoBackupNoPremiumBody =>
      'Votre dossier, votre mot de passe et les sauvegardes enregistrées sont conservés. Les sauvegardes automatiques reprennent quand vous renouvelez Premium.';

  @override
  String get autoBackupFolderLostTitle =>
      'Le dossier de sauvegarde est inaccessible';

  @override
  String get autoBackupFolderLostBody =>
      'L’application n’a plus accès au dossier, ou le dossier a été supprimé. Choisissez à nouveau un dossier. Votre mot de passe reste le même.';

  @override
  String get autoBackupKeyLostTitle =>
      'Définissez à nouveau le mot de passe de sauvegarde';

  @override
  String get autoBackupKeyLostBody =>
      'Ce téléphone ne détient plus la clé de vos sauvegardes automatiques. Définissez à nouveau le mot de passe pour continuer.';

  @override
  String get autoBackupFailingBody =>
      'Aucune sauvegarde n’a pu être enregistrée depuis plusieurs jours. Vérifiez que le dossier existe toujours et qu’il reste de la place, puis sauvegardez maintenant.';

  @override
  String get autoBackupRetrying =>
      'La dernière sauvegarde n’a pas pu être enregistrée. L’application réessaiera d’elle-même.';

  @override
  String get autoBackupOnDeviceTitle =>
      'Les sauvegardes sont sur ce téléphone même';

  @override
  String get autoBackupOnDeviceBody =>
      'Si le téléphone est perdu ou tombe en panne, elles sont perdues avec lui. Choisissez un dossier sur une carte mémoire, ou un dossier qu’une autre application synchronise avec le cloud, ou enregistrez de temps en temps une sauvegarde ailleurs.';

  @override
  String autoBackupVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sauvegardes dans le dossier',
      one: '1 sauvegarde dans le dossier',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupNow => 'Sauvegarder maintenant';

  @override
  String get autoBackupRunning => 'Sauvegarde en cours…';

  @override
  String get autoBackupSaved => 'Sauvegarde enregistrée';

  @override
  String get autoBackupUpToDate => 'Déjà à jour';

  @override
  String get autoBackupBusy =>
      'Une autre sauvegarde ou restauration est en cours. Réessayez dans un instant.';

  @override
  String get autoBackupFailed => 'La sauvegarde n’a pas pu être enregistrée';

  @override
  String get autoBackupOptions => 'Planification et contenu';

  @override
  String get autoBackupFrequency => 'Fréquence';

  @override
  String get autoBackupDaily => 'Chaque jour';

  @override
  String get autoBackupWeekly => 'Chaque semaine';

  @override
  String get autoBackupKeep => 'Sauvegardes à conserver';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'Environ $size par sauvegarde × $count';
  }

  @override
  String get autoBackupFolderSection => 'Dossier et mot de passe';

  @override
  String get autoBackupFolder => 'Dossier';

  @override
  String get autoBackupChangeFolderTitle => 'Changer de dossier ?';

  @override
  String get autoBackupChangeFolderBody =>
      'Les sauvegardes du dossier actuel y restent. L’application enregistre une sauvegarde complète dans le nouveau dossier.';

  @override
  String get autoBackupChooseFolder => 'Choisir un dossier';

  @override
  String get autoBackupCheckPassword => 'Vérifier le mot de passe';

  @override
  String get autoBackupCheckRight => 'Le mot de passe est correct';

  @override
  String get autoBackupCheckWrong =>
      'Ce n’est pas le mot de passe de sauvegarde';

  @override
  String get autoBackupChangePassword => 'Changer le mot de passe';

  @override
  String get autoBackupChangePasswordNote =>
      'Le nouveau mot de passe vaut pour les sauvegardes faites à partir de maintenant. Celles qui sont déjà dans le dossier s’ouvrent toujours avec l’ancien mot de passe.';

  @override
  String get autoBackupPasswordChanged => 'Mot de passe modifié';

  @override
  String get autoBackupOffTitle => 'Désactiver la sauvegarde automatique ?';

  @override
  String get autoBackupOffBody =>
      'Les sauvegardes enregistrées restent dans le dossier. Pour la réactiver, vous devrez à nouveau définir un mot de passe et choisir un dossier.';

  @override
  String get autoBackupOffConfirm => 'Désactiver';

  @override
  String get autoBackupFolderHeading => 'Choisissez où vont les sauvegardes';

  @override
  String get autoBackupFolderHintOwn =>
      'Créez ou choisissez un dossier à part, par exemple Documents/SmartWarranty.';

  @override
  String get autoBackupFolderHintSafe =>
      'Pour rester à l’abri si le téléphone est perdu, choisissez un dossier sur une carte mémoire, ou un dossier qu’une autre application synchronise avec le cloud.';

  @override
  String get backupBannerBodyOnDevice =>
      'Les sauvegardes automatiques sont enregistrées sur ce téléphone. Enregistrez une sauvegarde de plus ailleurs.';

  @override
  String get autoBackupNoticeBody =>
      'Aucune nouvelle sauvegarde n’est enregistrée tant que vous n’y avez pas regardé.';

  @override
  String get autoBackupInvite => 'Activer la sauvegarde automatique';

  @override
  String get diagnosticsAutoBackupError =>
      'Erreur de la sauvegarde automatique';

  @override
  String get ownershipTitle => 'Coût de possession';

  @override
  String get ownershipLocked =>
      'Découvrez ce que vos objets coûtent vraiment avec Premium';

  @override
  String get ownershipOpen => 'Voir le détail';

  @override
  String get ownershipSpent => 'Total dépensé';

  @override
  String get ownershipPurchase => 'Achat';

  @override
  String ownershipPerYear(String amount) {
    return '$amount par an';
  }

  @override
  String get ownershipByYear => 'Dépenses par année';

  @override
  String get ownershipByCategory => 'Dépenses par catégorie';

  @override
  String get ownershipNoDate => 'Sans date';

  @override
  String ownershipCovered(String percent) {
    return '$percent de la valeur d’achat est encore sous garantie';
  }

  @override
  String get ownershipItems => 'Articles par coût annuel';

  @override
  String get ownershipEstimate => 'Valeur actuelle estimée';

  @override
  String get ownershipEstimateNote =>
      'Une estimation qui réduit le prix de façon régulière sur la durée de vie de sa catégorie. Ce n’est pas une expertise.';

  @override
  String ownershipUndated(String items) {
    return 'Non estimé : $items sans date d’achat';
  }

  @override
  String get ownershipLifetimes => 'Durée de vie des articles';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'Les réparations ont coûté $percent du prix d’achat. Comparez avec le prix d’un neuf.';
  }

  @override
  String get benefitOwnership =>
      'Coût de possession : réparations, entretien et valeur';
}
