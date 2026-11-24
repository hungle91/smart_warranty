import '../settings_store.dart';
import '../utils/clock.dart';

/// Free receipt-scan uses in the current local calendar month. Callers report
/// a use only after a scan filled at least one field.
class OcrQuotaCounter {
  OcrQuotaCounter(this._settings, this._clock);

  static const usesKey = 'ocr_free_uses';
  static const monthKey = 'ocr_free_month';

  final SettingsStore _settings;
  final Clock _clock;

  String get _month {
    final n = _clock();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}';
  }

  Future<int> used() async {
    if (await _settings.read(monthKey) != _month) return 0;
    return int.tryParse(await _settings.read(usesKey) ?? '') ?? 0;
  }

  Future<void> recordUse({required bool filled}) async {
    if (!filled) return;
    final next = await used() + 1;
    await _settings.write(monthKey, _month);
    await _settings.write(usesKey, '$next');
  }
}
