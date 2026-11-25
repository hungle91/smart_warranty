import 'package:flutter/services.dart' show appFlavor;

/// Compile-time config, set via `--dart-define-from-file=env/<flavor>.json`.
abstract final class Env {
  static const isDevFlavor = appFlavor == 'dev';
  static const revenueCatApiKey = String.fromEnvironment('REVENUECAT_API_KEY');
  static const supportCdnBase = String.fromEnvironment('SUPPORT_CDN_BASE');
  static const termsUrl = String.fromEnvironment('TERMS_URL');
  static const privacyUrl = String.fromEnvironment('PRIVACY_URL');
  static const supportPubKey = String.fromEnvironment('SUPPORT_PUBKEY');
}
