import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/app/locale_resolver.dart';
import 'package:smart_warranty/features/backup/domain/auto_backup.dart';

const _dir = 'lib/app/l10n';

Map<String, dynamic> _load(String tag) =>
    jsonDecode(File('$_dir/app_$tag.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

Set<String> _placeholders(String message) {
  final marked = message.replaceAllMapped(
    RegExp(r'(?<![A-Za-z])(?:=\d+|zero|one|two|few|many|other)\s*\{'),
    (_) => '\u0001{',
  );
  return {
    for (final m in RegExp(r'\{(\w+)\s*,').allMatches(marked)) m.group(1)!,
    for (final m in RegExp(r'(?<!\u0001)\{(\w+)\}').allMatches(marked))
      m.group(1)!,
  };
}

void main() {
  final template = _load('en');
  final templateKeys = _keys(template);

  test('every supported language has an ARB file', () {
    final files = Directory(_dir)
        .listSync()
        .map((e) => e.path.replaceAll('\\', '/').split('/').last)
        .where((n) => RegExp(r'^app_[A-Za-z_]+\.arb$').hasMatch(n))
        .map((n) => n.substring(4, n.length - 4))
        .toSet();
    expect(files, appLocaleTags.toSet());
  });

  test('the spoken menu name contains the label shown in Comfort View', () {
    for (final tag in appLocaleTags) {
      final arb = _load(tag);
      expect(
        arb['menuActionsFor'] as String,
        contains(arb['menuActions'] as String),
        reason: tag,
      );
    }
  });

  test('the failing backup notice names the days the rule waits', () {
    for (final tag in appLocaleTags) {
      expect(
        _load(tag)['notifAutoBackupBodyWaiting'] as String,
        contains('${autoBackupAlertAfter.inDays}'),
        reason: tag,
      );
    }
  });

  for (final tag in appLocaleTags.where((t) => t != 'en')) {
    group('app_$tag.arb', () {
      late Map<String, dynamic> arb;
      setUpAll(() => arb = _load(tag));

      test('has exactly the template keys', () {
        final keys = _keys(arb);
        expect(templateKeys.difference(keys), isEmpty, reason: 'missing');
        expect(keys.difference(templateKeys), isEmpty, reason: 'extra');
      });

      test('has no empty values and the right @@locale', () {
        expect(arb['@@locale'], tag);
        for (final k in _keys(arb)) {
          expect((arb[k] as String).trim(), isNotEmpty, reason: k);
        }
      });

      test('keeps placeholders and plural branches', () {
        for (final k in templateKeys) {
          final source = template[k] as String;
          final translated = arb[k] as String;
          expect(_placeholders(translated), _placeholders(source), reason: k);
          if (RegExp(r'\b(plural|select)\b').hasMatch(translated)) {
            expect(translated, contains('other{'), reason: k);
          }
        }
      });
    });
  }
}
