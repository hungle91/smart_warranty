import '../../../app/l10n/app_localizations.dart';
import '../../../core/utils/result.dart';
import '../domain/household_member.dart';

String memberErrorText(AppLocalizations l, AppFailure failure) {
  if (failure is ValidationFailure && failure.errors.isNotEmpty) {
    return switch (failure.errors.first) {
      MemberError.nameRequired => l.errNameRequired,
      MemberError.nameTooLong => l.errNameTooLong,
      MemberError.nameDuplicate => l.errNameDuplicate,
      MemberError.roleTooLong => l.errRoleTooLong,
      _ => l.errGeneric,
    };
  }
  return l.errGeneric;
}
