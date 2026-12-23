import 'package:freezed_annotation/freezed_annotation.dart';

import 'money.dart';

part 'coverage.freezed.dart';

/// The codes are stored; a kind is added here, never renamed.
enum CoverageKind {
  extendedWarranty('EXTENDED_WARRANTY'),
  returnWindow('RETURN_WINDOW');

  const CoverageKind(this.code);

  final String code;

  static CoverageKind? fromCode(String code) {
    for (final k in values) {
      if (k.code == code) return k;
    }
    return null;
  }
}

const maxCoveragesPerItem = 10;
const coverageTextLimit = 80;

/// A further period that protects an item, next to its own warranty. Both
/// days are inclusive.
@freezed
abstract class Coverage with _$Coverage {
  const factory Coverage({
    required String id,
    required CoverageKind kind,
    String? label,
    required DateTime start,
    required DateTime end,
    String? provider,
    Money? cost,
  }) = _Coverage;
}
