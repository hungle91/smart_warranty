import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_warranty/bootstrap.dart';
import 'package:smart_warranty/core/utils/result.dart';

void main() {
  test('a keystore error asks for a restart, a missing key does not', () {
    const keystore = CryptoFailure('keystore error');
    expect(openFailureOf(null, const Err(keystore)), same(keystore));
    expect(openFailureOf(null, const Err(KeyMissingFailure())), isNull);
    expect(openFailureOf(null, Ok(Uint8List(32))), isNull);
  });

  test('a database that failed to open wins over the key', () {
    const db = UnknownFailure('db open failed');
    expect(openFailureOf(db, const Err(KeyMissingFailure())), same(db));
    expect(openFailureOf(db, Ok(Uint8List(32))), same(db));
  });
}
