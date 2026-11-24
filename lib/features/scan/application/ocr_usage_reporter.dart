/// S5 overrides this to charge a Free scan only when [filled] is true.
abstract interface class OcrUsageReporter {
  void report({required bool filled});
}

class NoopOcrUsageReporter implements OcrUsageReporter {
  const NoopOcrUsageReporter();

  @override
  void report({required bool filled}) {}
}
