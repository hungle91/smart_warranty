import 'package:flutter/services.dart';

import '../domain/calendar_gateway.dart';

class PlatformCalendarGateway implements CalendarGateway {
  const PlatformCalendarGateway();

  static const _channel = MethodChannel('com.xocami.smart_warranty/calendar');

  @override
  Future<bool> insertAllDayEvent({
    required String title,
    required DateTime day,
  }) async {
    try {
      final opened = await _channel.invokeMethod<bool>('insertAllDayEvent', {
        'title': title,
        'day': DateTime.utc(
          day.year,
          day.month,
          day.day,
        ).millisecondsSinceEpoch,
      });
      return opened ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
