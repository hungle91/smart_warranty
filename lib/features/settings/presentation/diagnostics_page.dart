import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/widgets/delayed_progress.dart';
import '../../../core/widgets/error_state.dart';
import '../application/diagnostics.dart';

String formatBytes(int bytes, [String? locale]) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB'];
  var value = bytes / 1024;
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final number = NumberFormat.decimalPatternDigits(
    locale: locale,
    decimalDigits: 1,
  ).format(value);
  return '$number ${units[unit]}';
}

class DiagnosticsPage extends ConsumerWidget {
  const DiagnosticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final data = ref.watch(diagnosticsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.diagnosticsTitle)),
      body: data.when(
        loading: () => const DelayedProgress(),
        error: (_, _) =>
            ErrorState(onRetry: () => ref.invalidate(diagnosticsProvider)),
        data: (d) {
          Widget errorTile(String title, ErrorStamp? error) => ListTile(
            title: Text(title),
            subtitle: Text(
              error == null
                  ? l.diagnosticsNone
                  : '${error.type} · ${DateFormat.yMd(locale).add_Hm().format(error.at)}',
            ),
          );
          return ListView(
            children: [
              ListTile(
                title: Text(l.diagnosticsScheduled),
                subtitle: Text('${d.scheduledReminders}'),
              ),
              errorTile(l.diagnosticsSchedulerError, d.lastSchedulerError),
              errorTile(l.diagnosticsAppError, d.lastAppError),
              errorTile(l.diagnosticsAutoBackupError, d.autoBackupError),
              ListTile(
                title: Text(l.diagnosticsDataSize),
                subtitle: Text(formatBytes(d.dataBytes, locale)),
              ),
            ],
          );
        },
      ),
    );
  }
}
