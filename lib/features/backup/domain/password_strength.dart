import 'backup.dart';

enum PasswordStrength { weak, fair, strong }

/// A hint for the meter only; [backupMinPasswordLength] is what blocks.
PasswordStrength passwordStrength(String password) {
  final length = password.runes.length;
  if (length < backupMinPasswordLength) return PasswordStrength.weak;
  final classes = [
    RegExp(r'[a-z]'),
    RegExp(r'[A-Z]'),
    RegExp(r'[0-9]'),
    RegExp(r'[^a-zA-Z0-9]'),
  ].where((r) => r.hasMatch(password)).length;
  if (length >= 12 && classes >= 3) return PasswordStrength.strong;
  return classes >= 2 ? PasswordStrength.fair : PasswordStrength.weak;
}
