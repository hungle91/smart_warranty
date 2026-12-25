import 'package:flutter/widgets.dart'
    show Listenable, NavigatorObserver, ValueNotifier;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/entitlements/feature_gate.dart';
import '../core/env.dart';
import '../core/widgets/reading_width.dart';
import '../features/attachments/presentation/attachment_viewer_page.dart';
import '../features/backup/presentation/auto_backup_page.dart';
import '../features/backup/presentation/auto_backup_setup_page.dart';
import '../features/backup/presentation/backup_wizard_page.dart';
import '../features/backup/presentation/restore_wizard_page.dart';
import '../features/checkup/presentation/checkup_page.dart';
import '../features/claim/presentation/claim_pack_page.dart';
import '../features/claim/presentation/claim_page.dart';
import '../features/csv/presentation/csv_export_page.dart';
import '../features/csv/presentation/csv_import_page.dart';
import '../features/gallery/backup_folder_lab.dart';
import '../features/gallery/design_gallery.dart';
import '../features/household/presentation/household_page.dart';
import '../features/items/domain/item.dart';
import '../features/items/presentation/home_page.dart';
import '../features/items/presentation/item_detail_page.dart';
import '../features/items/application/item_form_state.dart';
import '../features/items/presentation/item_form_page.dart';
import '../features/scan/presentation/code_scan_page.dart';
import '../features/scan/presentation/scan_review_page.dart';
import '../features/items/presentation/recently_deleted_page.dart';
import '../features/items/presentation/room_sweep_page.dart';
import '../features/items/presentation/same_receipt_page.dart';
import '../features/maintenance/presentation/maintenance_page.dart';
import '../features/onboarding/presentation/onboarding_page.dart';
import '../features/onboarding/providers.dart';
import '../features/legal/domain/legal_doc.dart';
import '../features/legal/presentation/legal_page.dart';
import '../features/paywall/presentation/paywall_page.dart';
import '../features/reminders/presentation/reminder_form_page.dart';
import '../features/reminders/presentation/reminders_page.dart';
import '../features/reports/presentation/ownership_page.dart';
import '../features/reports/presentation/report_export_page.dart';
import '../features/reports/presentation/reports_page.dart';
import '../features/service_history/presentation/maintenance_record_page.dart';
import '../features/service_history/presentation/repair_form_page.dart';
import '../features/service_history/presentation/service_history_page.dart';
import '../features/settings/presentation/diagnostics_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/support_directory/presentation/support_page.dart';
import '../features/taxonomy/presentation/classifier_management_page.dart';
import 'navigator_changes.dart';
import 'shell/app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(onboardingDoneProvider, (_, _) => refresh.value++);
  final router = createRouter(
    onboardingDone: () => ref.read(onboardingDoneProvider),
    refreshListenable: refresh,
    observers: [ref.read(navigatorChangesProvider)],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

/// A form or reading page. Full-bleed pages (camera, attachment viewer) and the
/// dev gallery use [GoRoute] directly; the tabs are limited by [AppShell].
GoRoute _reading({
  required String path,
  required GoRouterWidgetBuilder builder,
}) => GoRoute(
  path: path,
  builder: (context, state) => ReadingWidth(child: builder(context, state)),
);

GoRouter createRouter({
  bool Function()? onboardingDone,
  Listenable? refreshListenable,
  List<NavigatorObserver>? observers,
}) => GoRouter(
  observers: observers,
  refreshListenable: refreshListenable,
  redirect: (context, state) {
    final done = onboardingDone?.call() ?? true;
    final onOnboarding = state.matchedLocation == '/onboarding';
    // A new phone restores a backup before it has any reason to finish setup.
    final onRestore = state.matchedLocation == '/restore';
    if (!done && !onOnboarding && !onRestore) return '/onboarding';
    if (done && onOnboarding) return '/';
    return null;
  },
  routes: [
    _reading(
      path: '/onboarding',
      builder: (context, state) => const OnboardingPage(),
    ),
    _reading(
      path: '/backup',
      builder: (context, state) => const BackupWizardPage(),
    ),
    _reading(
      path: '/restore',
      builder: (context, state) => const RestoreWizardPage(),
    ),
    StatefulShellRoute(
      builder: (context, state, shell) => AppShell(shell: shell),
      navigatorContainerBuilder: (context, shell, children) =>
          FadingBranches(index: shell.currentIndex, children: children),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const HomePage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/reminders',
              builder: (context, state) => const RemindersPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/reports',
              builder: (context, state) => const ReportsPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsPage(),
              routes: [
                GoRoute(
                  path: 'categories-rooms',
                  builder: (context, state) => const ClassifierManagementPage(),
                ),
                GoRoute(
                  path: 'household',
                  builder: (context, state) => const HouseholdPage(),
                ),
                GoRoute(
                  path: 'csv-export',
                  builder: (context, state) => const CsvExportPage(),
                ),
                GoRoute(
                  path: 'auto-backup',
                  builder: (context, state) => const AutoBackupPage(),
                ),
                GoRoute(
                  path: 'diagnostics',
                  builder: (context, state) => const DiagnosticsPage(),
                ),
                GoRoute(
                  path: 'recently-deleted',
                  builder: (context, state) => const RecentlyDeletedPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    // Has a docked action bar, which the floating bar of the shell would cover.
    _reading(
      path: '/settings/csv-import',
      builder: (context, state) => const CsvImportPage(),
    ),
    _reading(
      path: autoBackupSetupPath,
      builder: (context, state) => AutoBackupSetupPage(
        passwordOnly: state.uri.queryParameters['password'] == '1',
      ),
    ),
    if (Env.isDevFlavor) ...[
      GoRoute(
        path: '/design-gallery',
        builder: (context, state) => const DesignGalleryPage(),
      ),
      GoRoute(
        path: '/backup-folder-lab',
        builder: (context, state) => const BackupFolderLabPage(),
      ),
    ],
    _reading(
      path: '/reports/ownership',
      builder: (context, state) => const OwnershipPage(),
    ),
    _reading(
      path: '/reports/export',
      builder: (context, state) => const ReportExportPage(),
    ),
    _reading(
      path: '/legal/:doc',
      builder: (context, state) => LegalPage(
        doc: LegalDoc.values.firstWhere(
          (d) => d.name == state.pathParameters['doc'],
          orElse: () => LegalDoc.privacy,
        ),
      ),
    ),
    _reading(
      path: '/paywall',
      builder: (context, state) => PaywallPage(
        reason: BlockReason.fromCode(state.uri.queryParameters['reason']),
      ),
    ),
    _reading(
      path: '/reminder/new',
      builder: (context, state) => ReminderFormPage(
        itemId: state.uri.queryParameters['item'],
        maintenance: state.uri.queryParameters['type'] == 'maintenance',
      ),
    ),
    _reading(
      path: '/reminder/:id/edit',
      builder: (context, state) =>
          ReminderFormPage(reminderId: state.pathParameters['id']),
    ),
    _reading(
      path: '/item/new',
      builder: (context, state) =>
          ItemFormPage(fromScan: state.uri.queryParameters['source'] == 'scan'),
    ),
    GoRoute(
      path: '/item/scan-code',
      builder: (context, state) => const CodeScanPage(),
    ),
    _reading(
      path: '/item/scan-review',
      builder: (context, state) => const ScanReviewPage(),
    ),
    _reading(
      path: '/item/sweep',
      builder: (context, state) => const RoomSweepPage(),
    ),
    _reading(
      path: '/item/:id',
      builder: (context, state) => ItemDetailPage(
        itemId: state.pathParameters['id']!,
        initial: switch (state.extra) {
          final Item item => item,
          _ => null,
        },
        created: state.uri.queryParameters['created'] == '1',
      ),
    ),
    _reading(
      path: '/item/:id/same-receipt',
      builder: (context, state) =>
          SameReceiptPage(itemId: state.pathParameters['id']!),
    ),
    _reading(
      path: '/item/:id/reminders',
      builder: (context, state) =>
          RemindersPage(itemId: state.pathParameters['id']!),
    ),
    _reading(
      path: '/item/:id/checkup',
      builder: (context, state) =>
          CheckupPage(itemId: state.pathParameters['id']!),
    ),
    _reading(
      path: '/item/:id/claim',
      builder: (context, state) => ClaimPage(
        itemId: state.pathParameters['id']!,
        claimId: state.uri.queryParameters['c'],
        prefill: switch (state.extra) {
          final String text => text,
          _ => null,
        },
      ),
    ),
    _reading(
      path: '/item/:id/claim-pack/:claimId',
      builder: (context, state) => ClaimPackPage(
        itemId: state.pathParameters['id']!,
        claimId: state.pathParameters['claimId']!,
      ),
    ),
    _reading(
      path: '/item/:id/service',
      builder: (context, state) =>
          ServiceHistoryPage(itemId: state.pathParameters['id']!),
    ),
    _reading(
      path: '/item/:id/service/repair',
      builder: (context, state) => RepairFormPage(
        itemId: state.pathParameters['id']!,
        repairId: state.uri.queryParameters['r'],
        date: switch (state.extra) {
          final DateTime date => date,
          _ => null,
        },
      ),
    ),
    _reading(
      path: '/item/:id/service/maintenance/:recordId',
      builder: (context, state) => MaintenanceRecordPage(
        itemId: state.pathParameters['id']!,
        recordId: state.pathParameters['recordId']!,
      ),
    ),
    _reading(
      path: '/item/:id/maintenance',
      builder: (context, state) =>
          MaintenancePage(itemId: state.pathParameters['id']!),
    ),
    _reading(
      path: '/item/:id/support',
      builder: (context, state) =>
          SupportPage(itemId: state.pathParameters['id']!),
    ),
    _reading(
      path: '/item/:id/edit',
      builder: (context, state) => ItemFormPage(
        itemId: state.pathParameters['id'],
        focus: ItemField.values.asNameMap()[state.uri.queryParameters['focus']],
      ),
    ),
    GoRoute(
      path: '/attachment/:id',
      builder: (context, state) =>
          AttachmentViewerPage(attachmentId: state.pathParameters['id']!),
    ),
  ],
);
