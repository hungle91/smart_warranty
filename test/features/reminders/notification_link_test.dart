import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/reminders/domain/notification_link.dart';

void main() {
  const id = '0f8fad5b-d9cb-469f-a165-70867728950e';
  final reminder = Uri.encodeQueryComponent('warranty:$id:7');

  Future<bool> exists(String _) async => true;
  Future<bool> gone(String _) async => false;

  test('item payload carries the item and reminder ids', () {
    final link = parseNotificationPayload('sw://item/$id?r=$reminder');
    expect(link, isA<ItemLink>());
    expect((link as ItemLink).itemId, id);
    expect(link.reminderId, 'warranty:$id:7');
  });

  test(
    'a malformed reminder id is dropped, a malformed item id is refused',
    () {
      expect(
        (parseNotificationPayload(
          'sw://item/$id?r=oops',
        ) as ItemLink).reminderId,
        isNull,
      );
      expect(parseNotificationPayload('sw://item/not-an-id'), isNull);
      expect(parseNotificationPayload('sw://item/${id.toUpperCase()}'), isNull);
      expect(parseNotificationPayload('sw://item/$id/extra'), isNull);
      expect(parseNotificationPayload('https://item/$id'), isNull);
      expect(parseNotificationPayload(null), isNull);
    },
  );

  test('routes keep Home underneath the item', () async {
    expect(await notificationRoutes('sw://item/$id', exists), [
      '/',
      '/item/$id',
    ]);
  });

  test('bad ids and missing items go Home, reminders opens its tab', () async {
    expect(await notificationRoutes('sw://item/xyz', exists), ['/']);
    expect(await notificationRoutes('sw://item/$id', gone), ['/']);
    expect(await notificationRoutes(null, exists), ['/']);
    expect(await notificationRoutes('sw://reminders', gone), ['/reminders']);
  });

  test('the monthly digest opens Home', () async {
    expect(parseNotificationPayload('sw://home'), isA<HomeLink>());
    expect(await notificationRoutes('sw://home', gone), ['/']);
  });

  test('a custom reminder id is accepted', () {
    final link = parseNotificationPayload(
      'sw://item/$id?r=${Uri.encodeQueryComponent('custom:$id')}',
    ) as ItemLink;
    expect(link.reminderId, 'custom:$id');
  });
}
