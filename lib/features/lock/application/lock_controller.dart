import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/settings_store.dart';
import '../../reminders/providers.dart';
import '../providers.dart';
import 'lock_ports.dart';

const lockTimeoutKey = 'lock_timeout_sec';
const defaultLockTimeoutSec = 60;

class LockState {
  const LockState({
    required this.enabled,
    required this.timeoutSec,
    required this.locked,
    this.turnedOffNoScreenLock = false,
  });

  final bool enabled;
  final int timeoutSec;
  final bool locked;

  /// The lock turned itself off because the phone lost its screen lock; the
  /// user still has to be told.
  final bool turnedOffNoScreenLock;

  LockState copyWith({
    bool? enabled,
    int? timeoutSec,
    bool? locked,
    bool? turnedOffNoScreenLock,
  }) => LockState(
    enabled: enabled ?? this.enabled,
    timeoutSec: timeoutSec ?? this.timeoutSec,
    locked: locked ?? this.locked,
    turnedOffNoScreenLock: turnedOffNoScreenLock ?? this.turnedOffNoScreenLock,
  );
}

class LockController extends Notifier<LockState> {
  DateTime? _pausedAt;
  var _authenticating = false;

  @override
  LockState build() {
    final settings = ref.read(initialSettingsProvider);
    final enabled = settings[appLockEnabledKey] == 'true';
    return LockState(
      enabled: enabled,
      timeoutSec:
          int.tryParse(settings[lockTimeoutKey] ?? '') ?? defaultLockTimeoutSec,
      locked: enabled,
    );
  }

  /// Asks the device owner to prove themselves. The system prompt takes the
  /// app out of the foreground, which must not count as going to background.
  Future<AuthResult> confirm(String reason) async {
    if (_authenticating) return AuthResult.failed;
    _authenticating = true;
    try {
      return await ref.read(authGatewayProvider).authenticate(reason);
    } finally {
      _authenticating = false;
      _pausedAt = null;
    }
  }

  Future<bool> unlock(String reason) async {
    if (!state.locked) return true;
    switch (await confirm(reason)) {
      case AuthResult.failed:
        return false;
      case AuthResult.noCredentials:
        // Removing the screen lock needs its PIN, so whoever did it owns the
        // phone; staying locked would only shut the owner out.
        await disable();
        state = state.copyWith(turnedOffNoScreenLock: true);
      case AuthResult.ok:
        state = state.copyWith(locked: false);
    }
    final link = ref.read(pendingLinkProvider.notifier).take();
    if (link != null) await ref.read(linkOpenerProvider)(link);
    return true;
  }

  void onLifecycle(AppLifecycleState next) {
    if (!state.enabled || _authenticating) return;
    if (next == AppLifecycleState.paused) {
      if (!state.locked) _pausedAt = ref.read(clockProvider)();
    } else if (next == AppLifecycleState.resumed) {
      final at = _pausedAt;
      _pausedAt = null;
      if (at == null) return;
      final away = ref.read(clockProvider)().difference(at);
      if (away.inSeconds >= state.timeoutSec) {
        state = state.copyWith(locked: true);
      }
    }
  }

  Future<void> enable(int timeoutSec) async {
    final store = ref.read(settingsStoreProvider);
    await store.write(lockTimeoutKey, '$timeoutSec');
    await store.write(appLockEnabledKey, 'true');
    state = LockState(enabled: true, timeoutSec: timeoutSec, locked: false);
    await _applyEnabled(true);
  }

  Future<void> disable() async {
    await ref.read(settingsStoreProvider).write(appLockEnabledKey, 'false');
    state = state.copyWith(enabled: false, locked: false);
    await _applyEnabled(false);
  }

  void clearTurnedOffNotice() =>
      state = state.copyWith(turnedOffNoScreenLock: false);

  Future<void> setTimeout(int timeoutSec) async {
    await ref.read(settingsStoreProvider).write(lockTimeoutKey, '$timeoutSec');
    state = state.copyWith(timeoutSec: timeoutSec);
  }

  Future<void> _applyEnabled(bool on) async {
    await ref.read(secureWindowProvider).setSecure(on);
    try {
      await ref.read(rescheduleNotificationsProvider)();
    } on Object {
      // The daily job and the next foreground run schedule again.
    }
  }
}
