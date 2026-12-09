import 'package:flutter/services.dart';

import '../application/item_form_state.dart';

/// Codes are typed as printed, so autocorrect and suggestions stay off for
/// them. Null for an ordinary text field. A model name keeps its own case
/// ("iPhone 15 Pro").
TextCapitalization? codeCapitalization(ItemField field) => switch (field) {
  ItemField.model => TextCapitalization.none,
  ItemField.serial ||
  ItemField.barcode ||
  ItemField.invoiceNo => TextCapitalization.characters,
  _ => null,
};
