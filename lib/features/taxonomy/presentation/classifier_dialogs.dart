import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../core/widgets/form_widgets.dart';

class DeleteClassifierDialog extends StatelessWidget {
  const DeleteClassifierDialog({
    super.key,
    required this.name,
    required this.count,
  });

  final String name;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(l.deleteTitle(name)),
      content: Text(l.deleteConfirmBody(count)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.actionCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l.actionDelete),
        ),
      ],
    );
  }
}

/// [submit] returns an error message to show, or null when it succeeded.
class ClassifierNameDialog extends StatefulWidget {
  const ClassifierNameDialog({
    super.key,
    required this.title,
    required this.submit,
    this.initial = '',
  });

  final String title;
  final String initial;
  final Future<String?> Function(String name) submit;

  @override
  State<ClassifierNameDialog> createState() => _ClassifierNameDialogState();
}

class _ClassifierNameDialogState extends State<ClassifierNameDialog> {
  late final _controller = TextEditingController(text: widget.initial);
  String? _error;
  var _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    String? error;
    try {
      error = await widget.submit(_controller.text);
    } catch (_) {
      if (!mounted) return;
      error = AppLocalizations.of(context).errGeneric;
    }
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _error = error;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: LabeledField(
        label: l.nameLabel,
        child: TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: boxDecoration(context).copyWith(errorText: _error),
          onSubmitted: (_) => _busy ? null : _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.actionCancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(l.actionSave),
        ),
      ],
    );
  }
}
