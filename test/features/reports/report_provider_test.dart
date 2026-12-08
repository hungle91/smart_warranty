import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/items/application/home_query.dart';
import 'package:smart_warranty/features/reports/domain/report.dart';
import 'package:smart_warranty/features/reports/providers.dart';

class _RecordingReports implements ReportRepository {
  final days = <DateTime>[];

  @override
  Stream<ReportSnapshot> watch({
    required DateTime today,
    required String primaryCurrency,
  }) {
    days.add(today);
    return Stream.value(
      const ReportSnapshot(
        itemCount: 0,
        activeCount: 0,
        totals: [],
        months: [],
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the report moves to the new day when the app returns after midnight',
    () {
      var now = DateTime(2026, 6, 15, 23, 30);
      final reports = _RecordingReports();
      final c = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => now),
          reportRepositoryProvider.overrideWithValue(reports),
          primaryCurrencyProvider.overrideWithValue('VND'),
        ],
      );
      addTearDown(c.dispose);

      c.listen(reportProvider, (_, _) {});
      expect(reports.days, [DateTime.utc(2026, 6, 15)]);

      now = DateTime(2026, 6, 16, 0, 5);
      c
          .read(todayProvider.notifier)
          .didChangeAppLifecycleState(AppLifecycleState.paused);
      c
          .read(todayProvider.notifier)
          .didChangeAppLifecycleState(AppLifecycleState.resumed);

      c.read(reportProvider);
      expect(reports.days.last, DateTime.utc(2026, 6, 16));
    },
  );
}
