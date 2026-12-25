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

  test('the notice of failing automatic backups opens their page', () async {
    expect(parseNotificationPayload('sw://backup/auto'), isA<AutoBackupLink>());
    expect(parseNotificationPayload('sw://backup'), isA<BackupLink>());
    expect(
      await notificationRoutes('sw://backup/auto', gone, isCovered: gone),
      ['/settings/auto-backup'],
    );
  });

  test('routes keep Home underneath the item', () async {
    expect(await notificationRoutes('sw://item/$id', exists, isCovered: gone), [
      '/',
      '/item/$id',
    ]);
  });

  test(
    'a warranty reminder opens the check-up while the item is covered',
    () async {
      final payload = 'sw://item/$id?r=$reminder';
      expect(await notificationRoutes(payload, exists, isCovered: exists), [
        '/',
        '/item/$id',
        '/item/$id/checkup',
      ]);
      expect(await notificationRoutes(payload, exists, isCovered: gone), [
        '/',
        '/item/$id',
      ]);
      expect(await notificationRoutes(payload, gone, isCovered: exists), ['/']);
      for (final other in ['custom:$id', 'return:$id:3']) {
        expect(
          await notificationRoutes(
            'sw://item/$id?r=${Uri.encodeQueryComponent(other)}',
            exists,
            isCovered: exists,
          ),
          ['/', '/item/$id'],
        );
      }
    },
  );

  test('bad ids and missing items go Home, reminders opens its tab', () async {
    expect(await notificationRoutes('sw://item/xyz', exists, isCovered: gone), [
      '/',
    ]);
    expect(await notificationRoutes('sw://item/$id', gone, isCovered: gone), [
      '/',
    ]);
    expect(await notificationRoutes(null, exists, isCovered: gone), ['/']);
    expect(await notificationRoutes('sw://reminders', gone, isCovered: gone), [
      '/reminders',
    ]);
  });

  test('the monthly digest opens Home', () async {
    expect(parseNotificationPayload('sw://home'), isA<HomeLink>());
    expect(await notificationRoutes('sw://home', gone, isCovered: gone), ['/']);
  });

  test('a maintenance reminder opens the plans of its item', () async {
    final payload =
        'sw://item/$id?r=${Uri.encodeQueryComponent('maintenance:$id')}';
    expect(await notificationRoutes(payload, exists, isCovered: exists), [
      '/',
      '/item/$id',
      '/item/$id/maintenance',
    ]);
  });

  test('a custom reminder id is accepted', () {
    final link = parseNotificationPayload(
      'sw://item/$id?r=${Uri.encodeQueryComponent('custom:$id')}',
    ) as ItemLink;
    expect(link.reminderId, 'custom:$id');
  });

  test('a repair warranty reminder opens the service history', () async {
    final payload =
        'sw://item/$id?r=${Uri.encodeQueryComponent('repair:$id:7')}';
    expect((parseNotificationPayload(payload) as ItemLink).isRepair, isTrue);
    expect(await notificationRoutes(payload, exists, isCovered: exists), [
      '/',
      '/item/$id',
      '/item/$id/service',
    ]);
    expect(await notificationRoutes(payload, gone, isCovered: exists), ['/']);
  });

  test(
    'launcher shortcuts open the form, the quick add sheet and search',
    () async {
      expect(parseNotificationPayload('sw://add'), isA<AddLink>());
      expect(await notificationRoutes('sw://add', gone, isCovered: gone), [
        '/',
        '/item/new',
      ]);
      for (final (payload, request) in [
        ('sw://scan', HomeRequest.quickAdd),
        ('sw://search', HomeRequest.search),
      ]) {
        final link = parseNotificationPayload(payload);
        expect((link as HomeRequestLink).request, request);
        expect(await notificationRoutes(payload, gone, isCovered: gone), ['/']);
      }
    },
  );
}
