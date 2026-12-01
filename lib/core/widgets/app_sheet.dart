import 'package:material_ui/material_ui.dart';

/// The only way to open a bottom sheet. The root navigator puts the barrier
/// over the shell's NavigationBar, so a tab cannot change under an open sheet.
/// Color, shape and barrier come from the theme's bottomSheetTheme.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
}) => showModalBottomSheet<T>(
  context: context,
  builder: builder,
  isScrollControlled: isScrollControlled,
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
);
