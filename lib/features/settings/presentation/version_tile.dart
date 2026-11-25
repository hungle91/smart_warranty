import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../application/diagnostics.dart';

const diagnosticsTaps = 7;
const diagnosticsWindow = Duration(seconds: 3);

/// Seven taps within three seconds open the hidden Diagnostics screen.
class VersionTile extends ConsumerStatefulWidget {
  const VersionTile({super.key});

  @override
  ConsumerState<VersionTile> createState() => _VersionTileState();
}

class _VersionTileState extends ConsumerState<VersionTile> {
  var _taps = 0;
  DateTime? _first;

  void _tap() {
    final now = DateTime.now();
    final first = _first;
    if (first == null || now.difference(first) > diagnosticsWindow) {
      _first = now;
      _taps = 0;
    }
    if (++_taps >= diagnosticsTaps) {
      _first = null;
      _taps = 0;
      context.push('/settings/diagnostics');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListTile(
      leading: const Icon(AppIcons.info),
      title: Text(l.settingsVersionTitle),
      subtitle: Text(ref.watch(appVersionProvider).value ?? '—'),
      onTap: _tap,
    );
  }
}
