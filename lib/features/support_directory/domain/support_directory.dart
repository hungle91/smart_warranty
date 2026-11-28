import 'dart:convert';

import '../../../core/utils/text_fold.dart';

/// Countries with a published directory (design section 6.10). A new country
/// ships with an app update, together with its name in the ARB files.
const supportedSupportCountries = ['VN'];

const supportCacheMaxAge = Duration(days: 30);

final _phone = RegExp(r'^\+?\(?[0-9][0-9 .\-()]{1,18}[0-9]$');
final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
final _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
final _region = RegExp(r'^[A-Za-z]{2}$');

class SupportContact {
  const SupportContact({
    required this.brandKey,
    required this.aliases,
    required this.supportUrl,
    required this.phones,
    required this.email,
    required this.verifiedOn,
  });

  final String brandKey;
  final List<String> aliases;
  final Uri supportUrl;

  /// The first one is the main hotline.
  final List<String> phones;
  final String? email;
  final DateTime verifiedOn;
}

class SupportDirectory {
  const SupportDirectory({
    required this.country,
    required this.version,
    required this.entries,
  });

  final String country;

  /// Only grows; a lower one than the cached file is a replay.
  final int version;
  final List<SupportContact> entries;

  /// Exact match after folding: data owners add variants as aliases.
  SupportContact? match(String? brand) {
    final key = foldForSearch(brand ?? '');
    if (key.isEmpty) return null;
    for (final e in entries) {
      if (foldForSearch(e.brandKey) == key ||
          e.aliases.any((a) => foldForSearch(a) == key)) {
        return e;
      }
    }
    return null;
  }
}

/// Null when the file as a whole cannot be used; a bad entry only drops
/// that entry.
SupportDirectory? parseSupportDirectory(
  List<int> bytes, {
  required String country,
}) {
  final Object? json;
  try {
    json = jsonDecode(utf8.decode(bytes));
  } on FormatException {
    return null;
  }
  if (json is! Map<String, Object?>) return null;
  final version = json['version'];
  final entries = json['entries'];
  if (json['format'] != 1 ||
      json['country'] != country ||
      version is! int ||
      entries is! List) {
    return null;
  }
  return SupportDirectory(
    country: country,
    version: version,
    entries: [for (final e in entries) ?_contact(e)],
  );
}

SupportContact? _contact(Object? e) {
  if (e is! Map<String, Object?>) return null;
  final key = e['brand_key'];
  final aliases = e['aliases'] ?? const <Object?>[];
  final url = Uri.tryParse(
    e['support_url'] is String ? e['support_url'] as String : '',
  );
  final phones = e['phone'] ?? const <Object?>[];
  final email = e['email'] == '' ? null : e['email'];
  final verified = _date(e['verified_on']);
  if (key is! String ||
      key.trim().isEmpty ||
      aliases is! List ||
      aliases.any((a) => a is! String) ||
      url == null ||
      url.scheme != 'https' ||
      url.host.isEmpty ||
      phones is! List ||
      phones.any((p) => p is! String || !_phone.hasMatch(p)) ||
      (email != null && (email is! String || !_email.hasMatch(email))) ||
      verified == null) {
    return null;
  }
  return SupportContact(
    brandKey: key,
    aliases: aliases.cast<String>(),
    supportUrl: url,
    phones: phones.cast<String>(),
    email: email as String?,
    verifiedOn: verified,
  );
}

DateTime? _date(Object? value) {
  final m = value is String ? _isoDate.firstMatch(value) : null;
  if (m == null) return null;
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
  final date = DateTime.utc(y, mo, d);
  return date.month == mo && date.day == d ? date : null;
}

String? supportCountryOf(String localeTag) {
  final parts = localeTag.split(RegExp('[_-]'));
  final region = parts.length > 1 ? parts.last : '';
  return _region.hasMatch(region) ? region.toUpperCase() : null;
}

Uri telUri(String phone) =>
    Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^0-9+]'), ''));
