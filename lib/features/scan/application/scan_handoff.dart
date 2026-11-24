import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../attachments/domain/attachment_picker.dart';
import '../../items/application/item_form_state.dart';

/// What the new-item form or the review screen starts from: a picked receipt,
/// form values already filled, or a scanned code with its serial suggestion.
class ScanCapture {
  const ScanCapture({this.input, this.values, this.suggestedSerial});

  final PickedInput? input;
  final ItemFormValues? values;
  final String? suggestedSerial;
}

/// Filled by the Quick Add sheet and the code scanner, emptied by the page
/// that opens next.
class ScanHandoff extends Notifier<ScanCapture?> {
  @override
  ScanCapture? build() => null;

  void put(PickedInput input, {ItemFormValues? values}) =>
      state = ScanCapture(input: input, values: values);

  void putCode(ItemFormValues values, {String? suggestedSerial}) =>
      state = ScanCapture(values: values, suggestedSerial: suggestedSerial);

  ScanCapture? take() {
    final capture = state;
    state = null;
    return capture;
  }
}
