import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../domain/countries.dart';
import '../../../core/widgets/app_sheet.dart';

/// Returns the chosen ISO code, or null when dismissed.
Future<String?> showSupportCountryPicker(
  BuildContext context,
  String? current,
) => showAppSheet<String>(
  context: context,
  isScrollControlled: true,
  builder: (_) => _CountrySheet(current: current),
);

class _CountrySheet extends StatefulWidget {
  const _CountrySheet({required this.current});

  final String? current;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final shown = searchSupportCountries(_query);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              child: Text(
                l.supportChooseCountry,
                style: theme.textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: TextField(
                decoration: InputDecoration(
                  labelText: l.supportCountrySearch,
                  prefixIcon: const Icon(AppIcons.magnifyingGlass),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: shown.isEmpty
                  ? Center(child: Text(l.noResults))
                  : ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, i) {
                        final c = shown[i];
                        final selected = c.code == widget.current;
                        return ListTile(
                          title: Text(c.native),
                          subtitle: c.native == c.english
                              ? null
                              : Text(c.english),
                          trailing: selected
                              ? const Icon(AppIcons.check)
                              : null,
                          selected: selected,
                          onTap: () => Navigator.pop(context, c.code),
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
