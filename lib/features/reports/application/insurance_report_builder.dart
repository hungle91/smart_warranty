import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../../core/files/device_storage.dart';
import '../../../core/files/pdf_rasterizer.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/utils/result.dart';
import '../../items/domain/item.dart';
import '../../items/domain/serial_mask.dart';
import '../../warranty/domain/warranty_status.dart';
import '../data/report_assembler.dart';
import '../data/report_isolate.dart';
import '../domain/insurance_report.dart';

class InsuranceReportBuilder implements ReportBuilder {
  InsuranceReportBuilder({
    required this.exportsDir,
    required this.assets,
    required this.loadFonts,
    required this.storage,
    required this.rasterizer,
    required this.clock,
  });

  static const firstPageRows = 8;
  static const _baseBytes = 2 * 1024 * 1024;
  static const _perItemText = 8 * 1024;
  static const _perItemImages = 256 * 1024;

  final Directory exportsDir;
  final ReportAssets assets;
  final Future<ReportFonts> Function() loadFonts;
  final DeviceStorage storage;
  final PdfRasterizer rasterizer;
  final Clock clock;

  @override
  ReportJob start(
    List<Item> items,
    ReportOptions options,
    ReportStrings strings,
  ) {
    final job = _Job(this, items, options, strings);
    job._run();
    return job;
  }

  /// PNG of page 1 as it will look in the export: the summary covers every
  /// item, the table only the rows that fit, and there is no appendix.
  @override
  Future<Uint8List?> renderFirstPage(
    List<Item> items,
    ReportOptions options,
    ReportStrings strings, {
    double dpi = 110,
  }) async {
    if (items.isEmpty) return null;
    final fonts = await loadFonts();
    final rows = [
      for (final item in items.take(firstPageRows))
        await _rowOf(item, options, strings, receipts: false),
    ];
    final headerLines = _headerLines(options, strings);
    final summaryLines = _summaryLines(items, options, strings);
    final includePhotos = options.includePhotos;
    final pdf = await Isolate.run(() async {
      final assembler = ReportAssembler(
        fonts: fonts,
        strings: strings,
        headerLines: headerLines,
        summaryLines: summaryLines,
        includePhotos: includePhotos,
        includeReceipts: false,
        appendix: false,
      );
      rows.forEach(assembler.add);
      return assembler.build();
    });
    return rasterizer.firstPage(pdf, dpi: dpi);
  }

  static Future<void> cleanExports(Directory dir) async {
    try {
      if (!await dir.exists()) return;
      await for (final e in dir.list()) {
        await e.delete(recursive: true).catchError((_) => e);
      }
    } on FileSystemException {
      return;
    }
  }

  Future<ReportRow> _rowOf(
    Item item,
    ReportOptions options,
    ReportStrings strings, {
    required bool receipts,
  }) async {
    final images = await assets.load(
      item,
      photo: options.includePhotos,
      receipts: receipts,
    );
    final info = warrantyInfoOf(
      item.warrantyEnd,
      options.today,
      expiringSoonDays: options.expiringSoonDays,
    );
    final serial = item.serial;
    final label = strings.statusLabel(info.status);
    return ReportRow(
      name: item.name,
      brandModel: [
        item.brand,
        item.model,
      ].whereType<String>().where((s) => s.isNotEmpty).join(' '),
      serial: serial == null || serial.isEmpty
          ? ''
          : options.maskSerial
          ? maskSerial(serial)
          : serial,
      purchased: item.purchaseDate == null
          ? ''
          : formatDate(item.purchaseDate!, options.locale),
      price: item.price == null
          ? ''
          : formatPrice(
              item.price!.minor,
              item.price!.currency,
              options.locale,
            ),
      status: info.status,
      statusText: info.end == null
          ? label
          : '$label\n${formatDate(info.end!, options.locale)}',
      photo: images.photo,
      receipts: images.receipts,
      skippedBefore: images.skipped,
    );
  }

  List<String> _headerLines(ReportOptions options, ReportStrings strings) {
    final owner = options.ownerName?.trim();
    return [
      fillTemplate(strings.generated, {
        'date': formatDate(options.today, options.locale),
      }),
      if (owner != null && owner.isNotEmpty)
        fillTemplate(strings.owner, {'name': owner}),
    ];
  }

  List<String> _summaryLines(
    List<Item> items,
    ReportOptions options,
    ReportStrings strings,
  ) {
    final active = items.where((i) {
      final s = warrantyInfoOf(
        i.warrantyEnd,
        options.today,
        expiringSoonDays: options.expiringSoonDays,
      ).status;
      return s == WarrantyStatus.active || s == WarrantyStatus.expiringSoon;
    }).length;
    final totals = <String, int>{};
    for (final i in items) {
      final price = i.price;
      if (price != null) {
        totals[price.currency] = (totals[price.currency] ?? 0) + price.minor;
      }
    }
    final byValue = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [
      fillTemplate(strings.summaryItems, {'count': items.length}),
      fillTemplate(strings.summaryActive, {'count': active}),
      for (final e in byValue)
        fillTemplate(strings.summaryValue, {
          'amount': formatPrice(e.value, e.key, options.locale),
        }),
    ];
  }
}

class _Inbox {
  final _queue = <Object?>[];
  Completer<Object?>? _waiting;
  var _closed = false;

  void add(Object? message) {
    final waiting = _waiting;
    if (waiting != null) {
      _waiting = null;
      waiting.complete(message);
    } else {
      _queue.add(message);
    }
  }

  void close() {
    _closed = true;
    final waiting = _waiting;
    _waiting = null;
    waiting?.complete(null);
  }

  Future<Object?> next() {
    if (_queue.isNotEmpty) return Future.value(_queue.removeAt(0));
    if (_closed) return Future.value();
    return (_waiting = Completer<Object?>()).future;
  }
}

class _Job implements ReportJob {
  _Job(this._builder, this._items, this._options, this._strings);

  final InsuranceReportBuilder _builder;
  final List<Item> _items;
  final ReportOptions _options;
  final ReportStrings _strings;
  final _events = StreamController<ReportEvent>();
  final _inbox = _Inbox();
  final _reply = ReceivePort();
  Isolate? _isolate;
  var _cancelled = false;
  var _finished = false;
  String? _path;

  @override
  Stream<ReportEvent> get events => _events.stream;

  @override
  Future<void> cancel() async {
    if (_finished || _cancelled) return;
    _cancelled = true;
    _isolate?.kill(priority: Isolate.immediate);
    _inbox.close();
    _reply.close();
    await _discardFiles();
    unawaited(_events.close());
  }

  Future<void> _discardFiles() async {
    final path = _path;
    if (path == null) return;
    for (final f in [File(path), File('$path.part')]) {
      try {
        if (await f.exists()) await f.delete();
      } on FileSystemException {
        continue;
      }
    }
  }

  Future<void> _end(ReportEvent last) async {
    if (_finished || _cancelled) return;
    _finished = true;
    _isolate?.kill(priority: Isolate.immediate);
    _reply.close();
    if (last is ReportFailed) await _discardFiles();
    _events.add(last);
    unawaited(_events.close());
  }

  Future<void> _run() async {
    try {
      await _execute();
    } catch (e) {
      await _end(ReportFailed(UnknownFailure(e.toString())));
    }
  }

  Future<void> _execute() async {
    if (_items.isEmpty) {
      return _end(const ReportFailed(ValidationFailure('no items')));
    }
    final b = _builder;
    final perItem =
        InsuranceReportBuilder._perItemText +
        (_options.includePhotos || _options.includeReceipts
            ? InsuranceReportBuilder._perItemImages
            : 0);
    final needed = InsuranceReportBuilder._baseBytes + _items.length * perItem;
    try {
      await b.exportsDir.create(recursive: true);
    } on FileSystemException catch (e) {
      return _end(
        ReportFailed(
          isOutOfSpace(e)
              ? const StorageFullFailure('cannot create exports')
              : UnknownFailure(e.toString()),
        ),
      );
    }
    final free = await b.storage.freeBytes(b.exportsDir.path);
    if (free != null && free < needed) {
      return _end(const ReportFailed(StorageFullFailure('not enough space')));
    }
    if (_cancelled) return;

    final fonts = await b.loadFonts();
    final stamp = _options.today;
    _path = p.join(
      b.exportsDir.path,
      'SmartWarranty-${stamp.year}${_two(stamp.month)}${_two(stamp.day)}-'
      '${b.clock().microsecondsSinceEpoch}.pdf',
    );
    _reply.listen(_inbox.add);
    _isolate = await Isolate.spawn(
      reportIsolateMain,
      ReportInit(
        fonts: fonts,
        strings: _strings,
        headerLines: b._headerLines(_options, _strings),
        summaryLines: b._summaryLines(_items, _options, _strings),
        includePhotos: _options.includePhotos,
        includeReceipts: _options.includeReceipts,
        outputPath: _path!,
        replyTo: _reply.sendPort,
      ),
      onError: _reply.sendPort,
      onExit: _reply.sendPort,
    );
    if (_cancelled) {
      _isolate?.kill(priority: Isolate.immediate);
      return;
    }

    final port = await _inbox.next();
    if (_cancelled) return;
    if (port is! SendPort) {
      return _end(const ReportFailed(UnknownFailure('report isolate failed')));
    }
    for (var i = 0; i < _items.length; i++) {
      final row = await b._rowOf(
        _items[i],
        _options,
        _strings,
        receipts: _options.includeReceipts,
      );
      if (_cancelled) return;
      port.send(row);
      final ack = await _inbox.next();
      if (_cancelled) return;
      if (ack is! int) return _failFrom(ack);
      _events.add(ReportProgress(ack, _items.length));
    }
    port.send(const ReportFinish());
    final result = await _inbox.next();
    if (_cancelled) return;
    if (result is ReportWritten) {
      return _end(ReportDone(_path!, result.skipped));
    }
    return _failFrom(result);
  }

  Future<void> _failFrom(Object? message) => _end(
    ReportFailed(switch (message) {
      ReportWriteFailed(storageFull: true, :final message) =>
        StorageFullFailure(message),
      ReportWriteFailed(:final message) => UnknownFailure(message),
      List(:final first) => UnknownFailure('$first'),
      _ => const UnknownFailure('report isolate stopped'),
    }),
  );

  static String _two(int n) => n.toString().padLeft(2, '0');
}
