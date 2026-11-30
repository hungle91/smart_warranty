import 'package:material_ui/material_ui.dart';

/// The only way to open a bottom sheet. The root navigator puts the barrier
/// over the shell's NavigationBar, so a tab cannot change under an open sheet.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  Color? backgroundColor,
  ShapeBorder? shape,
}) => showModalBottomSheet<T>(
  context: context,
  builder: builder,
  isScrollControlled: isScrollControlled,
  backgroundColor: backgroundColor,
  shape: shape,
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
);
