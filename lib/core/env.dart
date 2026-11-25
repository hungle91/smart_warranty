import 'package:flutter/services.dart' show appFlavor;

/// Compile-time config, set via `--dart-define-from-file=env/<flavor>.json`.
abstract final class Env {
  static const isDevFlavor = appFlavor == 'dev';
  static const revenueCatApiKey = String.fromEnvironment('REVENUECAT_API_KEY');
  static const supportCdnBase = String.fromEnvironment('SUPPORT_CDN_BASE');
  static const termsUrl = String.fromEnvironment(
    'TERMS_URL',
    defaultValue: 'https://smart-warranty.xocami.com/terms/',
  );
  static const privacyUrl = String.fromEnvironment(
    'PRIVACY_URL',
    defaultValue: 'https://smart-warranty.xocami.com/privacy/',
  );
  static const supportEmail = String.fromEnvironment(
    'SUPPORT_EMAIL',
    defaultValue: 'support@xocami.com',
  );
  static const playStoreId = 'com.xocami.smart_warranty';
  static const supportPubKey = String.fromEnvironment('SUPPORT_PUBKEY');
}
