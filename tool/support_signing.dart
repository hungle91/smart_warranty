// Ed25519 signing for the support directory (design section 6.10, ADR-07).
//
//   dart run tool/support_signing.dart keygen
//   dart run tool/support_signing.dart sign <COUNTRY>.json     (reads SUPPORT_SIGNING_KEY)
//   dart run tool/support_signing.dart verify <dir> <env.json>
//
// The private key never goes in the repository; see docs/SUPPORT_DIRECTORY.md.
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:smart_warranty/features/support_directory/data/ed25519_check.dart';
import 'package:smart_warranty/features/support_directory/domain/countries.dart';
import 'package:smart_warranty/features/support_directory/domain/support_directory.dart';

Future<void> main(List<String> args) async {
  switch (args) {
    case ['keygen']:
      final pair = await Ed25519().newKeyPair();
      final seed = await pair.extractPrivateKeyBytes();
      final pub = await pair.extractPublicKey();
      stdout
        ..writeln('SUPPORT_SIGNING_KEY (keep secret): ${base64.encode(seed)}')
        ..writeln(
          'SUPPORT_PUBKEY (env/*.json):       ${base64.encode(pub.bytes)}',
        );
    case ['sign', final path]:
      final seed = base64.decode(
        Platform.environment['SUPPORT_SIGNING_KEY'] ?? '',
      );
      if (seed.length != 32) {
        _fail('SUPPORT_SIGNING_KEY must be a base64 32-byte seed');
      }
      final bytes = File(path).readAsBytesSync();
      final problems = checkSupportFile(path, bytes);
      if (problems.isNotEmpty) _fail(problems.join('\n'));
      final pair = await Ed25519().newKeyPairFromSeed(seed);
      final sig = await Ed25519().sign(bytes, keyPair: pair);
      File('$path.sig').writeAsStringSync(base64.encode(sig.bytes));
      stdout.writeln('signed $path');
    case ['verify', final dir, final envFile]:
      final env = jsonDecode(File(envFile).readAsStringSync()) as Map;
      final pub = (env['SUPPORT_PUBKEY'] as String?) ?? '';
      if (pub.isEmpty) {
        stdout.writeln('SUPPORT_PUBKEY is empty in $envFile: skipped');
        return;
      }
      final problems = <String>[];
      for (final f in Directory(dir).listSync().whereType<File>()) {
        if (!f.path.endsWith('.json')) continue;
        final bytes = f.readAsBytesSync();
        problems.addAll(checkSupportFile(f.path, bytes));
        final sig = File('${f.path}.sig');
        if (!sig.existsSync() ||
            !await verifyEd25519(
              pub,
              bytes,
              base64.decode(sig.readAsStringSync().trim()),
            )) {
          problems.add('${f.path}: missing or wrong signature, sign it again');
        }
      }
      if (problems.isNotEmpty) _fail(problems.join('\n'));
      stdout.writeln('support directory OK');
    default:
      _fail('usage: keygen | sign <file.json> | verify <dir> <env.json>');
  }
}

/// The app drops a bad entry silently; here every entry must be usable.
List<String> checkSupportFile(String path, List<int> bytes) {
  final country = path.replaceAll('\\', '/').split('/').last.split('.').first;
  if (supportCountryByCode(country) == null) {
    return [
      '$path: $country is not in supportCountries, the app never asks for it',
    ];
  }
  final dir = parseSupportDirectory(bytes, country: country);
  if (dir == null) return ['$path: not a format 1 file for $country'];
  final raw = (jsonDecode(utf8.decode(bytes)) as Map)['entries'] as List;
  return [
    // Served empty, it would read as "no details for this brand" everywhere.
    if (raw.isEmpty) '$path: no entries; publish a country only with data',
    if (raw.length != dir.entries.length)
      '$path: ${raw.length - dir.entries.length} invalid entries',
    // The app shows such an entry without its lookup link.
    if (_withLookup(raw) !=
        dir.entries.where((e) => e.warrantyCheckUrl != null).length)
      '$path: a warranty_check_url is not an https URL',
  ];
}

int _withLookup(List<Object?> raw) =>
    raw.where((e) => e is Map && e['warranty_check_url'] != null).length;

Never _fail(String message) {
  stderr.writeln(message);
  exit(1);
}
