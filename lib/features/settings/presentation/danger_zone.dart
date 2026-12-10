import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/motion.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/utils/text_fold.dart';
import '../providers.dart';
import 'settings_group.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/destructive.dart';

class DangerZone extends StatelessWidget {
  const DangerZone({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    return SettingsGroup(
      title: l.settingsDangerSection,
      children: [
        SettingsRow(
          icon: AppIcons.trash,
          color: error,
          title: l.wipeTitle,
          subtitle: l.wipeSubtitle,
          onTap: () => showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (_) => const WipeDialog(),
          ),
        ),
      ],
    );
  }
}

class WipeDialog extends ConsumerStatefulWidget {
  const WipeDialog({super.key});

  @override
  ConsumerState<WipeDialog> createState() => _WipeDialogState();
}

class _WipeDialogState extends ConsumerState<WipeDialog> {
  final _controller = TextEditingController();
  var _running = false;
  var _failed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _matches(String word) =>
      _canonical(_controller.text) == _canonical(word);

  Future<void> _restart() async {
    try {
      await ref.read(appRestarterProvider)();
    } on Object {
      await SystemNavigator.pop();
    }
  }

  Future<void> _wipe() async {
    setState(() {
      _running = true;
      _failed = false;
    });
    final ok = await ref.read(dataWiperProvider)();
    if (!mounted) return;
    if (ok) {
      await _restart();
      return;
    }
    setState(() {
      _running = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final word = l.wipeConfirmWord;
    return PopScope(
      canPop: !_running && !_failed,
      child: AlertDialog(
        title: Text(l.wipeDialogTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.wipeDialogBody),
              const SizedBox(height: Space.lg),
              LabeledField(
                label: l.wipeTypePrompt(word),
                child: TextField(
                  controller: _controller,
                  enabled: !_running,
                  autocorrect: false,
                  decoration: boxDecoration(context),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              if (_running) ...[
                const SizedBox(height: Space.lg),
                Row(
                  children: [
                    const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: Space.md),
                    Text(l.wipeRunning),
                  ],
                ),
              ],
              if (_failed) ...[
                const SizedBox(height: Space.lg),
                fieldError(context, l.wipeFailed),
              ],
            ],
          ),
        ),
        actions: [
          // A failed wipe has already closed the DB and removed the key, so
          // going back to the app is not safe.
          TextButton(
            onPressed: _running
                ? null
                : _failed
                ? _restart
                : () => Navigator.pop(context),
            child: Text(_failed ? l.dbUnavailableAction : l.actionCancel),
          ),
          FilledButton(
            style: destructiveButtonStyle(Theme.of(context).colorScheme),
            onPressed: _running || !_matches(word)
                ? null
                : () {
                    AppHaptics.destructive();
                    _wipe();
                  },
            child: Text(_failed ? l.wipeRetry : l.wipeConfirmButton),
          ),
        ],
      ),
    );
  }
}

/// Makes equivalent spellings compare equal: full-width forms, invisible
/// joiners, Arabic marks, Devanagari chandrabindu/anusvara, case and accents.
String _canonical(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    if (rune >= 0xFF01 && rune <= 0xFF5E) {
      out.writeCharCode(rune - 0xFEE0);
    } else if (rune == 0x3000 ||
        (rune >= 0x200B && rune <= 0x200D) ||
        rune == 0xFEFF ||
        (rune >= 0x064B && rune <= 0x065F)) {
      continue;
    } else if (rune == 0x0901) {
      out.writeCharCode(0x0902);
    } else {
      out.writeCharCode(rune);
    }
  }
  return foldForSearch(out.toString()).replaceAll(' ', '');
}
