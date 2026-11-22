import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import 'domain/warranty_status.dart';

final expiringSoonDaysProvider = Provider<int>((ref) {
  final raw = ref.watch(initialSettingsProvider)['expiring_soon_days'];
  final days = int.tryParse(raw ?? '');
  return days != null && days >= 0 ? days : defaultExpiringSoonDays;
});
