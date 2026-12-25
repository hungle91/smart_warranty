import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

/// For an encrypted column: [plain] is not in it. Always pass the whole text,
/// since random ciphertext holds any two letters of it now and then.
Matcher hides(String plain) => predicate<List<int>>(
  (bytes) =>
      !String.fromCharCodes(bytes)
          .contains(String.fromCharCodes(utf8.encode(plain))),
  'does not hold "$plain"',
);
