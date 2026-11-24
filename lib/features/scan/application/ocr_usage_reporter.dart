import '../../../core/entitlements/ocr_quota_counter.dart';

abstract interface class OcrUsageReporter {
  void report({required bool filled});
}

/// Charges a Free scan only when it filled a field; Premium is never charged.
class QuotaOcrUsageReporter implements OcrUsageReporter {
  const QuotaOcrUsageReporter(this._counter, this._isPremium);

  final OcrQuotaCounter _counter;
  final bool Function() _isPremium;

  @override
  void report({required bool filled}) {
    if (_isPremium()) return;
    _counter.recordUse(filled: filled).ignore();
  }
}
