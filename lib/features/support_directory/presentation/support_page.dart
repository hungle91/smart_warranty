import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/saved_snack_bar.dart';
import '../../items/providers.dart';
import '../application/support_loader.dart';
import '../domain/countries.dart';
import '../domain/support_directory.dart';
import '../providers.dart';
import 'support_country_picker.dart';

/// Brand support (UI_UX_DESIGN 8.17, design section 6.10). The only screen
/// that downloads the directory.
class SupportPage extends ConsumerWidget {
  const SupportPage({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final watched = ref.watch(watchedItemProvider(itemId));
    final item = watched.value;
    final brand = item?.brand?.trim();
    final country = ref.watch(supportCountryProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.supportTitle),
        actions: [
          AppIconButton(
            label: l.supportCountry,
            icon: AppIcons.globe,
            onPressed: () => _pickCountry(context, ref),
          ),
          const SizedBox(width: Space.xs),
        ],
      ),
      body: watched.hasError
          ? ErrorState(
              onRetry: () => ref.invalidate(watchedItemProvider(itemId)),
            )
          : !watched.hasValue
          ? const Center(child: CircularProgressIndicator())
          : item == null
          ? DeadEndState(message: l.loadErrNotFound)
          : brand == null || brand.isEmpty
          ? DeadEndState(message: l.supportNeedsBrand)
          : country == null
          ? EmptyState(
              icon: AppIcons.globe,
              title: l.supportCountryNeeded,
              action: FilledButton.tonal(
                onPressed: () => _pickCountry(context, ref),
                child: Text(l.supportChooseCountry),
              ),
            )
          : _Lookup(
              country: country,
              brand: brand,
              itemId: itemId,
              onChangeCountry: () => _pickCountry(context, ref),
            ),
    );
  }

  Future<void> _pickCountry(BuildContext context, WidgetRef ref) async {
    final picked = await showSupportCountryPicker(
      context,
      ref.read(supportCountryProvider),
    );
    if (picked != null) {
      await ref.read(supportCountryProvider.notifier).set(picked);
    }
  }
}

class _Lookup extends ConsumerWidget {
  const _Lookup({
    required this.country,
    required this.brand,
    required this.itemId,
    required this.onChangeCountry,
  });

  final String country;
  final String brand;
  final String itemId;
  final VoidCallback onChangeCountry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    ref.listen(supportLookupProvider(country), (_, next) {
      if (next.value is SupportReady) {
        ref.invalidate(cachedSupportContactProvider);
      }
    });
    final retry = FilledButton.tonal(
      onPressed: () => ref.invalidate(supportLookupProvider(country)),
      child: Text(l.actionRetry),
    );
    return switch (ref.watch(supportLookupProvider(country))) {
      AsyncData(value: SupportReady() && final ready) => _Ready(
        ready: ready,
        brand: brand,
        country: country,
        itemId: itemId,
        onChangeCountry: onChangeCountry,
      ),
      AsyncData(value: SupportNotPublished()) => EmptyState(
        icon: AppIcons.headset,
        title: l.supportNotPublished,
      ),
      AsyncData() || AsyncError() => EmptyState(
        icon: AppIcons.warningCircle,
        title: l.supportOffline,
        action: retry,
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _Ready extends ConsumerWidget {
  const _Ready({
    required this.ready,
    required this.brand,
    required this.country,
    required this.itemId,
    required this.onChangeCountry,
  });

  final SupportReady ready;
  final String brand;
  final String country;
  final String itemId;
  final VoidCallback onChangeCountry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final contact = ready.directory.match(brand);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final source = Text(
      [
        l.supportSource(formatDate(ready.fetchedAt.toLocal(), locale)),
        if (ready.refreshFailed) l.supportStale,
      ].join('\n'),
      style: muted,
    );
    if (contact == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: EmptyState(
              icon: AppIcons.headset,
              title: l.supportNoBrand(brand),
              action: Wrap(
                alignment: WrapAlignment.center,
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  FilledButton.tonal(
                    onPressed: onChangeCountry,
                    child: Text(l.supportChooseCountry),
                  ),
                  FilledButton.tonal(
                    onPressed: () => context.push('/item/$itemId/edit'),
                    child: Text(l.supportEditBrand),
                  ),
                ],
              ),
            ),
          ),
          Padding(padding: const EdgeInsets.all(Space.lg), child: source),
        ],
      );
    }
    final countryName = supportCountryByCode(country)?.native ?? country;
    final open = ref.read(urlLauncherProvider);
    Future<void> launch(Uri uri) async {
      final messenger = ScaffoldMessenger.of(context);
      if (!await open(uri)) {
        showAppSnackBar(messenger, l.errGeneric);
      }
    }

    final phones = contact.phones;
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Text(brand, style: theme.textTheme.titleLarge),
        Semantics(
          button: true,
          child: InkWell(
            onTap: onChangeCountry,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l.supportCountryChange(countryName),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Space.sm),
        if (phones.isNotEmpty) ...[
          FilledButton.icon(
            style: primaryActionStyle,
            onPressed: () => launch(telUri(phones.first)),
            icon: const Icon(AppIcons.phone),
            label: Text(l.supportCallNumber(phones.first)),
          ),
          const SizedBox(height: Space.md),
        ],
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              for (final p in phones.skip(1))
                ListTile(
                  leading: const Icon(AppIcons.phone),
                  title: Text(p),
                  onTap: () => launch(telUri(p)),
                ),
              ListTile(
                leading: const Icon(AppIcons.globe),
                title: Text(l.supportWebsite),
                subtitle: Text(contact.supportUrl.host),
                onTap: () => launch(contact.supportUrl),
              ),
              if (contact.email case final email?)
                ListTile(
                  leading: const Icon(AppIcons.envelopeSimple),
                  title: Text(l.supportEmailAction),
                  subtitle: Text(email),
                  onTap: () => launch(Uri(scheme: 'mailto', path: email)),
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.lg),
        Text(
          l.supportVerifiedOn(formatDate(contact.verifiedOn, locale)),
          style: muted,
        ),
        const SizedBox(height: Space.xs),
        source,
      ],
    );
  }
}
