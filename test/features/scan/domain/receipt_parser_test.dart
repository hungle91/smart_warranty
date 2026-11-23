import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/scan/domain/parsed_receipt.dart';

import '../../../support/receipt_loader.dart';

final today = DateTime(2026, 11, 23);

void main() {
  final parser = loadReceiptParser();

  ParsedReceipt parse(
    List<String> lines, {
    String locale = 'en',
    String fallback = 'USD',
  }) => parser.parse(
    lines: lines,
    locale: locale,
    today: today,
    fallbackCurrency: fallback,
  );

  group('date', () {
    final cases = <String, (String, List<String>, DateTime)>{
      'labelled dd/MM/yyyy': ('en', ['Date: 04/03/2025'], DateTime(2025, 3, 4)),
      'vi label with dots': ('vi', ['Ngày 04.03.2025'], DateTime(2025, 3, 4)),
      'iso': ('en', ['2025-03-04 10:15'], DateTime(2025, 3, 4)),
      'd MMM yyyy': ('en', ['Purchased 4 Mar 2025'], DateTime(2025, 3, 4)),
      'MMMM d, yyyy': ('en', ['March 4, 2025'], DateTime(2025, 3, 4)),
      'vi words': ('vi', ['Ngày 04 tháng 03 năm 2025'], DateTime(2025, 3, 4)),
      'falls back to MM/dd when dd/MM is invalid': (
        'en',
        ['Date 12/25/2025'],
        DateTime(2025, 12, 25),
      ),
      'date on the line after the label': (
        'en',
        ['Date', '04/03/2025'],
        DateTime(2025, 3, 4),
      ),
      'ascii digits from fullwidth input': (
        'en',
        ['Date: ２０２５-０３-０４'],
        DateTime(2025, 3, 4),
      ),
    };
    cases.forEach((name, c) {
      test(name, () {
        expect(parse(c.$2, locale: c.$1).date?.value, c.$3);
      });
    });

    test('future dates are dropped', () {
      expect(parse(['Date: 04/03/2099']).date, isNull);
    });

    test('labelled date beats an earlier unlabelled one', () {
      final r = parse(['Printed 01/02/2025', 'Date: 04/03/2025']);
      expect(r.date?.value, DateTime(2025, 3, 4));
      expect(r.date!.confidence, greaterThan(0.8));
    });

    test('a print date never beats the purchase date', () {
      final r = parse([
        'Date printed: 25/12/2025',
        'Purchase date: 04/03/2025',
      ]);
      expect(r.date?.value, DateTime(2025, 3, 4));
      final vi = parse([
        'Ngày in: 25/12/2025',
        'Ngày bán: 04/03/2025',
      ], locale: 'vi');
      expect(vi.date?.value, DateTime(2025, 3, 4));
    });

    test('a print date alone is not taken as the purchase date', () {
      expect(parse(['Printed: 25/12/2025']).date, isNull);
      expect(parse(['Date printed: 25/12/2025']).date, isNull);
    });

    test('unlabelled date has lower confidence', () {
      expect(parse(['2025-03-04']).date!.confidence, lessThan(0.7));
    });

    test('impossible dates are ignored', () {
      expect(parse(['Date: 31/02/2025']).date, isNull);
    });
  });

  group('total and currency', () {
    test('vi receipt picks the grand total, not tax or cash', () {
      final r = parse(
        [
          'Cộng tiền hàng 13.627.272',
          'Thuế GTGT 10% 1.362.728',
          'Tổng cộng 14.990.000 ₫',
          'Tiền khách đưa 15.000.000',
        ],
        locale: 'vi',
        fallback: 'VND',
      );
      expect(r.total?.value, 14990000);
      expect(r.currency?.value, 'VND');
      expect(r.total!.confidence, greaterThan(0.8));
    });

    test('en receipt picks total, not subtotal, cash or change', () {
      final r = parse([
        'Subtotal \$1,199.00',
        'Tax \$100.00',
        'Total \$1,299.00',
        'Cash \$1,300.00',
        'Change \$1.00',
      ]);
      expect(r.total?.value, 129900);
      expect(r.currency?.value, 'USD');
    });

    test('amount on the line after the label', () {
      expect(parse(['TOTAL', '\$129.00']).total?.value, 12900);
    });

    test(
      'no currency on the receipt uses the fallback with lower confidence',
      () {
        final r = parse(['Total 25.50'], fallback: 'EUR');
        expect(r.total?.value, 2550);
        expect(r.currency?.value, 'EUR');
        expect(r.currency!.confidence, lessThan(0.6));
      },
    );

    test('separator meaning follows the currency exponent', () {
      expect(parse(['Total 1.250'], fallback: 'VND').total?.value, 1250);
      expect(parse(['Total 1.250'], fallback: 'USD').total?.value, 125000);
      expect(parse(['Total 1.250'], fallback: 'KWD').total?.value, 1250);
    });

    final formats = <String, (String, String, int)>{
      'vi thousands': ('Total 14.990.000 VND', 'VND', 14990000),
      'en decimals': ('Total \$1,299.00', 'USD', 129900),
      'de decimal comma': ('Total 1.299,00 EUR', 'EUR', 129900),
      'space thousands': ('Total 1 299,00 €', 'EUR', 129900),
      'apostrophe thousands': ("Total CHF 1'299.00", 'CHF', 129900),
      'indian grouping': ('Total ₹1,29,999.00', 'INR', 12999900),
      'no decimals for yen': ('Total ¥12,800', 'JPY', 12800),
      'prefix code': ('Total USD 12.50', 'USD', 1250),
      'brazil symbol': ('Total R\$ 1.299,90', 'BRL', 129990),
      'arabic-indic digits': ('Total ١٢٫٥٠ USD', 'USD', 1250),
    };
    formats.forEach((name, c) {
      test(name, () {
        final r = parse([c.$1], fallback: 'XXX_UNUSED'.substring(0, 3));
        expect(r.total?.value, c.$3);
        expect(r.currency?.value, c.$2);
      });
    });

    test('an ISO-looking word far from the amount is not the currency', () {
      final r = parse([
        'TOTAL 12.50 THANK YOU FOR SHOPPING ALL DAY',
      ], fallback: 'EUR');
      expect(r.currency?.value, 'EUR');
    });

    test('ambiguous dollar sign follows the locale rules', () {
      expect(parse(['Total \$10.00']).currency?.value, 'USD');
    });

    test('total labels with an ignore word next to them are skipped', () {
      expect(parse(['Total items: 3']).total, isNull);
      expect(parse(['Total tax 10.00']).total, isNull);
      expect(parse(['Sub total 10.00']).total, isNull);
    });

    test('a qualifier after the label is not an ignore word', () {
      expect(parse(['Total (incl. VAT) €1.299,00']).total?.value, 129900);
      expect(parse(['Total incl. VAT: 1.299,00 €']).total?.value, 129900);
    });

    test('only the first amount after the label counts on a line', () {
      expect(parse(['Total 5,000 Cash 10,000']).total?.value, 500000);
    });

    test('a percentage next to the label is not the total', () {
      expect(
        parse([
          'Total (incl. 10% VAT) 14.990.000',
        ], fallback: 'VND').total?.value,
        14990000,
      );
      expect(parse(['Total 10% 1.299,00 EUR']).total?.value, 129900);
    });

    test('a bare total label does not borrow the cash line below it', () {
      expect(parse(['TOTAL', 'Cash 2,000,000']).total, isNull);
    });

    test('amounts without any total label are not guessed', () {
      expect(parse(['Samsung', '14.990.000']).total, isNull);
    });
  });

  group('model, serial, invoice', () {
    test('same line', () {
      final r = parse([
        'Model No: UA55AU7002',
        'S/N: 0123ABCD456',
        'Invoice No: INV-2025-001',
      ]);
      expect(r.model?.value, 'UA55AU7002');
      expect(r.serial?.value, '0123ABCD456');
      expect(r.invoiceNo?.value, 'INV-2025-001');
      expect(r.serial!.confidence, greaterThan(0.8));
    });

    test('value on the next line has lower confidence', () {
      final r = parse(['Serial number', 'R58N1234567']);
      expect(r.serial?.value, 'R58N1234567');
      expect(r.serial!.confidence, lessThan(0.8));
    });

    test('serial and invoice need a digit, model does not', () {
      final r = parse(['Serial: ABCDEF', 'Invoice: PAID', 'Model: Galaxy']);
      expect(r.serial, isNull);
      expect(r.invoiceNo, isNull);
      expect(r.model?.value, 'Galaxy');
    });

    test('model prefers a token with a digit', () {
      expect(
        parse(['Model Name: Smart TV UA55AU7002']).model?.value,
        'UA55AU7002',
      );
    });

    test('a label is never taken as the value', () {
      expect(parse(['Serial: Model No']).serial, isNull);
    });

    test('a price on the next line is not a serial number', () {
      expect(parse(['Serial:', '1,299.00']).serial, isNull);
    });

    test('invoice date line gives no invoice number', () {
      expect(parse(['Invoice date: 04/03/2025']).invoiceNo, isNull);
      expect(parse(['Invoice date: 4 Mar 2025']).invoiceNo, isNull);
    });

    test('several different values lower the confidence', () {
      final one = parse(['S/N: AB12345']).serial!.confidence;
      final two = parse(['S/N: AB12345', 'Serial: ZZ99999']).serial!;
      expect(two.value, 'AB12345');
      expect(two.confidence, lessThan(one));
    });

    test('vi labels', () {
      final r = parse([
        'Số máy: 358123456789012',
        'Số hóa đơn: 0001234',
        'Mã model: QA55Q60',
      ], locale: 'vi');
      expect(r.serial?.value, '358123456789012');
      expect(r.invoiceNo?.value, '0001234');
      expect(r.model?.value, 'QA55Q60');
    });

    test('vi bare "Số:" is an invoice number but "Số lượng" is not', () {
      expect(parse(['Số: 0012345'], locale: 'vi').invoiceNo?.value, '0012345');
      expect(parse(['Số lượng: 12345'], locale: 'vi').invoiceNo, isNull);
    });

    test('labels still match when OCR drops the accents', () {
      expect(
        parse(['So may: 358123456789012'], locale: 'vi').serial?.value,
        '358123456789012',
      );
    });
  });

  group('brand, retailer, suggested name', () {
    test('vi', () {
      final r = parse([
        'ĐIỆN MÁY XANH',
        'Tivi SAMSUNG 55 inch UA55AU7002',
      ], locale: 'vi');
      expect(r.brand?.value, 'Samsung');
      expect(r.retailer?.value, 'Điện Máy Xanh');
      expect(r.suggestedName?.value, 'Tivi Samsung');
    });

    test('en', () {
      final r = parse(['BEST BUY #123', 'LG 65" OLED TV']);
      expect(r.brand?.value, 'LG');
      expect(r.retailer?.value, 'Best Buy');
      expect(r.suggestedName?.value, 'TV LG');
    });

    test('brand needs a word boundary and an alias counts', () {
      expect(parse(['Belgrade market']).brand, isNull);
      expect(parse(['Hewlett Packard printer']).brand?.value, 'HP');
    });

    test('a hotline line is not a product category', () {
      final r = parse([
        'Điện thoại: 028 3822 1234',
        'Tivi Samsung 55 inch',
      ], locale: 'vi');
      expect(r.suggestedName?.value, 'Tivi Samsung');
      expect(
        parse([
          'ĐT hỗ trợ - Điện thoại: 1800 1060',
        ], locale: 'vi').suggestedName,
        isNull,
      );
    });

    test('brand only gives the brand as name, category only the label', () {
      expect(parse(['Sony']).suggestedName?.value, 'Sony');
      expect(parse(['Dishwasher 12 place']).suggestedName?.value, 'Dishwasher');
    });
  });

  group('locale and empty input', () {
    test('unknown locale falls back to en', () {
      final r = parse(['Date: 04/03/2025', 'Total \$10.00'], locale: 'sv');
      expect(r.date?.value, DateTime(2025, 3, 4));
      expect(r.total?.value, 1000);
    });

    test('region falls back to the language then en', () {
      final r = parse(['Ngày 04.03.2025'], locale: 'vi_VN');
      expect(r.date?.value, DateTime(2025, 3, 4));
    });

    test('no text, or text without labels, gives an empty result', () {
      expect(parse(const []).isEmpty, isTrue);
      expect(parse(['hello world', 'nothing useful 123']).isEmpty, isTrue);
      expect(parse(['', '   ']).isEmpty, isTrue);
    });
  });
}
