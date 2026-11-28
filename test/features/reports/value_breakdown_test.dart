import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/reports/domain/report.dart';

GroupTotal _g(
  String? id,
  int minor, {
  String currency = 'VND',
  int count = 1,
}) => GroupTotal(
  id: id,
  name: id,
  currency: currency,
  minor: minor,
  count: count,
);

void main() {
  test('nothing priced gives no currency and no bars', () {
    final b = valueBreakdown(const [], 'VND');
    expect(b.currency, isNull);
    expect(b.bars, isEmpty);
    expect(b.otherCurrencyItems, 0);
  });

  test('primary currency only; other currencies counted, not shown', () {
    final b = valueBreakdown([
      _g('a', 100),
      _g('b', 300, count: 2),
      _g('a', 999, currency: 'USD', count: 3),
    ], 'VND');
    expect(b.currency, 'VND');
    expect(b.bars, const [
      GroupBar(id: 'b', name: 'b', minor: 300, count: 2),
      GroupBar(id: 'a', name: 'a', minor: 100, count: 1),
    ]);
    expect(b.otherCurrencyItems, 3);
  });

  test('falls back to the currency with most items', () {
    final b = valueBreakdown([
      _g('a', 5, currency: 'USD', count: 1),
      _g('b', 1, currency: 'EUR', count: 2),
    ], 'VND');
    expect(b.currency, 'EUR');
    expect(b.otherCurrencyItems, 1);
  });

  test('six groups all show: one left over keeps its name', () {
    final b = valueBreakdown([
      for (var i = 1; i <= 6; i++) _g('g$i', i),
    ], 'VND');
    expect(b.bars.length, 6);
    expect(b.bars.whereType<RestBar>(), isEmpty);
    expect((b.bars.last as GroupBar).id, 'g1');
  });

  test('top five, the rest folded, unassigned last', () {
    final b = valueBreakdown([
      for (var i = 1; i <= 7; i++) _g('g$i', i * 10, count: i),
      _g(null, 1000, count: 4),
    ], 'VND');
    expect(b.bars.length, 7);
    expect((b.bars.first as GroupBar).id, 'g7');
    expect(b.bars[5], const RestBar(groups: 2, minor: 30, count: 3));
    expect(b.bars.last, const UnassignedBar(minor: 1000, count: 4));
  });
}
