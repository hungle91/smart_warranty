import '../../taxonomy/domain/classifier_choice.dart';

enum StatusFilter {
  all,
  active,
  expiringSoon,
  expired,

  /// Expiring soon, or expired within the last [attentionGraceDays] days.
  attention,
}

const attentionGraceDays = 30;

/// Counts for the home overview, computed over every item that is not deleted.
class ItemSummary {
  const ItemSummary({
    this.total = 0,
    this.active = 0,
    this.expiringSoon = 0,
    this.expired = 0,
    this.valueMinor = 0,
    this.otherCurrencies = 0,
  });

  final int total;
  final int active;
  final int expiringSoon;
  final int expired;

  /// Items with a warranty date: what the overview ring divides up.
  int get tracked => active + expiringSoon + expired;

  /// Sum of the prices in the primary currency only.
  final int valueMinor;

  /// How many other currencies have priced items (their sums are not added).
  final int otherCurrencies;
}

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
    this.limit,
  });

  final DateTime today;
  final int expiringSoonDays;
  final String primaryCurrency;
  final String text;
  final StatusFilter status;
  final ClassifierChoice category;
  final ClassifierChoice room;
  final SortMode sort;
  final int? limit;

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
      other.sort == sort &&
      other.limit == limit;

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
    limit,
  );
}
