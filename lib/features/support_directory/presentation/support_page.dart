import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/theme/phosphor_icons.dart';
import '../../../app/theme/spacing.dart';
import '../../../core/providers.dart';
import '../../../core/utils/money_format.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../items/providers.dart';
import '../application/support_loader.dart';
import '../domain/support_directory.dart';
import '../providers.dart';

/// Brand support (UI_UX_DESIGN 8.17, design section 6.10). The only screen
/// that downloads the directory.
class SupportPage extends ConsumerWidget {
  const SupportPage({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(itemsProvider).value;
    final brand = items?.where((i) => i.id == itemId).firstOrNull?.brand;
    final country = ref.watch(supportCountryProvider);
    final supported =
        country != null && supportedSupportCountries.contains(country);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.supportTitle),
        actions: [
          AppIconButton(
            label: l.supportCountry,
            icon: AppIcons.globe,
            onPressed: () => _pickCountry(context, ref),
          ),
        ],
      ),
      body: !supported
          ? EmptyState(
              icon: AppIcons.globe,
              title: l.supportCountryUnsupported,
              action: FilledButton.tonal(
                onPressed: () => _pickCountry(context, ref),
                child: Text(l.supportChooseCountry),
              ),
            )
          : brand == null
          ? const Center(child: CircularProgressIndicator())
          : _Lookup(country: country, brand: brand),
    );
  }

  Future<void> _pickCountry(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final current = ref.read(supportCountryProvider);
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l.supportChooseCountry),
        children: [
          for (final c in supportedSupportCountries)
            ListTile(
              selected: c == current,
              title: Text(countryName(l, c)),
              onTap: () => Navigator.pop(context, c),
            ),
        ],
      ),
    );
    if (picked != null) {
      await ref.read(supportCountryProvider.notifier).set(picked);
    }
  }
}

String countryName(AppLocalizations l, String code) => switch (code) {
  'VN' => l.supportCountryVN,
  _ => code,
};

class _Lookup extends ConsumerWidget {
  const _Lookup({required this.country, required this.brand});

  final String country;
  final String brand;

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
  const _Ready({required this.ready, required this.brand});

  final SupportReady ready;
  final String brand;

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
      return ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: [
          Text(l.supportNoBrand(brand), style: theme.textTheme.titleMedium),
          const SizedBox(height: Space.lg),
          source,
        ],
      );
    }
    final open = ref.read(urlLauncherProvider);
    Future<void> launch(Uri uri) async {
      final messenger = ScaffoldMessenger.of(context);
      if (!await open(uri)) {
        messenger.showSnackBar(SnackBar(content: Text(l.errGeneric)));
      }
    }

    final phones = contact.phones;
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Text(brand, style: theme.textTheme.titleLarge),
        const SizedBox(height: Space.lg),
        if (phones.isNotEmpty) ...[
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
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
