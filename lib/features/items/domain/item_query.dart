import '../../taxonomy/domain/classifier_choice.dart';
import 'dates.dart';
import 'item_health.dart';

enum StatusFilter { all, active, expiringSoon, expired }

/// How long an expired item still counts as needing attention.
const attentionGraceDays = 30;

/// The groups of the expiry order, in the order they are listed.
enum ExpiryGroup {
  /// Expiring soon, or expired within the last [attentionGraceDays] days.
  attention,
  active,
  noDate,

  /// Expired more than [attentionGraceDays] days ago.
  expired,
}

/// Mirrors the SQL of the expiry order in the item repository.
ExpiryGroup expiryGroupOf(DateTime? end, DateTime today, int soonDays) {
  if (end == null) return ExpiryGroup.noDate;
  final days = toEpochDay(end) - toEpochDay(today);
  if (days > soonDays) return ExpiryGroup.active;
  if (days >= -attentionGraceDays) return ExpiryGroup.attention;
  return ExpiryGroup.expired;
}

/// Counts for the home overview, computed over every item that is not deleted.
class ItemSummary {
  const ItemSummary({
    this.total = 0,
    this.active = 0,
    this.expiringSoon = 0,
    this.expired = 0,
    this.values = const [],
  });

  final int total;
  final int active;
  final int expiringSoon;
  final int expired;

  /// Items with a warranty date: what the overview ring divides up.
  int get tracked => active + expiringSoon + expired;

  /// Still covered, expiring soon included: what Reports counts too.
  int get inWarranty => active + expiringSoon;

  /// One total per currency with priced items, ordered by [orderCurrencyTotals].
  final List<CurrencyTotal> values;
}

class CurrencyTotal {
  const CurrencyTotal(this.currency, this.count, this.minor);

  final String currency;

  /// Priced items in this currency.
  final int count;
  final int minor;
}

/// The primary currency first, then the others by item count, most first.
List<CurrencyTotal> orderCurrencyTotals(
  Iterable<CurrencyTotal> totals,
  String primary,
) {
  int rank(CurrencyTotal t) => t.currency == primary ? 0 : 1;
  return totals.toList()..sort(
    (a, b) => rank(a) != rank(b)
        ? rank(a) - rank(b)
        : b.count != a.count
        ? b.count - a.count
        : a.currency.compareTo(b.currency),
  );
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
    this.responsible = ClassifierChoice.any,
    this.missing,
    this.sort = SortMode.expiry,
  });

  final DateTime today;
  final int expiringSoonDays;
  final String primaryCurrency;
  final String text;
  final StatusFilter status;
  final ClassifierChoice category;
  final ClassifierChoice room;
  final ClassifierChoice responsible;
  final MissingInfo? missing;
  final SortMode sort;

  bool get isFiltered =>
      text.trim().isNotEmpty ||
      status != StatusFilter.all ||
      category.narrows ||
      room.narrows ||
      responsible.narrows ||
      missing != null;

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
      other.responsible == responsible &&
      other.missing == missing &&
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
    responsible,
    missing,
    sort,
  );
}
