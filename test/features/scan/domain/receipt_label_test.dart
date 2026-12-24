import 'package:flutter_test/flutter_test.dart';

import '../../../support/receipt_loader.dart';

void main() {
  final parser = loadReceiptParser();

  void reads(
    String name,
    List<String> lines, {
    String? brand,
    String? model,
    String? serial,
    List<String> locales = const ['en', 'vi', 'de', 'ja'],
  }) => test(name, () {
    for (final locale in locales) {
      final p = parser.parseLabel(lines: lines, locale: locale);
      expect(
        (p.brand?.value, p.model?.value, p.serial?.value),
        (brand, model, serial),
        reason: locale,
      );
      expect(
        (p.date, p.total, p.warranty, p.invoiceNo),
        (null, null, null, null),
      );
    }
  });

  reads(
    'codes next to their labels, without the ratings or the build date',
    [
      'SAMSUNG',
      'MODEL : WW90T504DAW/SV',
      'S/N : 0B2X5DBR700123K 220-240V~ 50Hz',
      '2023.05',
    ],
    brand: 'Samsung',
    model: 'WW90T504DAW/SV',
    serial: '0B2X5DBR700123K',
  );
  reads(
    'codes below their labels',
    ['LG Electronics', 'MODEL NO.', 'GR-B247WB', 'SERIAL NO.', '305MRKQ1A234'],
    brand: 'LG',
    model: 'GR-B247WB',
    serial: '305MRKQ1A234',
  );
  reads(
    'two columns by position',
    ['MODEL SERIAL NO.', 'GR-B247WB 305MRKQ1A234'],
    model: 'GR-B247WB',
    serial: '305MRKQ1A234',
  );
  reads('two columns with a value missing are not guessed', [
    'MODEL SERIAL NO.',
    'GR-B247WB',
  ]);
  reads(
    'both labels on one line',
    ['Model: KD-55X80J S/N: 7012345'],
    model: 'KD-55X80J',
    serial: '7012345',
  );
  reads(
    'a serial printed in groups',
    ['Panasonic', 'Model No. CU-XPU9XKH-8', 'Serial No. 45612 00789'],
    brand: 'Panasonic',
    model: 'CU-XPU9XKH-8',
    serial: '45612 00789',
  );
  reads(
    'a rating or year after a serial is not one of its groups',
    ['S/N 7012345 220 V', 'Model AB-1 2023'],
    model: 'AB-1',
    serial: '7012345',
  );
  reads('a year after a serial is dropped', [
    'S/N 7012345 2023',
  ], serial: '7012345');
  reads(
    'Dell service tag',
    ['Dell Inc.', 'Reg Model: P89F', 'Service Tag: 7XK3QT2'],
    brand: 'Dell',
    model: 'P89F',
    serial: '7XK3QT2',
  );
  reads(
    'Bosch E-Nr.',
    ['BOSCH', 'E-Nr.: WAT28401GB/01', 'FD 9804 200123'],
    brand: 'Bosch',
    model: 'WAT28401GB/01',
  );
  reads('the serial of a phone, not its IMEI', [
    'IMEI: 356789104512345',
    'S/N: R58M41ABCDE',
  ], serial: 'R58M41ABCDE');
  reads('the IMEI when there is no serial', [
    'IMEI: 356789104512345',
  ], serial: '356789104512345');
  reads('codes without a label are not guessed', [
    'TOSHIBA',
    'RAS-H10D2KCVG-V',
    '72300456',
  ], brand: 'Toshiba');
  reads(
    'labels in the language of the app',
    ['Mã máy: RT38K', 'Số seri: 0AB12345'],
    model: 'RT38K',
    serial: '0AB12345',
    locales: ['vi'],
  );
  reads('nothing on an empty label', []);
}
