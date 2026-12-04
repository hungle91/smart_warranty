import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../attachments/providers.dart';
import '../household/providers.dart';
import '../items/providers.dart';
import '../reminders/providers.dart';
import '../reports/providers.dart';
import '../taxonomy/domain/classifier.dart';
import '../taxonomy/providers.dart';
import '../warranty/providers.dart';
import 'application/csv_export_service.dart';
import 'application/csv_import_service.dart';
import 'data/system_csv_file_picker.dart';
import 'domain/csv_exporter.dart';
import 'domain/csv_file_picker.dart';

final csvFilePickerProvider = Provider<CsvFilePicker>(
  (ref) => const SystemCsvFilePicker(),
);

final csvImporterProvider = Provider<CsvImporter>(
  (ref) => CsvImportService(
    db: ref.watch(appDatabaseProvider),
    items: ref.watch(itemRepositoryProvider),
    categories: ref.watch(
      classifierRepositoryProvider(ClassifierKind.category),
    ),
    rooms: ref.watch(classifierRepositoryProvider(ClassifierKind.room)),
    members: ref.watch(memberRepositoryProvider),
    crypto: ref.watch(cryptoServiceProvider),
    openFailure: ref.watch(openFailureProvider),
    reminders: ref.watch(reminderSyncProvider),
    clock: ref.watch(clockProvider),
  ),
);

final csvExporterProvider = Provider<CsvExporter>((ref) => const CsvExporter());

final csvExportServiceProvider = Provider<CsvExportService>(
  (ref) => CsvExportService(
    items: ref.watch(itemRepositoryProvider),
    categories: ref.watch(
      classifierRepositoryProvider(ClassifierKind.category),
    ),
    rooms: ref.watch(classifierRepositoryProvider(ClassifierKind.room)),
    members: ref.watch(memberRepositoryProvider),
    exporter: ref.watch(csvExporterProvider),
    dir: ref.watch(reportExportsDirProvider),
    sharer: ref.watch(fileSharerProvider),
    clock: ref.watch(clockProvider),
    expiringSoonDays: () => ref.read(expiringSoonDaysProvider),
  ),
);
