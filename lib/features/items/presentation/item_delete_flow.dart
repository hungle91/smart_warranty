import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/undo_delete.dart';
import '../application/item_use_cases.dart';
import '../domain/item.dart';

Future<bool> deleteItemWithUndo(
  BuildContext context,
  Item item, {
  required DeleteItem delete,
  required RestoreItem restore,
}) => deleteWithUndo(
  context,
  name: item.name,
  delete: () => delete(item.id),
  restore: () => restore(item.id),
);
