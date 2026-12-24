import '../../items/domain/coverage.dart';
import '../../items/domain/dates.dart';
import '../../items/domain/item.dart';

/// Whether the item's own warranty still runs on [today], its last day
/// included.
bool ownWarrantyCovers(Item item, DateTime today) {
  final end = item.warrantyEnd;
  return end != null && toEpochDay(end) >= toEpochDay(today);
}

/// The coverage of [kind] that is active on [today] and ends last.
Coverage? activeCoverageOf(Item item, CoverageKind kind, DateTime today) {
  final day = toEpochDay(today);
  Coverage? best;
  for (final c in item.coverages) {
    if (c.kind != kind ||
        toEpochDay(c.start) > day ||
        toEpochDay(c.end) < day) {
      continue;
    }
    if (best == null || c.end.isAfter(best.end)) best = c;
  }
  return best;
}
