import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/features/scan/domain/receipt_locales.dart';

import '../../../support/receipt_loader.dart';

final today = DateTime(2026, 11, 23);
const fixtureRoot = 'test/fixtures/ocr';

String two(int n) => n.toString().padLeft(2, '0');

void main() {
  final parser = loadReceiptParser();

  group('fixtures', () {
    final dirs = Directory(fixtureRoot).listSync().whereType<Directory>();
    for (final dir in dirs) {
      final locale = dir.uri.pathSegments.where((s) => s.isNotEmpty).last;
      final texts = dir.listSync().whereType<File>().where(
        (f) => f.path.endsWith('.txt'),
      );
      for (final txt in texts) {
        final name = txt.uri.pathSegments.last.replaceAll('.txt', '');
        test('$locale/$name', () {
          final expected = jsonDecode(
            File(txt.path.replaceAll(RegExp(r'\.txt$'), '.expected.json'))
                .readAsStringSync(),
          ) as Map<String, dynamic>;
          final fallback =
              expected['fallbackCurrency'] as String? ??
              (locale == 'vi' ? 'VND' : 'USD');
          final r = parser.parse(
            lines: txt.readAsLinesSync(),
            locale: locale,
            today: today,
            fallbackCurrency: fallback,
          );
          final date = r.date?.value;
          final actual = <String, Object?>{
            'brand': r.brand?.value,
            'model': r.model?.value,
            'serial': r.serial?.value,
            'invoiceNo': r.invoiceNo?.value,
            'date': date == null
                ? null
                : '${date.year}-${two(date.month)}-${two(date.day)}',
            'total': r.total?.value,
            'currency': r.currency?.value,
            'retailer': r.retailer?.value,
            'suggestedName': r.suggestedName?.value,
            'warrantyMonths': r.warranty?.value,
          }..removeWhere((_, v) => v == null);
          final want = Map<String, Object?>.of(expected)
            ..remove('fallbackCurrency');
          expect(actual, want);
        });
      }
    }
  });

  group('every supported locale is covered', () {
    for (final code in receiptLocales) {
      test(code, () {
        expect(
          File('assets/ocr/rules_$code.json').existsSync(),
          isTrue,
          reason: 'missing assets/ocr/rules_$code.json',
        );
        final dir = Directory('$fixtureRoot/$code');
        expect(dir.existsSync(), isTrue, reason: 'missing fixtures for $code');
        final texts = dir
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.txt'))
            .toList();
        final needed = code == 'en' || code == 'vi' ? 5 : 2;
        expect(texts.length, greaterThanOrEqualTo(needed));
        for (final t in texts) {
          expect(
            File(t.path.replaceAll(RegExp(r'\.txt$'), '.expected.json'))
                .existsSync(),
            isTrue,
            reason: '${t.path} has no expected result',
          );
        }
      });
    }

    test('no rules file for a locale outside receiptLocales', () {
      final files = Directory('assets/ocr').listSync().whereType<File>().map(
        (f) => RegExp(r'rules_(.+)\.json$').firstMatch(f.path)!.group(1),
      );
      expect(files.toSet(), receiptLocales.toSet());
    });

    test('app locales are a subset of receiptLocales', () {
      final app = AppLocalizations.supportedLocales.map(
        (l) => l.countryCode == null || l.countryCode!.isEmpty
            ? l.languageCode
            : '${l.languageCode}_${l.countryCode}',
      );
      expect(receiptLocales, containsAll(app));
    });

    test('assets are declared in pubspec', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('assets/ocr/'));
      expect(pubspec, contains('assets/brands.json'));
    });
  });
}
