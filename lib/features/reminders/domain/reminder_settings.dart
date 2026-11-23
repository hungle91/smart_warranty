import 'reminder.dart';

class ReminderSettings {
  const ReminderSettings({
    this.offsets = defaultOffsets,
    this.timeOfDay = defaultReminderTimeOfDay,
    this.enabled = true,
  });

  static const defaultOffsets = [30, 7, 0];
  static const offsetChoices = [60, 30, 14, 7, 1, 0];
  static const offsetsKey = 'reminder_offsets';
  static const timeOfDayKey = 'reminder_time';
  static const enabledKey = 'reminders_enabled';

  final List<int> offsets;
  final int timeOfDay;
  final bool enabled;

  ReminderSettings copyWith({
    List<int>? offsets,
    int? timeOfDay,
    bool? enabled,
  }) => ReminderSettings(
    offsets: offsets ?? this.offsets,
    timeOfDay: timeOfDay ?? this.timeOfDay,
    enabled: enabled ?? this.enabled,
  );

  factory ReminderSettings.fromMap(Map<String, String> map) {
    final time = int.tryParse(map[timeOfDayKey] ?? '');
    return ReminderSettings(
      offsets: _parseOffsets(map[offsetsKey]) ?? defaultOffsets,
      timeOfDay: time != null && time >= 0 && time < 1440
          ? time
          : defaultReminderTimeOfDay,
      enabled: map[enabledKey] != '0',
    );
  }

  static List<int>? _parseOffsets(String? raw) {
    if (raw == null) return null;
    final text = raw.trim();
    if (!text.startsWith('[') || !text.endsWith(']')) return null;
    final body = text.substring(1, text.length - 1).trim();
    if (body.isEmpty) return const [];
    final parts = body.split(',').map((s) => int.tryParse(s.trim())).toList();
    return parts.contains(null) ? null : parts.cast<int>();
  }
}
