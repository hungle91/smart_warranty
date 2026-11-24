import 'dart:io';
import 'dart:isolate';

import '../domain/insurance_report.dart';
import 'report_assembler.dart';

class ReportInit {
  const ReportInit({
    required this.fonts,
    required this.strings,
    required this.headerLines,
    required this.summaryLines,
    required this.includePhotos,
    required this.includeReceipts,
    required this.outputPath,
    required this.replyTo,
  });

  final ReportFonts fonts;
  final ReportStrings strings;
  final List<String> headerLines;
  final List<String> summaryLines;
  final bool includePhotos;
  final bool includeReceipts;
  final String outputPath;
  final SendPort replyTo;
}

class ReportFinish {
  const ReportFinish();
}

class ReportWritten {
  const ReportWritten(this.skipped);

  final int skipped;
}

class ReportWriteFailed {
  const ReportWriteFailed({required this.storageFull, required this.message});

  final bool storageFull;
  final String message;
}

const _noSpaceCodes = {28, 112};

bool isOutOfSpace(Object e) =>
    e is FileSystemException && _noSpaceCodes.contains(e.osError?.errorCode);

/// Entry point of the report isolate: replies with its command port, then
/// answers each [ReportRow] with the number of rows done so far.
Future<void> reportIsolateMain(ReportInit init) async {
  final commands = ReceivePort();
  init.replyTo.send(commands.sendPort);
  final assembler = ReportAssembler(
    fonts: init.fonts,
    strings: init.strings,
    headerLines: init.headerLines,
    summaryLines: init.summaryLines,
    includePhotos: init.includePhotos,
    includeReceipts: init.includeReceipts,
  );
  var done = 0;
  await for (final msg in commands) {
    if (msg is ReportRow) {
      assembler.add(msg);
      init.replyTo.send(++done);
    } else if (msg is ReportFinish) {
      init.replyTo.send(await _write(assembler, init.outputPath));
      commands.close();
    }
  }
}

Future<Object> _write(ReportAssembler assembler, String path) async {
  final part = File('$path.part');
  try {
    final bytes = await assembler.build();
    await part.writeAsBytes(bytes, flush: true);
    await part.rename(path);
    return ReportWritten(assembler.skipped);
  } catch (e) {
    try {
      if (await part.exists()) await part.delete();
    } on FileSystemException {
      // The caller removes whatever is left.
    }
    return ReportWriteFailed(
      storageFull: isOutOfSpace(e),
      message: e.toString(),
    );
  }
}
