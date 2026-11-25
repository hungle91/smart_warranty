import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';
import '../providers.dart';
import 'analytics_hub.dart';
import 'analytics_service.dart';
import 'firebase_analytics_gateway.dart';

const analyticsOptInKey = 'analytics_opt_in';

/// Overridden in bootstrap. The default never initialises Firebase unless
/// opt-in is switched on.
final analyticsHubProvider = Provider<AnalyticsHub>(
  (ref) => AnalyticsHub(
    gateway: FirebaseAnalyticsGateway(),
    schemaVersion: AppDatabase.latestSchemaVersion,
  ),
);

final analyticsProvider = Provider<AnalyticsService>(
  (ref) => ref.watch(analyticsHubProvider),
);

/// Set by the scan flows, read and reset when the new item is saved.
final pendingItemSourceProvider =
    NotifierProvider<PendingItemSource, ItemSource>(PendingItemSource.new);

class PendingItemSource extends Notifier<ItemSource> {
  @override
  ItemSource build() => ItemSource.manual;

  void set(ItemSource source) => state = source;

  ItemSource take() {
    final source = state;
    state = ItemSource.manual;
    return source;
  }
}

final analyticsOptInProvider = NotifierProvider<AnalyticsOptIn, bool>(
  AnalyticsOptIn.new,
);

class AnalyticsOptIn extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(initialSettingsProvider)[analyticsOptInKey] == 'true';

  Future<void> set(bool value) async {
    state = value;
    try {
      await ref.read(settingsStoreProvider).write(analyticsOptInKey, '$value');
    } on Object {
      // The choice still applies for this session.
    }
    await ref.read(analyticsHubProvider).setOptIn(value);
  }
}
