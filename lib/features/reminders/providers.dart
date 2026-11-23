import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'data/drift_reminder_sync.dart';
import 'domain/reminder_sync.dart';

final reminderSyncProvider = Provider<ReminderSync>(
  (ref) => DriftReminderSync(
    ref.watch(appDatabaseProvider),
    ref.watch(clockProvider),
  ),
);
