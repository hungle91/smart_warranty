import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../attachments/domain/attachment_picker.dart';
import '../../items/application/item_form_state.dart';

/// What the new-item form or the review screen starts from: a picked receipt
/// or form values already filled.
class ScanCapture {
  const ScanCapture({this.input, this.values, this.more = const []});

  final PickedInput? input;
  final ItemFormValues? values;

  /// Further files of the same purchase, attached but not read by OCR.
  final List<InputReader> more;
}

/// Filled by the Quick Add sheet and the review page, emptied by the page
/// that opens next.
class ScanHandoff extends Notifier<ScanCapture?> {
  @override
  ScanCapture? build() => null;

  void put(
    PickedInput input, {
    ItemFormValues? values,
    List<InputReader> more = const [],
  }) => state = ScanCapture(input: input, values: values, more: more);

  ScanCapture? take() {
    final capture = state;
    state = null;
    return capture;
  }
}
