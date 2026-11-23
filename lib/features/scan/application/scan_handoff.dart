import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../attachments/domain/attachment_picker.dart';

/// The photo or PDF the Quick Add sheet picked, waiting for the new-item form
/// that `/item/new?source=scan` opens.
class ScanHandoff extends Notifier<PickedInput?> {
  @override
  PickedInput? build() => null;

  void put(PickedInput input) => state = input;

  PickedInput? take() {
    final input = state;
    state = null;
    return input;
  }
}
