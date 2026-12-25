import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../domain/app_shortcut.dart';
import '../providers.dart';

/// Keeps the launcher shortcuts in the language the app is shown in.
class ShortcutLabels extends ConsumerStatefulWidget {
  const ShortcutLabels({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ShortcutLabels> createState() => _ShortcutLabelsState();
}

class _ShortcutLabelsState extends ConsumerState<ShortcutLabels> {
  String? _published;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l = AppLocalizations.of(context);
    if (l.localeName == _published) return;
    _published = l.localeName;
    ref
        .read(shortcutGatewayProvider)
        .setLabels({
          AppShortcut.scan: l.quickAddScanReceipt,
          AppShortcut.add: l.fabAddItem,
          AppShortcut.search: l.searchHint,
        })
        // The shortcuts of the last start stay; a launcher may refuse them.
        .catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
