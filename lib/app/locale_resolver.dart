import 'dart:ui' show Locale;

import 'l10n/app_localizations.dart';

const localeKey = 'locale';

/// Picker order, and the tag each locale is stored under.
const appLocaleTags = [
  'vi',
  'en',
  'zh',
  'zh_TW',
  'ja',
  'ko',
  'es',
  'fr',
  'de',
  'pt',
  'ru',
  'ar',
  'hi',
  'id',
  'th',
  'ms',
  'it',
  'tr',
  'pl',
  'nl',
];

/// Each language in its own script, so a user can find theirs.
const languageNames = {
  'vi': 'Tiếng Việt',
  'en': 'English',
  'zh': '简体中文',
  'zh_TW': '繁體中文',
  'ja': '日本語',
  'ko': '한국어',
  'es': 'Español',
  'fr': 'Français',
  'de': 'Deutsch',
  'pt': 'Português',
  'ru': 'Русский',
  'ar': 'العربية',
  'hi': 'हिन्दी',
  'id': 'Bahasa Indonesia',
  'th': 'ไทย',
  'ms': 'Bahasa Melayu',
  'it': 'Italiano',
  'tr': 'Türkçe',
  'pl': 'Polski',
  'nl': 'Nederlands',
};

String localeTag(Locale l) => l.countryCode == null || l.countryCode!.isEmpty
    ? l.languageCode
    : '${l.languageCode}_${l.countryCode}';

Locale localeFromTag(String tag) {
  final parts = tag.split(RegExp('[_-]'));
  return parts.length > 1 && parts[1].isNotEmpty
      ? Locale(parts[0], parts[1])
      : Locale(parts[0]);
}

const _traditionalRegions = {'TW', 'HK', 'MO'};

/// [stored] is the user's pick (`null` or empty: follow the device).
Locale resolveLocale(
  String? stored,
  Locale platform, {
  Iterable<Locale>? supported,
}) {
  final tags = {
    for (final l in supported ?? AppLocalizations.supportedLocales)
      localeTag(l),
  };
  if (stored != null && tags.contains(stored)) return localeFromTag(stored);
  if (platform.languageCode == 'zh') {
    final traditional =
        platform.scriptCode == 'Hant' ||
        _traditionalRegions.contains(platform.countryCode);
    final tag = traditional ? 'zh_TW' : 'zh';
    return tags.contains(tag) ? localeFromTag(tag) : const Locale('en');
  }
  return tags.contains(platform.languageCode)
      ? Locale(platform.languageCode)
      : const Locale('en');
}

const _pdfFontLanguages = {
  'vi', 'en', 'es', 'fr', 'de', 'pt', 'id', 'ms', 'it', 'tr', 'pl', 'nl', //
  'ru', 'th',
};

/// Languages whose labels the embedded PDF fonts draw well. CJK labels need
/// a downloaded font, which the report export handles; Devanagari and
/// Arabic need shaping or right-to-left layout the report does not do, so
/// those fall back to English labels.
Locale pdfLocale(Locale l) =>
    _pdfFontLanguages.contains(l.languageCode) ? l : const Locale('en');
