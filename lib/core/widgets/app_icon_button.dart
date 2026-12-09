import 'package:material_ui/material_ui.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/theme/comfort.dart';
import '../../app/theme/phosphor_icons.dart';
import '../../app/theme/spacing.dart';

const _comfortRadius = BorderRadius.all(Radius.circular(Radii.md));

/// An icon button that shows its label under the icon in Comfort View.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (!isComfort(context)) {
      return IconButton(
        tooltip: label,
        icon: Icon(icon),
        color: color,
        onPressed: onPressed,
      );
    }
    return Semantics(
      // Its own node, or a title next to it is read as part of the button.
      container: true,
      button: true,
      enabled: onPressed != null,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: InkWell(
        onTap: onPressed,
        borderRadius: _comfortRadius,
        child: _LabeledIcon(icon: icon, label: label, color: color),
      ),
    );
  }
}

/// The ⋮ button that opens a popup menu. [label] is the name TalkBack reads;
/// in Comfort View a short "Actions" shows under the icon, a word that every
/// language's [label] contains.
class AppMenuButton<T> extends StatefulWidget {
  const AppMenuButton({
    super.key,
    required this.label,
    required this.itemBuilder,
    this.onSelected,
  });

  final String label;
  final PopupMenuItemBuilder<T> itemBuilder;
  final PopupMenuItemSelected<T>? onSelected;

  @override
  State<AppMenuButton<T>> createState() => _AppMenuButtonState<T>();
}

class _AppMenuButtonState<T> extends State<AppMenuButton<T>> {
  final _menu = GlobalKey<PopupMenuButtonState<T>>();
  var _open = false;

  void _setOpen(bool open) {
    if (mounted) setState(() => _open = open);
  }

  @override
  Widget build(BuildContext context) {
    if (!isComfort(context)) {
      // PopupMenuButton reports its own expanded state here.
      return PopupMenuButton<T>(
        tooltip: widget.label,
        icon: const Icon(AppIcons.dotsThreeVertical),
        onSelected: widget.onSelected,
        itemBuilder: widget.itemBuilder,
      );
    }
    return Semantics(
      container: true,
      button: true,
      expanded: _open,
      label: widget.label,
      onTap: () => _menu.currentState?.showButtonMenu(),
      excludeSemantics: true,
      child: PopupMenuButton<T>(
        key: _menu,
        tooltip: widget.label,
        borderRadius: _comfortRadius,
        onOpened: () => _setOpen(true),
        onCanceled: () => _setOpen(false),
        onSelected: (value) {
          _setOpen(false);
          widget.onSelected?.call(value);
        },
        itemBuilder: widget.itemBuilder,
        child: _LabeledIcon(
          icon: AppIcons.dotsThreeVertical,
          label: AppLocalizations.of(context).menuActions,
        ),
      ),
    );
  }
}

class _LabeledIcon extends StatelessWidget {
  const _LabeledIcon({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: comfortTouchTarget,
        minHeight: comfortTouchTarget,
      ),
      // ListTile caps a trailing widget at 64 dp high in Comfort View, less
      // than icon and label need at the largest text.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(Space.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
