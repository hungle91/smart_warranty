import '../../../app/l10n/app_localizations.dart';
import '../domain/insurance_report.dart';

ReportStrings reportStringsOf(AppLocalizations l) => ReportStrings(
  title: l.reportPdfTitle,
  generated: l.reportPdfGenerated('{date}'),
  owner: l.reportPdfOwner('{name}'),
  summaryItems: l.reportPdfSummaryItems('{count}'),
  summaryActive: l.reportPdfSummaryActive('{count}'),
  summaryValue: l.reportPdfSummaryValue('{amount}'),
  columnItem: l.reportPdfColumnItem,
  columnBrandModel: l.reportPdfColumnBrandModel,
  columnSerial: l.reportPdfColumnSerial,
  columnPurchased: l.reportPdfColumnPurchased,
  columnPrice: l.reportPdfColumnPrice,
  columnStatus: l.reportPdfColumnStatus,
  statusActive: l.statusActive,
  statusExpiringSoon: l.statusExpiringSoon,
  statusExpired: l.statusExpired,
  statusNone: l.statusNone,
  extendedWarranty: l.coverageKindExtended,
  appendix: l.reportPdfAppendix,
  receiptOf: l.reportPdfReceiptOf('{name}'),
  skippedImages: l.reportPdfSkippedImages('{count}'),
  footer: l.reportPdfFooter,
  page: l.reportPdfPage('{page}', '{total}'),
);
