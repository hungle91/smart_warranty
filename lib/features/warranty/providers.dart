import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'domain/warranty_status.dart';

final expiringSoonDaysProvider =
    NotifierProvider<ExpiringSoonDaysController, int>(
      ExpiringSoonDaysController.new,
    );

class ExpiringSoonDaysController extends Notifier<int> {
  static const settingKey = 'expiring_soon_days';
  static const options = [7, 14, 30, 60, 90];
  static const minDays = 1;
  static const maxDays = 365;

  @override
  int build() {
    final days = int.tryParse(
      ref.read(initialSettingsProvider)[settingKey] ?? '',
    );
    return days != null && days >= minDays && days <= maxDays
        ? days
        : defaultExpiringSoonDays;
  }

  Future<void> set(int days) async {
    state = days;
    try {
      await ref.read(settingsStoreProvider).write(settingKey, '$days');
    } on Object {
      // The threshold still applies for this session if saving it fails.
    }
  }
}
