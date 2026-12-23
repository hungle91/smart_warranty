import 'dart:typed_data';

import '../../items/domain/item_query.dart';
import '../../items/domain/item.dart';
import '../../taxonomy/domain/classifier_choice.dart';
import '../../warranty/domain/warranty_status.dart';
import '../../../core/utils/result.dart';
import 'cjk_fonts.dart';

class ReportScope {
  const ReportScope({
    this.status = StatusFilter.all,
    this.category = ClassifierChoice.any,
    this.room = ClassifierChoice.any,
  });

  final StatusFilter status;
  final ClassifierChoice category;
  final ClassifierChoice room;

  ItemQuery toQuery({
    required DateTime today,
    required int expiringSoonDays,
    required String primaryCurrency,
  }) => ItemQuery(
    today: today,
    expiringSoonDays: expiringSoonDays,
    primaryCurrency: primaryCurrency,
    status: status,
    category: category,
    room: room,
    sort: SortMode.name,
  );
}

class ReportOptions {
  const ReportOptions({
    required this.today,
    required this.locale,
    this.includePhotos = false,
    this.includeReceipts = false,
    this.maskSerial = false,
    this.ownerName,
    this.expiringSoonDays = defaultExpiringSoonDays,
    this.primaryCurrency = '',
    this.cjkFonts = const [],
  });

  final DateTime today;
  final String locale;
  final bool includePhotos;
  final bool includeReceipts;
  final bool maskSerial;
  final String? ownerName;
  final int expiringSoonDays;
  final String primaryCurrency;

  /// Downloaded CJK fonts to embed, the one whose Han glyphs win first.
  final List<FontPack> cjkFonts;
}

/// Text for the PDF, already translated. `{count}`, `{amount}`, `{date}`,
/// `{name}`, `{page}` and `{total}` are filled in by the builder, because
/// the isolate has no `BuildContext` and closures cannot cross it.
class ReportStrings {
  const ReportStrings({
    required this.title,
    required this.generated,
    required this.owner,
    required this.summaryItems,
    required this.summaryActive,
    required this.summaryValue,
    required this.columnItem,
    required this.columnBrandModel,
    required this.columnSerial,
    required this.columnPurchased,
    required this.columnPrice,
    required this.columnStatus,
    required this.statusActive,
    required this.statusExpiringSoon,
    required this.statusExpired,
    required this.statusNone,
    required this.extendedWarranty,
    required this.appendix,
    required this.receiptOf,
    required this.skippedImages,
    required this.footer,
    required this.page,
  });

  final String title;
  final String generated;
  final String owner;
  final String summaryItems;
  final String summaryActive;
  final String summaryValue;
  final String columnItem;
  final String columnBrandModel;
  final String columnSerial;
  final String columnPurchased;
  final String columnPrice;
  final String columnStatus;
  final String statusActive;
  final String statusExpiringSoon;
  final String statusExpired;
  final String statusNone;

  /// Names an extended warranty that has no label of its own.
  final String extendedWarranty;
  final String appendix;
  final String receiptOf;
  final String skippedImages;
  final String footer;
  final String page;

  String statusLabel(WarrantyStatus s) => switch (s) {
    WarrantyStatus.active => statusActive,
    WarrantyStatus.expiringSoon => statusExpiringSoon,
    WarrantyStatus.expired => statusExpired,
    WarrantyStatus.none => statusNone,
  };
}

String fillTemplate(String template, Map<String, Object> values) {
  var out = template;
  values.forEach((k, v) => out = out.replaceAll('{$k}', '$v'));
  return out;
}

class ReportFonts {
  const ReportFonts({
    required this.regular,
    required this.bold,
    this.fallback = const [],
    this.boldFallback = const [],
    this.arabic,
  });

  final Uint8List regular;
  final Uint8List bold;

  /// Tried in order for a glyph [regular] lacks; bold text tries
  /// [boldFallback] first.
  final List<Uint8List> fallback;
  final List<Uint8List> boldFallback;

  /// The main font of any text with Arabic letters.
  final Uint8List? arabic;
}

/// One table row, with every text already formatted. Images are raw bytes
/// as stored; the isolate resizes them.
class ReportRow {
  const ReportRow({
    required this.name,
    required this.brandModel,
    required this.serial,
    required this.purchased,
    required this.price,
    required this.status,
    required this.statusText,
    this.photo,
    this.receipts = const [],
    this.skippedBefore = 0,
  });

  final String name;
  final String brandModel;
  final String serial;
  final String purchased;
  final String price;
  final WarrantyStatus status;
  final String statusText;
  final Uint8List? photo;
  final List<Uint8List> receipts;

  /// Images that already failed to load before reaching the isolate.
  final int skippedBefore;
}

class ReportImages {
  const ReportImages({this.photo, this.receipts = const [], this.skipped = 0});

  final Uint8List? photo;
  final List<Uint8List> receipts;
  final int skipped;
}

abstract interface class ReportAssets {
  Future<ReportImages> load(
    Item item, {
    required bool photo,
    required bool receipts,
  });
}

sealed class ReportEvent {
  const ReportEvent();
}

class ReportProgress extends ReportEvent {
  const ReportProgress(this.done, this.total);

  final int done;
  final int total;
}

class ReportDone extends ReportEvent {
  const ReportDone(this.path, this.skippedImages);

  final String path;
  final int skippedImages;
}

class ReportFailed extends ReportEvent {
  const ReportFailed(this.failure);

  final AppFailure failure;
}

abstract interface class ReportJob {
  Stream<ReportEvent> get events;

  /// Stops the work and removes any partial file. Does nothing once the
  /// report is finished.
  Future<void> cancel();
}

abstract interface class ReportBuilder {
  ReportJob start(
    List<Item> items,
    ReportOptions options,
    ReportStrings strings,
  );

  /// PNG of page 1, or null when there is nothing to draw or it cannot be
  /// rendered.
  Future<Uint8List?> renderFirstPage(
    List<Item> items,
    ReportOptions options,
    ReportStrings strings,
  );
}
