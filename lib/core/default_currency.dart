import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'utils/money_format.dart';

const currencyKey = 'currency';

/// The device locale, as a tag intl understands (`vi_VN`).
final deviceLocaleProvider = Provider<String>(
  (ref) => PlatformDispatcher.instance.locale.toString(),
);

final defaultCurrencyProvider =
    NotifierProvider<DefaultCurrencyController, String>(
      DefaultCurrencyController.new,
    );

class DefaultCurrencyController extends Notifier<String> {
  @override
  String build() => defaultCurrency(
    ref.read(deviceLocaleProvider),
    ref.read(initialSettingsProvider)[currencyKey],
  );

  Future<void> set(String code) async {
    if (!currencyDigits.containsKey(code)) return;
    state = code;
    try {
      await ref.read(settingsStoreProvider).write(currencyKey, code);
    } on Object {
      // The choice still applies for this session.
    }
  }
}
