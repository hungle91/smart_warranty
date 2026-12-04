import 'item.dart';

/// Copies the item's data. Identity, serial, timestamps and revision are not
/// carried over; attachments live in their own table and are not copied either.
Item cloneItem(Item item, String name) => Item(
  id: '',
  name: name,
  categoryId: item.categoryId,
  roomId: item.roomId,
  responsibleMemberId: item.responsibleMemberId,
  brand: item.brand,
  model: item.model,
  barcode: item.barcode,
  purchaseDate: item.purchaseDate,
  price: item.price,
  retailer: item.retailer,
  invoiceNo: item.invoiceNo,
  warranty: item.warranty,
  notes: item.notes,
  remindersEnabled: item.remindersEnabled,
  reminderOffsetsOverride: item.reminderOffsetsOverride,
);
