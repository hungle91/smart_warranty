enum StatusFilter { all, expiringSoon, expired }

enum SortMode {
  expiry('expiry'),
  name('name'),
  purchaseDate('purchase_date'),
  price('price');

  const SortMode(this.code);
  final String code;

  static SortMode fromCode(String? code) =>
      values.firstWhere((m) => m.code == code, orElse: () => SortMode.expiry);
}

/// Category or room filter: anything, nothing assigned, or one specific id.
class ClassifierFilter {
  const ClassifierFilter._(this.isActive, this.id);

  static const any = ClassifierFilter._(false, null);
  static const unassigned = ClassifierFilter._(true, null);
  factory ClassifierFilter.only(String id) => ClassifierFilter._(true, id);

  final bool isActive;
  final String? id;

  @override
  bool operator ==(Object other) =>
      other is ClassifierFilter && other.isActive == isActive && other.id == id;

  @override
  int get hashCode => Object.hash(isActive, id);
}

class ItemQuery {
  const ItemQuery({
    required this.today,
    required this.expiringSoonDays,
    this.text = '',
    this.status = StatusFilter.all,
    this.category = ClassifierFilter.any,
    this.room = ClassifierFilter.any,
    this.sort = SortMode.expiry,
  });

  final DateTime today;
  final int expiringSoonDays;
  final String text;
  final StatusFilter status;
  final ClassifierFilter category;
  final ClassifierFilter room;
  final SortMode sort;

  bool get isFiltered =>
      text.trim().isNotEmpty ||
      status != StatusFilter.all ||
      category.isActive ||
      room.isActive;

  @override
  bool operator ==(Object other) =>
      other is ItemQuery &&
      other.today == today &&
      other.expiringSoonDays == expiringSoonDays &&
      other.text == text &&
      other.status == status &&
      other.category == category &&
      other.room == room &&
      other.sort == sort;

  @override
  int get hashCode =>
      Object.hash(today, expiringSoonDays, text, status, category, room, sort);
}
