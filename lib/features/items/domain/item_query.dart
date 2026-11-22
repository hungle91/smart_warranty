import '../../taxonomy/domain/classifier_choice.dart';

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

class ItemQuery {
  const ItemQuery({
    required this.today,
    required this.expiringSoonDays,
    required this.primaryCurrency,
    this.text = '',
    this.status = StatusFilter.all,
    this.category = ClassifierChoice.any,
    this.room = ClassifierChoice.any,
    this.sort = SortMode.expiry,
  });

  final DateTime today;
  final int expiringSoonDays;
  final String primaryCurrency;
  final String text;
  final StatusFilter status;
  final ClassifierChoice category;
  final ClassifierChoice room;
  final SortMode sort;

  bool get isFiltered =>
      text.trim().isNotEmpty ||
      status != StatusFilter.all ||
      category.narrows ||
      room.narrows;

  @override
  bool operator ==(Object other) =>
      other is ItemQuery &&
      other.today == today &&
      other.expiringSoonDays == expiringSoonDays &&
      other.primaryCurrency == primaryCurrency &&
      other.text == text &&
      other.status == status &&
      other.category == category &&
      other.room == room &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(
    today,
    expiringSoonDays,
    primaryCurrency,
    text,
    status,
    category,
    room,
    sort,
  );
}
