import 'package:material_ui/material_ui.dart';

/// Where a sweep starts: the value this route showed last under [id], else
/// [from]. [to] is stored, so a list item that is built again (scrolled back,
/// filter cleared) does not replay its sweep, and numbers that changed while it
/// was off screen slide from the old value.
// shortcut: [id] is fixed per widget type, so one of each per route; give
// callers their own id if a route ever shows two.
T sweepBegin<T extends Object>(
  BuildContext context,
  String id, {
  required T from,
  required T to,
}) {
  final storage = PageStorage.maybeOf(context);
  final shown = storage?.readState(context, identifier: id);
  storage?.writeState(context, to, identifier: id);
  return shown is T ? shown : from;
}
