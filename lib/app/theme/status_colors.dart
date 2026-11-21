import 'package:material_ui/material_ui.dart';

/// Foreground/background pair for a status chip. Always show with icon + text.
class StatusTone {
  const StatusTone(this.fg, this.bg);
  final Color fg;
  final Color bg;

  static StatusTone lerp(StatusTone a, StatusTone b, double t) =>
      StatusTone(Color.lerp(a.fg, b.fg, t)!, Color.lerp(a.bg, b.bg, t)!);
}

/// Warranty status + ring-chart colors (design-tokens.md sections 1.3, 1.4).
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.active,
    required this.expiringSoon,
    required this.expired,
    required this.none,
    required this.ringActive,
    required this.ringExpiring,
    required this.ringExpired,
  });

  final StatusTone active;
  final StatusTone expiringSoon;
  final StatusTone expired;
  final StatusTone none;
  final Color ringActive;
  final Color ringExpiring;
  final Color ringExpired;

  static const light = StatusColors(
    active: StatusTone(Color(0xFF166534), Color(0xFFDCFCE7)),
    expiringSoon: StatusTone(Color(0xFF92400E), Color(0xFFFEF3C7)),
    expired: StatusTone(Color(0xFF991B1B), Color(0xFFFEE2E2)),
    none: StatusTone(Color(0xFF334155), Color(0xFFE2E8F0)),
    ringActive: Color(0xFF16A34A),
    ringExpiring: Color(0xFFD97706),
    ringExpired: Color(0xFFDC2626),
  );

  static const dark = StatusColors(
    active: StatusTone(Color(0xFF86EFAC), Color(0xFF14352A)),
    expiringSoon: StatusTone(Color(0xFFFCD34D), Color(0xFF3A2E10)),
    expired: StatusTone(Color(0xFFFCA5A5), Color(0xFF3B1A1A)),
    none: StatusTone(Color(0xFFCBD5E1), Color(0xFF243231)),
    ringActive: Color(0xFF34D399),
    ringExpiring: Color(0xFFFBBF24),
    ringExpired: Color(0xFFF87171),
  );

  @override
  StatusColors copyWith({
    StatusTone? active,
    StatusTone? expiringSoon,
    StatusTone? expired,
    StatusTone? none,
    Color? ringActive,
    Color? ringExpiring,
    Color? ringExpired,
  }) =>
      StatusColors(
        active: active ?? this.active,
        expiringSoon: expiringSoon ?? this.expiringSoon,
        expired: expired ?? this.expired,
        none: none ?? this.none,
        ringActive: ringActive ?? this.ringActive,
        ringExpiring: ringExpiring ?? this.ringExpiring,
        ringExpired: ringExpired ?? this.ringExpired,
      );

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) return this;
    return StatusColors(
      active: StatusTone.lerp(active, other.active, t),
      expiringSoon: StatusTone.lerp(expiringSoon, other.expiringSoon, t),
      expired: StatusTone.lerp(expired, other.expired, t),
      none: StatusTone.lerp(none, other.none, t),
      ringActive: Color.lerp(ringActive, other.ringActive, t)!,
      ringExpiring: Color.lerp(ringExpiring, other.ringExpiring, t)!,
      ringExpired: Color.lerp(ringExpired, other.ringExpired, t)!,
    );
  }
}
