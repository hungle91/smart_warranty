import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/default_currency.dart';
import '../../core/env.dart';
import '../../core/providers.dart';
import 'application/support_loader.dart';
import 'data/ed25519_check.dart';
import 'data/file_support_cache.dart';
import 'data/http_support_fetcher.dart';
import 'domain/support_directory.dart';

const supportCountryKey = 'support_country';

/// Off until the build carries both the CDN address and the public key.
final supportEnabledProvider = Provider<bool>(
  (ref) => Env.supportCdnBase.isNotEmpty && Env.supportPubKey.isNotEmpty,
);

final supportLoaderProvider = Provider<SupportLoader>(
  (ref) => SupportLoader(
    cache: FileSupportCache(
      () async =>
          Directory('${(await getApplicationSupportDirectory()).path}/support'),
    ),
    fetcher: HttpSupportFetcher(Env.supportCdnBase),
    verify: (data, sig) => verifyEd25519(Env.supportPubKey, data, sig),
    clock: ref.watch(clockProvider),
  ),
);

/// The saved pick, else the region of the device locale; null when neither.
final supportCountryProvider =
    NotifierProvider<SupportCountryController, String?>(
      SupportCountryController.new,
    );

class SupportCountryController extends Notifier<String?> {
  @override
  String? build() =>
      ref.read(initialSettingsProvider)[supportCountryKey] ??
      supportCountryOf(ref.read(deviceLocaleProvider));

  Future<void> set(String country) async {
    state = country;
    try {
      await ref.read(settingsStoreProvider).write(supportCountryKey, country);
    } on Object {
      // The choice still applies for this session.
    }
  }
}

/// Downloads when due; only the Brand support screen watches this.
final supportLookupProvider = FutureProvider.autoDispose
    .family<SupportLookup, String>(
      (ref, country) => ref.watch(supportLoaderProvider).load(country),
    );

/// What is already on the phone for [brand]; never downloads.
final cachedSupportContactProvider = FutureProvider.autoDispose
    .family<SupportContact?, String>((ref, brand) async {
      final country = ref.watch(supportCountryProvider);
      if (!ref.watch(supportEnabledProvider) ||
          country == null ||
          !supportedSupportCountries.contains(country)) {
        return null;
      }
      return ref.watch(supportLoaderProvider).cachedContact(country, brand);
    });
