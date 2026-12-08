import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/core/providers.dart';
import 'package:smart_warranty/features/lock/application/lock_controller.dart';
import 'package:smart_warranty/features/lock/providers.dart';
import 'package:smart_warranty/features/reminders/providers.dart';

import '../../support/fakes.dart';
import '../../support/lock_fakes.dart';

void main() {
  late FakeAuthGateway auth;
  late DateTime now;
  late ProviderContainer container;

  LockController controller() =>
      container.read(lockControllerProvider.notifier);
  bool locked() => container.read(lockControllerProvider).locked;

  void setUpLock({int timeoutSec = 60}) {
    auth = FakeAuthGateway();
    now = DateTime(2026, 6, 15, 9);
    container = ProviderContainer(
      overrides: [
        initialSettingsProvider.overrideWithValue({
          'app_lock_enabled': 'true',
          'lock_timeout_sec': '$timeoutSec',
        }),
        settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
        authGatewayProvider.overrideWithValue(auth),
        secureWindowProvider.overrideWithValue(FakeSecureWindow()),
        clockProvider.overrideWithValue(() => now),
        rescheduleNotificationsProvider.overrideWithValue(() async {}),
      ],
    );
    addTearDown(container.dispose);
  }

  void lifecycle(List<AppLifecycleState> states) {
    for (final st in states) {
      controller().onLifecycle(st);
    }
  }

  void leave() => lifecycle([
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]);

  void comeBack() => lifecycle([
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]);

  /// Asks to turn the lock off, opens the prompt's PIN screen (which pauses
  /// the app), stays away for [away] and ends the prompt with [passed]. The
  /// result and the app's return reach the controller in either order.
  Future<void> confirmAndLeave({
    required bool passed,
    required Duration away,
    required bool resultFirst,
  }) async {
    final gate = Completer<void>();
    auth
      ..gate = gate
      ..result = passed;
    final asking = controller().confirm('turn off');
    leave();
    now = now.add(away);
    if (!resultFirst) comeBack();
    gate.complete();
    await asking;
    if (resultFirst) comeBack();
  }

  for (final resultFirst in [true, false]) {
    final order = resultFirst ? 'result first' : 'return first';

    group(order, () {
      test('a failed prompt after a long time away locks', () async {
        setUpLock();
        await _unlockFirst(controller, auth);
        await confirmAndLeave(
          passed: false,
          away: const Duration(hours: 1),
          resultFirst: resultFirst,
        );
        expect(locked(), isTrue);
      });

      test('a passed prompt after a long time away does not lock', () async {
        setUpLock();
        await _unlockFirst(controller, auth);
        await confirmAndLeave(
          passed: true,
          away: const Duration(hours: 1),
          resultFirst: resultFirst,
        );
        expect(locked(), isFalse);
      });

      test('a failed prompt within the timeout does not lock', () async {
        setUpLock();
        await _unlockFirst(controller, auth);
        await confirmAndLeave(
          passed: false,
          away: const Duration(seconds: 30),
          resultFirst: resultFirst,
        );
        expect(locked(), isFalse);
      });

      test('"immediately": a cancelled PIN screen locks', () async {
        setUpLock(timeoutSec: 0);
        await _unlockFirst(controller, auth);
        await confirmAndLeave(
          passed: false,
          away: const Duration(seconds: 5),
          resultFirst: resultFirst,
        );
        expect(locked(), isTrue);
      });

      test('"immediately": a passed PIN screen does not lock', () async {
        setUpLock(timeoutSec: 0);
        await _unlockFirst(controller, auth);
        await confirmAndLeave(
          passed: true,
          away: const Duration(seconds: 5),
          resultFirst: resultFirst,
        );
        expect(locked(), isFalse);
      });
    });
  }

  test(
    '"immediately": the PIN screen alone does not lock mid-prompt',
    () async {
      setUpLock(timeoutSec: 0);
      await _unlockFirst(controller, auth);
      final gate = Completer<void>();
      auth.gate = gate;
      final asking = controller().confirm('turn off');
      leave();
      expect(locked(), isFalse);
      gate.complete();
      await asking;
    },
  );

  test('a failed prompt leaves no old pause behind', () async {
    setUpLock();
    await _unlockFirst(controller, auth);
    await confirmAndLeave(
      passed: false,
      away: const Duration(seconds: 30),
      resultFirst: true,
    );
    now = now.add(const Duration(minutes: 10));
    leave();
    now = now.add(const Duration(seconds: 30));
    comeBack();
    expect(locked(), isFalse);
  });
}

Future<void> _unlockFirst(
  LockController Function() controller,
  FakeAuthGateway auth,
) async {
  auth.result = true;
  expect(await controller().unlock('open'), isTrue);
}
