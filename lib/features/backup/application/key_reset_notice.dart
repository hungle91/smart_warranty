import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/settings_store.dart';

/// Whether Home should suggest a restore after a key reset. A successful
/// restore removes the notice; dismissing it keeps it off.
final keyResetNoticeProvider =
    AsyncNotifierProvider.autoDispose<KeyResetNoticeController, bool>(
      KeyResetNoticeController.new,
    );

class KeyResetNoticeController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async =>
      await ref.watch(settingsStoreProvider).read(keyResetNoticeKey) == 'true';

  Future<void> dismiss() async {
    state = const AsyncData(false);
    await ref.read(settingsStoreProvider).write(keyResetNoticeKey, 'false');
  }
}
