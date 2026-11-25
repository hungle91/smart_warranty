import '../../core/analytics/providers.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/default_currency.dart';
import '../../core/providers.dart';

const onboardingDoneKey = 'onboarding_done';

final onboardingDoneProvider = NotifierProvider<OnboardingController, bool>(
  OnboardingController.new,
);

class OnboardingController extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(initialSettingsProvider)[onboardingDoneKey] == 'true';

  /// Saves the currency as it stands, so a later locale change leaves it alone.
  Future<void> complete() async {
    await ref
        .read(defaultCurrencyProvider.notifier)
        .set(ref.read(defaultCurrencyProvider));
    try {
      await ref.read(settingsStoreProvider).write(onboardingDoneKey, 'true');
    } on Object {
      // Onboarding is skipped for this session; it shows again next launch.
    }
    state = true;
    ref.read(analyticsProvider).onboardingCompleted();
  }
}
