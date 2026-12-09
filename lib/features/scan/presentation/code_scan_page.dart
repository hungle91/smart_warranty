import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../application/camera_permission_gate.dart';
import '../providers.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/reading_width.dart';

const _maxCodeLength = 64;
final _invisible = RegExp(r'[\p{Cc}\p{Cf}]', unicode: true);
const _scrim = Color(0x8C000000);

class CodeScanPage extends ConsumerStatefulWidget {
  const CodeScanPage({super.key});

  @override
  ConsumerState<CodeScanPage> createState() => _CodeScanPageState();
}

class _CodeScanPageState extends ConsumerState<CodeScanPage>
    with WidgetsBindingObserver {
  var _handling = false;
  CameraAccess? _access;
  var _refused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAccess();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkAccess();
  }

  Future<void> _checkAccess() async {
    final access = await ref.read(cameraPermissionGateProvider).check();
    if (mounted) setState(() => _access = access);
  }

  Future<void> _allow() async {
    final gate = ref.read(cameraPermissionGateProvider);
    final result = await gate.request();
    if (!mounted) return;
    _refused = result != CameraRequestResult.granted;
    await _checkAccess();
  }

  /// Returns the first code to the form. The route lives on through its exit
  /// animation and the camera keeps detecting, so later codes are ignored.
  void _onCode(String code) {
    final clean = code.replaceAll(_invisible, '').trim();
    final trimmed = String.fromCharCodes(clean.runes.take(_maxCodeLength));
    // The camera keeps running under the manual dialog; popping then would
    // close the dialog instead of this page.
    final covered = !(ModalRoute.of(context)?.isCurrent ?? true);
    if (_handling || covered || trimmed.isEmpty) return;
    _handling = true;
    context.pop(trimmed);
  }

  Future<void> _manual() async {
    if (_handling) return;
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _ManualCodeDialog(),
    );
    if (code != null && mounted) _onCode(code);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final access = _access;
    final camera = access == CameraAccess.granted;
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(l.codeScanTitle),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_scrim, Color(0x00000000)],
            ),
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (camera) ref.watch(codeCameraBuilderProvider)(_onCode),
          if (camera)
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
          if (access != null && !camera)
            _NoCamera(
              blocked: access == CameraAccess.blocked,
              refused: _refused,
              onAllow: _allow,
              onSettings: () =>
                  ref.read(cameraPermissionGateProvider).openSettings(),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: ColoredBox(
              color: _scrim,
              child: SizedBox(
                width: double.infinity,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(Space.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (camera) ...[
                          Text(
                            l.codeScanHint,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: Space.md),
                        ],
                        FilledButton.tonal(
                          onPressed: _manual,
                          child: Text(l.codeManual),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoCamera extends StatelessWidget {
  const _NoCamera({
    required this.blocked,
    required this.refused,
    required this.onAllow,
    required this.onSettings,
  });

  final bool blocked;
  final bool refused;
  final VoidCallback onAllow;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = blocked
        ? l.codeBlockedBody
        : refused
        ? l.codeDeniedBody
        : l.codePrimerBody;
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: ReadingWidth.maxWidth),
        padding: const EdgeInsets.all(Space.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: Space.lg),
            FilledButton(
              onPressed: blocked ? onSettings : onAllow,
              child: Text(blocked ? l.openSettings : l.cameraAllow),
            ),
          ],
        ),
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
          child: Text(l.scanUseValue),
        ),
      ],
    );
  }
}
