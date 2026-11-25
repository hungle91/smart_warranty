import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/default_currency.dart';
import '../../settings/presentation/comfort_preview.dart';
import '../../settings/providers.dart';

const _quickCurrencies = ['VND', 'USD', 'EUR'];
const _symbols = {'VND': '₫', 'USD': r'$', 'EUR': '€'};

const _cardShadow = [
  BoxShadow(color: Color(0x0F0F172A), offset: Offset(0, 1), blurRadius: 2),
  BoxShadow(color: Color(0x0F0F172A), offset: Offset(0, 2), blurRadius: 8),
];

class QuickSetup extends ConsumerWidget {
  const QuickSetup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final comfort = ref.watch(
      appearanceSettingsProvider.select((s) => s.comfort),
    );
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: Space.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: Space.xs,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(Radii.sm),
                ),
                child: Text(
                  l.quickSetupBadge,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: Space.sm),
              Semantics(
                header: true,
                namesRoute: true,
                child: Text(
                  l.quickSetupTitle,
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: Space.sm),
              Text(
                l.quickSetupSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.settingsCurrencyTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      l.quickSetupCurrencyHint,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    const _CurrencyChips(),
                  ],
                ),
              ),
              const SizedBox(height: Space.md),
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ComfortRow(comfort: comfort),
                    const SizedBox(height: Space.md),
                    Text(
                      l.quickSetupPreview,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    ComfortPreview(comfort: comfort),
                  ],
                ),
              ),
              const SizedBox(height: Space.lg),
            ],
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(Space.lg),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(Radii.lg),
      boxShadow: Theme.brightnessOf(context) == Brightness.light
          ? _cardShadow
          : null,
    ),
    child: child,
  );
}

class _ComfortRow extends ConsumerWidget {
  const _ComfortRow({required this.comfort});

  final bool comfort;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    void toggle(bool v) =>
        ref.read(appearanceSettingsProvider.notifier).setComfort(v);
    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.md),
        onTap: () => toggle(!comfort),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.settingsComfortTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      l.settingsComfortHint,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.md),
              Switch(value: comfort, onChanged: toggle),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrencyChips extends ConsumerStatefulWidget {
  const _CurrencyChips();

  @override
  ConsumerState<_CurrencyChips> createState() => _CurrencyChipsState();
}

class _CurrencyChipsState extends ConsumerState<_CurrencyChips> {
  late final String _initial = ref.read(defaultCurrencyProvider);

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(defaultCurrencyProvider);
    final codes = [
      ..._quickCurrencies,
      if (!_quickCurrencies.contains(_initial)) _initial,
    ];
    return Row(
      children: [
        for (final (i, code) in codes.indexed) ...[
          if (i > 0) const SizedBox(width: Space.sm),
          Expanded(
            child: _CurrencyChip(
              code: code,
              selected: code == current,
              onTap: () => ref.read(defaultCurrencyProvider.notifier).set(code),
            ),
          ),
        ],
      ],
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({
    required this.code,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final symbol = _symbols[code];
    final label = symbol == null ? code : '$code $symbol';
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.md),
      side: BorderSide(color: selected ? scheme.primary : scheme.outline),
    );
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: label,
      onTap: onTap,
      child: Material(
        color: selected ? scheme.primaryContainer : Colors.transparent,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.xs),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
