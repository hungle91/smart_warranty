import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Runs [onPressed] once at a time: a second tap would open a second camera
/// or sheet.
class ReadButton extends ConsumerStatefulWidget {
  const ReadButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.style,
  });

  final String label;
  final IconData icon;

  /// Null disables the button.
  final Future<void> Function(BuildContext context, WidgetRef ref)? onPressed;
  final ButtonStyle? style;

  @override
  ConsumerState<ReadButton> createState() => _ReadButtonState();
}

class _ReadButtonState extends ConsumerState<ReadButton> {
  var _busy = false;

  Future<void> _run() async {
    if (_busy) return;
    _busy = true;
    try {
      await widget.onPressed!(context, ref);
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: widget.style,
    onPressed: widget.onPressed == null ? null : _run,
    icon: Icon(widget.icon),
    label: Text(widget.label),
  );
}
