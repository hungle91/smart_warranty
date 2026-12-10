import 'package:flutter/widgets.dart';

/// 4 dp grid (design-tokens.md sections 3.1, 3.2).
abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;

  /// Gap between the top of a tab page and its title.
  static const pageTop = 20.0;

  /// Bottom padding for a list under a FAB: 56 FAB + 16 margin + 24 room, so
  /// the last row's actions stay clear of it.
  static const fabClearance = 96.0;
}

abstract final class Radii {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const full = 999.0;

  /// The floating bottom bar.
  static const bar = 28.0;
}

/// [padding] plus the bottom inset, for a scroll view that runs under the
/// floating bottom bar or the system navigation.
EdgeInsetsGeometry withBottomInset(
  BuildContext context,
  EdgeInsetsGeometry padding,
) => padding.add(EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom));
