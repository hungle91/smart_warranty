import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/reminders/providers.dart';
import 'package:smart_warranty/features/settings/providers.dart';

import '../../support/fakes.dart';

void main() {
  test('a new language reschedules notifications in it', () async {
    final store = FakeSettingsStore();
    var runs = 0;
    final container = ProviderContainer(
      overrides: [
        initialSettingsProvider.overrideWithValue(const {}),
        settingsStoreProvider.overrideWithValue(store),
        rescheduleNotificationsProvider.overrideWithValue(() async => runs++),
      ],
    );
    addTearDown(container.dispose);

    await container.read(localeChoiceProvider.notifier).set('ja');

    expect(container.read(localeChoiceProvider), 'ja');
    expect(store.written.values, ['ja']);
    expect(runs, 1);
  });
}
