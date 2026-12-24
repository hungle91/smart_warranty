import '../../../app/l10n/app_localizations.dart';
import '../../service_history/domain/claim.dart';

String claimStatusText(AppLocalizations l, ClaimStatus status) =>
    switch (status) {
      ClaimStatus.draft => l.claimStatusDraft,
      ClaimStatus.submitted => l.claimStatusSubmitted,
      ClaimStatus.resolved => l.claimStatusResolved,
      ClaimStatus.rejected => l.claimStatusRejected,
    };
