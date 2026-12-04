import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/widgets/form_widgets.dart';
import '../domain/household_member.dart';

class MemberDialog extends StatefulWidget {
  const MemberDialog({
    super.key,
    required this.title,
    required this.submit,
    this.initial,
  });

  final String title;
  final HouseholdMember? initial;

  /// Returns an error message to show, or null when it succeeded.
  final Future<String?> Function(String name, String role) submit;

  @override
  State<MemberDialog> createState() => _MemberDialogState();
}

class _MemberDialogState extends State<MemberDialog> {
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _role = TextEditingController(text: widget.initial?.role);
  String? _error;
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    String? error;
    try {
      error = await widget.submit(_name.text, _role.text);
    } catch (_) {
      if (!mounted) return;
      error = AppLocalizations.of(context).errGeneric;
    }
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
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
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LabeledField(
            label: l.nameLabel,
            child: TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: boxDecoration(context),
            ),
          ),
          const SizedBox(height: Space.lg),
          LabeledField(
            label: l.memberRoleLabel,
            child: TextField(
              controller: _role,
              textCapitalization: TextCapitalization.sentences,
              decoration: boxDecoration(context),
              onSubmitted: (_) => _busy ? null : _save(),
            ),
          ),
          if (_error case final error?) ...[
            const SizedBox(height: Space.sm),
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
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
