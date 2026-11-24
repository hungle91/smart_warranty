import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../attachments/domain/attachment_picker.dart';
import '../../items/application/item_form_state.dart';

/// A picked receipt, plus the fields the review screen already filled when it
/// hands over to the full form.
class ScanCapture {
  const ScanCapture(this.input, {this.values});

  final PickedInput input;
  final ItemFormValues? values;
}

/// The photo or PDF the Quick Add sheet picked, waiting for the review screen
/// (`/item/scan-review`) or the new-item form (`/item/new?source=scan`).
class ScanHandoff extends Notifier<ScanCapture?> {
  @override
  ScanCapture? build() => null;

  void put(PickedInput input, {ItemFormValues? values}) =>
      state = ScanCapture(input, values: values);

  ScanCapture? take() {
    final capture = state;
    state = null;
    return capture;
  }
}
