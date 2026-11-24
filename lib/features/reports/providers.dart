import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'data/drift_report_repository.dart';
import 'domain/report.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => DriftReportRepository(ref.watch(appDatabaseProvider)),
);

final reportProvider = StreamProvider.autoDispose<ReportSnapshot>(
  (ref) => ref
      .watch(reportRepositoryProvider)
      .watch(today: ref.watch(clockProvider)()),
);
