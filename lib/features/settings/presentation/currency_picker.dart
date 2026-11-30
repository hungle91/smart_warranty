import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/utils/currencies.dart';
import '../../../core/widgets/app_sheet.dart';

/// Returns the chosen code, or null when dismissed. Common currencies come first.
Future<String?> showCurrencyPicker(BuildContext context, String current) =>
    showAppSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CurrencySheet(current: current),
    );

class _CurrencySheet extends StatefulWidget {
  const _CurrencySheet({required this.current});

  final String current;

  @override
  State<_CurrencySheet> createState() => _CurrencySheetState();
}

class _CurrencySheetState extends State<_CurrencySheet> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final query = _query.trim().toUpperCase();
    final shown = [
      for (final c in currencies)
        if (query.isEmpty || c.code.contains(query)) c.code,
    ];
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              child: Text(
                l.currencyPickerTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: TextField(
                decoration: InputDecoration(
                  labelText: l.currencySearchHint,
                  prefixIcon: const Icon(AppIcons.magnifyingGlass),
                ),
                textCapitalization: TextCapitalization.characters,
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: shown.isEmpty
                  ? Center(child: Text(l.noResults))
                  : ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, i) {
                        final code = shown[i];
                        return ListTile(
                          title: Text(code),
                          trailing: code == widget.current
                              ? const Icon(AppIcons.check)
                              : null,
                          selected: code == widget.current,
                          onTap: () => Navigator.pop(context, code),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
