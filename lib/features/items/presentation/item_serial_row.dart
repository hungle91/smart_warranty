import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../domain/serial_mask.dart';

class SerialRow extends StatefulWidget {
  const SerialRow({super.key, required this.serial});

  final String serial;

  @override
  State<SerialRow> createState() => SerialRowState();
}

class SerialRowState extends State<SerialRow> {
  var _shown = false;

  Future<void> _copy() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: widget.serial));
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(l.serialCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l.fieldSerial}  ',
                  style: theme.textTheme.bodyMedium,
                ),
                TextSpan(
                  text: _shown ? widget.serial : maskSerial(widget.serial),
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
        TextButton(
          onPressed: () => setState(() => _shown = !_shown),
          child: Text(_shown ? l.serialHide : l.serialShow),
        ),
        TextButton(onPressed: _copy, child: Text(l.serialCopy)),
      ],
    );
  }
}
