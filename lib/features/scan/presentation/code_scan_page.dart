import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../providers.dart';
import 'code_flow.dart';
import '../../../core/widgets/form_widgets.dart';

const _maxCodeLength = 64;

class CodeScanPage extends ConsumerStatefulWidget {
  const CodeScanPage({super.key});

  @override
  ConsumerState<CodeScanPage> createState() => _CodeScanPageState();
}

class _CodeScanPageState extends ConsumerState<CodeScanPage> {
  var _handling = false;

  /// One code at a time: the camera keeps firing while the sheet is open.
  Future<void> _onCode(String code) async {
    if (_handling) return;
    _handling = true;
    HapticFeedback.mediumImpact();
    var navigated = false;
    try {
      navigated = await handleCode(context, ref, code);
    } finally {
      // The route lives on through its exit animation and the camera keeps
      // detecting, so stay locked after navigating.
      if (!navigated) _handling = false;
    }
  }

  Future<void> _manual() async {
    if (_handling) return;
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _ManualCodeDialog(),
    );
    if (code != null && mounted) await _onCode(code);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(l.codeScanTitle),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          ref.watch(codeCameraBuilderProvider)(_onCode),
          IgnorePointer(
            child: Center(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.primary, width: 3),
                  borderRadius: BorderRadius.circular(Radii.lg),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(Space.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.codeScanHint,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: Space.md),
                    FilledButton.tonal(
                      onPressed: _manual,
                      child: Text(l.codeManual),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ManualCodeDialog extends StatefulWidget {
  const _ManualCodeDialog();

  @override
  State<_ManualCodeDialog> createState() => _ManualCodeDialogState();
}

class _ManualCodeDialogState extends State<_ManualCodeDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _text.text.trim();
    if (code.isNotEmpty) Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.codeManual),
      content: LabeledField(
        label: l.codeManualLabel,
        child: TextField(
          controller: _text,
          autofocus: true,
          maxLength: _maxCodeLength,
          decoration: boxDecoration(context),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.actionCancel),
        ),
        FilledButton(
          onPressed: _text.text.trim().isEmpty ? null : _submit,
          child: Text(l.codeOpen),
        ),
      ],
    );
  }
}
