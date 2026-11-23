import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'application/reminder_sync.dart';

final reminderSyncProvider = Provider<ReminderSync>(
  (ref) =>
      ReminderSync(ref.watch(appDatabaseProvider), ref.watch(clockProvider)),
);
