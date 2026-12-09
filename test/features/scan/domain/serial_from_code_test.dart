import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/features/scan/domain/serial_from_code.dart';

void main() {
  test('a labelled code gives the serial after the label', () {
    expect(serialFromCode('S/N:ABC123'), 'ABC123');
    expect(serialFromCode('SN:ABC123'), 'ABC123');
    expect(serialFromCode('s/n ABC123'), 'ABC123');
    expect(serialFromCode('Serial: ABC123'), 'ABC123');
  });

  test('a plain numeric product code is not a serial', () {
    expect(serialFromCode('8935001234567'), isNull);
    expect(serialFromCode('96385074'), isNull);
    expect(serialFromCode('036000291452'), isNull);
  });

  test('an unlabelled alphanumeric code looks like a serial', () {
    expect(serialFromCode('R5CT1234ABC'), 'R5CT1234ABC');
  });

  test('URLs, spaces and out-of-range lengths are not serials', () {
    expect(serialFromCode('https://example.com/p/R5CT1234'), isNull);
    expect(serialFromCode('HELLO WORLD 123'), isNull);
    expect(serialFromCode('AB12'), isNull);
    expect(serialFromCode('A' * 33), isNull);
    expect(serialFromCode(''), isNull);
    expect(serialFromCode('SN:${'A' * 100}'), isNull);
  });
}
