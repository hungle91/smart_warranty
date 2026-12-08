import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pdf/pdf.dart';
import 'package:smart_warranty/app/l10n/app_localizations.dart';
import 'package:smart_warranty/app/locale_resolver.dart';
import 'package:smart_warranty/core/utils/money_format.dart';
import 'package:smart_warranty/features/reports/application/report_strings.dart';
import 'package:smart_warranty/features/reports/data/report_assembler.dart';
import 'package:smart_warranty/features/reports/data/report_fonts.dart';
import 'package:smart_warranty/features/reports/domain/insurance_report.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';

import '../../support/pdf_text.dart';

/// Runes `pdf` lays out as blank space without looking them up in a font.
const _spaces = {
  0x09, 0x0A, 0x0D, 0x20, 0xA0, 0x2000, 0x2001, 0x2002, 0x2003, 0x2004, //
  0x2005, 0x2006, 0x2007, 0x2008, 0x2009, 0x200A, 0x202F, 0x205F, 0x3000,
};

Iterable<String> _labels(ReportStrings s) => [
  s.title, s.generated, s.owner, s.summaryItems, s.summaryActive, //
  s.summaryValue, s.columnItem, s.columnBrandModel, s.columnSerial,
  s.columnPurchased, s.columnPrice, s.columnStatus, s.statusActive,
  s.statusExpiringSoon, s.statusExpired, s.statusNone, s.appendix,
  s.receiptOf, s.skippedImages, s.footer, s.page,
];

void main() {
  late ReportFonts fonts;
  late List<Map<int, int>> cmaps;

  setUpAll(() async {
    fonts = await loadReportFonts(
      (asset) async => File(asset).readAsBytesSync(),
    );
    cmaps = [
      for (final f in [fonts.regular, ...fonts.fallback, fonts.arabic!])
        TtfParser(ByteData.sublistView(f)).charToGlyphIndexMap,
    ];
  });

  List<String> uncovered(Iterable<String> texts) => {
    for (final t in texts)
      for (final r in t.runes)
        if (!_spaces.contains(r) && !cmaps.any((m) => m.containsKey(r)))
          'U+${r.toRadixString(16).toUpperCase()} ${String.fromCharCode(r)} in "$t"',
  }.toList();

  test('user data in Cyrillic, Greek, Arabic, Thai, Devanagari and '
      'extended Latin has a glyph', () {
    expect(
      uncovered([
        'Холодильник Атлант',
        'Ψυγείο',
        'ثلاجة سامسونج',
        'ตู้เย็น ฿',
        'फ्रिज ₹',
        'Żółć Łódź Ő ű ș ț',
      ]),
      isEmpty,
    );
  });

  test('every currency formats with a glyph in every PDF locale', () async {
    final texts = <String>[];
    for (final l in AppLocalizations.supportedLocales.map(pdfLocale).toSet()) {
      final tag = l.toString();
      await initializeDateFormatting(tag);
      texts.add(formatDate(DateTime(2026, 12, 8), tag));
      for (final c in currencyDigits.keys) {
        texts.add(formatPrice(123456789, c, tag));
      }
    }
    expect(uncovered(texts), isEmpty);
  });

  test('report labels of every PDF locale have a glyph', () {
    final texts = [
      for (final l in AppLocalizations.supportedLocales.map(pdfLocale).toSet())
        ..._labels(reportStringsOf(lookupAppLocalizations(l))),
    ];
    expect(uncovered(texts), isEmpty);
  });

  test(
    'the PDF draws non-Latin names and prices as text, in bold too',
    () async {
      final assembler =
          ReportAssembler(
            fonts: fonts,
            strings: reportStringsOf(
              lookupAppLocalizations(const Locale('ru')),
            ),
            headerLines: const [],
            summaryLines: const ['Итого: ₩1,000'],
            includePhotos: false,
            includeReceipts: false,
          )..add(
            const ReportRow(
              name: 'Холодильник',
              brandModel: 'ثلاجة',
              serial: '',
              purchased: '',
              price: '₹1,000',
              status: WarrantyStatus.none,
              statusText: 'ตู้เย็น',
            ),
          );
      final pdf = await assembler.build();
      final text = extractPdfText(pdf).replaceAll(' ', '');
      for (final s in ['Холодильник', 'Итого', '₹', '₩']) {
        expect(text, contains(s));
      }
      expect(String.fromCharCodes(pdf), contains('/NotoSans-Bold'));
    },
  );

  test('Arabic is joined and laid out right to left', () async {
    final assembler =
        ReportAssembler(
          fonts: fonts,
          strings: reportStringsOf(lookupAppLocalizations(const Locale('en'))),
          headerLines: const [],
          summaryLines: const [],
          includePhotos: false,
          includeReceipts: false,
        )..add(
          const ReportRow(
            name: 'ثلاجة',
            brandModel: 'Samsung ثلاجة 2024',
            serial: '',
            purchased: '',
            price: '',
            status: WarrantyStatus.none,
            statusText: '',
          ),
        );
    final text = extractPdfText(await assembler.build()).replaceAll(' ', '');
    // ة ج لا ث in their joined forms, last letter first.
    expect(
      '\uFE94\uFE9F\uFEFC\uFE9B'.allMatches(text).length,
      greaterThanOrEqualTo(2),
    );
    expect(text, contains('Samsung'));
  });

  test('Russian and Thai reports keep their own labels', () {
    expect(pdfLocale(const Locale('ru')), const Locale('ru'));
    expect(pdfLocale(const Locale('th')), const Locale('th'));
    expect(pdfLocale(const Locale('ja')), const Locale('en'));
    expect(pdfLocale(const Locale('hi')), const Locale('en'));
    expect(pdfLocale(const Locale('ar')), const Locale('en'));
  });
}
