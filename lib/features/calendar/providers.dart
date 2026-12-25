import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../attachments/providers.dart';
import 'application/add_to_calendar.dart';
import 'data/platform_calendar_gateway.dart';
import 'domain/calendar_gateway.dart';

final calendarGatewayProvider = Provider<CalendarGateway>(
  (ref) => const PlatformCalendarGateway(),
);

final addToCalendarProvider = Provider<AddToCalendar>(
  (ref) => AddToCalendar(
    ref.watch(calendarGatewayProvider),
    ref.watch(fileSharerProvider),
    () => ref.read(tempDirsProvider).exports,
    ref.watch(clockProvider),
  ),
);
