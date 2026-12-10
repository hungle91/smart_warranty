import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/motion.dart';
import '../../app/theme/phosphor_icons.dart';
import '../../app/theme/spacing.dart';
import 'app_icon_button.dart';

/// The only way to open a bottom sheet. The root navigator puts the barrier
/// over the shell's NavigationBar, so a tab cannot change under an open sheet.
/// Color, shape and barrier come from the theme's bottomSheetTheme.
///
/// Every sheet gets the same frame: drag handle, a pinned [title] with a close
/// button, and [builder]'s body below it, clear of the system bar and keyboard.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
}) => showModalBottomSheet<T>(
  context: context,
  builder: (context) => _SheetFrame(title: title, child: builder(context)),
  isScrollControlled: isScrollControlled,
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  sheetAnimationStyle: reduceMotion(context) ? Motion.reducedStyle : null,
);

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: Space.lg,
                end: Space.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                  AppIconButton(
                    label: AppLocalizations.of(context).closeTooltip,
                    icon: AppIcons.x,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(child: child),
          ],
        ),
      ),
    ),
  );
}
