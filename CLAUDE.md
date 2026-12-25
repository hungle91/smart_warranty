# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Rules

- Trao đổi với user bằng tiếng Việt. Chỉ dùng ngôn ngữ khác khi user yêu cầu.
- Mọi file tài liệu tạo ra đều lưu trong thư mục `docs/`. Nếu cần lưu ở nơi khác, hỏi user trước khi lưu.
- Hạn chế comment trong code. Chỉ comment khi cần giải thích lý do mà code không tự thể hiện.
- Chừa chỗ cho iOS: máy build (Mac mini) đã có, bản iOS sẽ sớm triển khai (#297). Mọi plan và thay đổi phải nói rõ iOS sẽ làm thế nào, giữ mã nền tảng sau interface ở tầng Data, và theo các quy tắc ở `docs/SYSTEM_DESIGN.md` §3.5.

## Project state

Smart Warranty: local-first, privacy-first warranty tracker for household assets. Flutter, **Android only for now** (only `android/` exists; iOS comes soon, so new work must leave room for it, see `docs/SYSTEM_DESIGN.md` §3.5). Package/app id `com.xocami.smart_warranty`, `minSdk = 26`.

The app is publicly released on Google Play (https://play.google.com/store/apps/details?id=com.xocami.smart_warranty). Real users hold data: a schema change needs a tested migration, `.swbackup` files from released versions must still restore, and published files the app downloads (`fonts/v1/`, `legal/*.md`) must stay compatible with old builds.

The MVP sprints S1–S6 are in code (items, taxonomy, attachments, warranty status, reminders + notifications, OCR/barcode scan, FeatureGate/RevenueCat/paywall, App Lock, PDF report, `.swbackup` backup/restore, CSV), plus S7.1 (Comfort View, theme, dynamic color), S7.2 (onboarding), S7.4 (analytics/Firebase, removed again), S7.6 (accessibility + golden tests), S7.7 (flavors, signing, CI). Still empty (`.gitkeep` only): `lib/core/notifications`, `lib/features/providers` (v1.1). The design docs are the source of truth for what to build:

- `docs/SYSTEM_DESIGN.md` (Vietnamese) — architecture, data model (§4), business rules (§5), components (§6), ADRs (§15), roadmap/sprints (§14), requirement→module trace (§16).
- `docs/UI_UX_DESIGN.md`, `docs/design/*.html|png` (screen mockups), `docs/design/design-tokens.md` (colors/spacing/type tokens).
- `docs/ANDROID_PERMISSIONS.md` (reviewed manifest permissions), `docs/QA_TALKBACK.md` (manual TalkBack review).

Read the relevant design section before implementing a feature; code comments reference sections (e.g. "design section 10", "design-tokens.md 1.3").

## Landing page

`web/IntroductionPage/`: site tĩnh giới thiệu app, chạy tại https://smart-warranty.xocami.com (privacy: `/privacy/`, terms: `/terms/`, nhận `?language=<locale>`). Độc lập với Flutter. Chuỗi trong `content/<locale>.json`, legal build từ `docs/legal` bằng `node tools/build.mjs`. `fonts/v1/` là font CJK app tải khi xuất PDF (không sửa tại chỗ, hash ghim trong app). Xem `web/IntroductionPage/README.md`.

## Commands

```powershell
flutter pub get
flutter run --flavor dev --dart-define-from-file=env/dev.json
flutter analyze                      # CI uses `dart analyze`
dart format --set-exit-if-changed .
flutter test                         # all
flutter test test/widget_test.dart   # single file
flutter test --plain-name "app boots to Home"   # single test by name
flutter build appbundle --flavor prod --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols
flutter test --coverage; dart run tool/check_domain_coverage.dart   # CI gate: domain >= 90%
dart run tool/check_manifest.dart build/app/intermediates/merged_manifests/prodRelease/processProdReleaseManifest/AndroidManifest.xml android/permissions.allowlist
flutter test --tags golden           # UI goldens (compare on Linux only, skipped elsewhere)
flutter test --tags perf --run-skipped   # benchmarks (restore speed), skipped by default
```

- Android has two flavors, `dev` (id suffix `.dev`, app name "Smart Warranty Dev") and `prod`; every Android run/build needs `--flavor`. Pair `dev` with `env/dev.json` and `prod` with `env/prod.json`.
- A release build refuses to run without signing: set `ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` (or `android/key.properties` with `storeFile`, `storePassword`, `keyAlias`, `keyPassword`, which is gitignored; the environment wins when `ANDROID_KEYSTORE_PATH` is set). `ALLOW_UNSIGNED_RELEASE=true` builds an unsigned bundle (CI sets it on PRs, and on `main` pushes when the `ANDROID_KEYSTORE_BASE64` secret is missing; a `v*` tag without it fails). Release is minified with R8 (`android/app/proguard-rules.pro`).
- CI is `.github/workflows/ci.yml` (Flutter 3.50.1, JDK 21). `.github/workflows/update-goldens.yml` is a manual workflow that regenerates `test/goldens/*.png` (`flutter test --tags golden --update-goldens`, `GOLDEN_FORCE=1`) and uploads them as an artifact to commit. `.github/workflows/osv.yml` scans `pubspec.lock` with OSV-Scanner on PRs, `main` pushes and weekly; a finding fails it, and an accepted one goes in `osv-scanner.toml` `IgnoredVulns` with a reason. A new plugin's permissions must be reviewed against `docs/ANDROID_PERMISSIONS.md` and added to `android/permissions.allowlist`.
- No analytics or crash reporting: Firebase was removed. Re-adding it means new permissions to review and a Data safety declaration.

- Generated code is **committed**: `lib/core/db/app_database.g.dart` (`drift_dev`) and `*.freezed.dart` (`freezed`). `riverpod_generator` and `json_serializable` are declared but unused (providers are hand-written). After changing annotated code: `dart run build_runner build --delete-conflicting-outputs`.
- DB schema is v10 (`AppDatabase.latestSchemaVersion`, migrations in `lib/core/db/app_database.dart`). Schema dumps live in `drift_schemas/`, generated migration helpers in `test/generated_migrations/`, checked by `test/core/schema_test.dart`. A schema change needs a version bump, a migration step, a new dump and regenerated helpers.
- l10n: ARB files in `lib/app/l10n/` (`app_en.arb` is the template, `app_vi.arb`). `flutter: generate: true` regenerates `app_localizations*.dart` on build/`flutter gen-l10n`. Those generated files are **committed** but excluded from analysis (`analysis_options.yaml`). All 20 languages of `SYSTEM_DESIGN.md` NFR-07 have an ARB file (`en` is default; everything except `en`/`vi` is machine-translated and not yet reviewed by native speakers, terminology in `docs/I18N_GLOSSARY.md`). The user's pick is the `locale` setting (`lib/app/locale_resolver.dart`); `test/i18n/` checks ARB keys/placeholders, hard-coded display strings in `presentation/`, and left/right layout APIs. OCR rules (`assets/ocr/rules_<locale>.json`) and fixtures (`test/fixtures/ocr/<locale>/`) exist for all 20. The PDF embeds Be Vietnam Pro plus Noto fallbacks (`lib/features/reports/data/report_fonts.dart`: Latin extras, Greek, Cyrillic, currency signs, Thai, Devanagari; text with Arabic letters is set right to left in Noto Sans Arabic). CJK fonts are too large to ship: `lib/features/reports/domain/cjk_fonts.dart` picks Noto Sans JP/KR/SC/TC from the data and locale, the export page offers to download them from `<SUPPORT_CDN_BASE>/fonts/v1/` (`PdfFontStore`, size and SHA-256 pinned in `FontPack`, kept in application support), and ja/zh/zh_TW/ko labels are used only once their font is on the device. `pdfLocale` keeps English labels for hi/ar.
- Build-time config via `--dart-define-from-file=env/dev.json|prod.json`, read through `lib/core/env.dart` (`Env.revenueCatApiKey`, `supportCdnBase`, `supportPubKey`; `Env.isDevFlavor` comes from `appFlavor`). These are public SDK keys, not secrets; values are currently empty.

## Architecture

Feature-first + layered (design §3.2): Presentation → Application → Domain ← Data. Each feature under `lib/features/<name>/` has the subset of `domain/ application/ data/ presentation/` it needs, plus a `providers.dart`. Rules that matter:

- **Domain** is pure Dart (no Flutter imports): `freezed` immutable entities (`Item`, `Reminder`, `ParsedReceipt`), value objects (`Money`, `WarrantyPeriod` = `WarrantyMonths | WarrantyUntil`), pure rules (`warrantyInfoOf`, `planWarrantyReminders`, `validateItem`, `FeatureGate`).
- **Presentation** never touches DB or plugins directly; goes through Application use cases via Riverpod (`flutter_riverpod`, hand-written `Provider`/`Notifier`s).
- Errors: `Result<T>` = `Ok<T> | Err<T>` carrying an `AppFailure` subtype (`lib/core/utils/result.dart`).
- Data conventions from ADRs: UUID TEXT primary keys, money as integer minor units, `items`/`attachments`/`coverages` (and, unused so far, `categories`/`rooms`/`household_members`) carry `rev` + `deleted_at` (future sync), per-field + per-file encryption with a Keystore-wrapped DEK (not SQLCipher), notification rolling window of 50.
- Coverages (#272): an item's own warranty stays in `items.warranty_months`/`warranty_end`; extended warranties and the return window are rows of `coverages` (`Item.coverages`). Status, filters, sorting, reminders, PDF and the CSV `status` use the coverage end (`Item.coverageEnd`, column `items.coverage_end`, kept by `AppDatabase.refreshCoverageEnd`), never `warrantyEnd`. A return window gets `RETURN_AUTO` reminders (`planReturnReminders`).
- Claims (#279): a warranty claim is a row of `service_events` with type `CLAIM` (`lib/features/service_history`: `Claim`, `ClaimRepository`; page and controller in `lib/features/claim`). One open claim per item. Fault photos are attachments of kind `FAULT_PHOTO` with a `service_event_id`; `watchByItem` and the product photo leave out every file that has one. The follow-up is a plain custom reminder whose id the claim keeps. Repairs (#280) share the table; maintenance (#281) adds its own columns to it. The Claim Pack (`ClaimPackExporter`, gate `PdfReport`) is the PDF of one claim; it shares fonts, `ReportType`, `shrinkImage` and the CJK font download (`fontDownloadProvider`, `ensureReportFonts`) with the insurance report and is kept in memory until the user shares or saves it.
- Repairs and service history (#280): a repair is a row of `service_events` with type `REPAIR` (`lib/features/service_history`: `Repair`, `RepairRepository`, `RepairController`, `serviceTimeline`; pages `ServiceHistoryPage` and `RepairFormPage`). Its bills are attachments of kind `SERVICE_BILL` with a `service_event_id`, outside the item's file limit: 1 per repair on Free, 5 on Premium (`repairBillLimit`). A repair's own warranty (`repair_warranty_end`) never moves `coverage_end`; it gets `REPAIR_WARRANTY` reminders 7 and 0 days ahead (`planRepairReminders`, ids `repair:<repairId>:<offset>`), Premium only: `DriftReminderSync` takes `isPremium`, or reads `entitlement_cache` through `entitlementOfCache` where there is no `EntitlementService`. Not in the PDF report, the Claim Pack or CSV yet.
- Maintenance (#281): a plan is an open `reminders` row of type `MAINTENANCE` (`maintenance:<uuid>`, always repeats), user-made like `CUSTOM` (`Reminder.isUserMade`), never touched by the planner; there is no plans table. Done goes through `ReminderStore.complete`, which in one transaction closes it, writes a `service_events` row of type `MAINTENANCE` with the same UUID and adds the next one, due today + interval; `reopen` undoes all three. The event holds no title: `DriftMaintenanceRepository` reads it from the closed reminder, because notification actions have no DEK. Suggestions per category are Dart constants (`maintenanceTasksOf`) with ARB texts. Free: 3 items with a plan (`AddMaintenance`, `maintenance_limit`). Not in the PDF report or CSV yet.
- Launcher shortcuts and "Add to calendar" (#282, design §6.19; the home screen widget is #309): `lib/features/shortcuts` publishes three dynamic shortcuts through `quick_actions` (`AppShortcut`, `ShortcutGateway`; `ShortcutLabels` re-publishes them when the shown language changes). A shortcut opens as a notification link: `sw://add`, `sw://scan`, `sw://search`; the last two land on Home and hand it a `HomeRequest` (`homeRequestProvider`, taken once). `lib/features/calendar`: `AddToCalendar` opens the calendar app's new-event screen (`CalendarGateway`, `Intent.ACTION_INSERT`, no permission) and shares an `.ics` file (`allDayEventIcs`) only when no app takes it, because Android calendar apps do not open a shared `.ics`. Two entry points: the warranty end (`coverageEnd`) on the item detail, and a maintenance plan's due day in its menu on `/item/:id/maintenance` (one event, not repeating).
- Stack: `go_router`, `drift` (+ `sqlite3`), `freezed`, `intl`, `logging`, `cryptography` + `flutter_secure_storage`, `flutter_local_notifications` + `workmanager`, `google_mlkit_text_recognition`, `mobile_scanner`, `purchases_flutter`, `local_auth`, `pdf`/`printing`, `archive`, `csv`.

Current wiring:

- `lib/main.dart` → `bootstrap()` (`lib/bootstrap.dart`) → `UncontrolledProviderScope(ProviderContainer(overrides: …), SmartWarrantyApp)`. Before the first frame: DEK (`KeyManager`), DB open + seed defaults + settings, global error handlers (`FlutterError.onError`, `PlatformDispatcher.onError` record `last_app_error`), entitlement cache. After the first frame: RevenueCat init, search-key reindex (one transaction), `ReminderSync.syncAll`, notification launch link, daily `workmanager` job, temp dir cleanup (`TempDirs` in `lib/core/files/temp_dirs.dart`; the daily job also removes copies older than 1 h), orphan attachment sweep. On resume: entitlement refresh, refresh of streams after writes from other isolates (`db_change_signal.dart`), notification scheduler. An unreadable DEK with no DB file, or a failed DB open, falls back to an in-memory DB; a failed open or a keystore that did not answer sets `openFailureProvider` (writes, backup, restore and CSV import blocked, Home offers a restart), a lost DEK with an existing DB sets `dataUnreadableProvider` (Home offers `KeyReset`).
- `lib/app/app.dart`: `MaterialApp.router` with light/dark themes, theme mode from settings (`appearanceSettingsProvider`), optional `DynamicColorBuilder`, Comfort View text scaler, `LockGate` around every route, `AppLocalizations` delegates.
- `lib/app/router.dart`: `routerProvider` (wraps `createRouter()`; tests build their own). Redirects to `/onboarding` until onboarding is done. A `StatefulShellRoute` with 4 tabs (`/` Home, `/reminders`, `/reports`, `/settings` with `categories-rooms`, `household`, `csv-export`, `recently-deleted`, `diagnostics`) inside `AppShell`, whose `NavigationBar` floats as a pill over the tab content (`extendBody`; scroll views pad their end with `withBottomInset` from `spacing.dart`). Outside the shell (they cover the bar): `/onboarding`, `/backup`, `/restore`, `/settings/csv-import` (it has a docked `PrimaryBar`), `/reports/export`, `/paywall?reason=`, `/reminder/new`, `/reminder/:id/edit`, `/item/new`, `/item/scan-code`, `/item/scan-review`, `/item/sweep` (room by room, #274), `/item/:id`, `/item/:id/reminders` (one item's reminders, pushed from its detail), `/item/:id/same-receipt` (the other items of its receipt, #275), `/item/:id/checkup` (check before the warranty ends, #278; a warranty notification opens it over the detail while the item is covered), `/item/:id/claim` ("Something broke?", the warranty claim page, #279; `?c=<id>` shows one claim), `/item/:id/claim-pack/:claimId` (the claim's PDF before it is shared, Pro), `/item/:id/service` (service history: repairs and closed claims, #280; a repair warranty notification opens it over the detail), `/item/:id/service/repair` (the repair form; `?r=<id>` edits one), `/item/:id/maintenance` (its maintenance plans and suggestions, #281; a maintenance notification opens it over the detail), `/item/:id/service/maintenance/:recordId` (one finished maintenance), `/item/:id/edit`, `/attachment/:id`, and `/design-gallery` in the `dev` flavor only. Notification payloads (`sw://item/<id>?r=<reminderId>`, `sw://reminders`, `sw://home`) and launcher shortcuts (`sw://add`, `sw://scan`, `sw://search`) open through `lib/app/notification_links.dart`.
- `lib/app/theme/`: `app_theme.dart` (`buildTheme(Brightness, {comfort, dynamicScheme})`), `color_schemes.dart`, `spacing.dart` (`Space`, `Radii`), `typography.dart` (bundled BeVietnamPro font), `status_colors.dart` (`StatusColors` `ThemeExtension` for warranty status chips/rings; status is always shown as icon + text, never color alone), `comfort.dart` (Comfort View), `motion.dart` (reduce-motion helpers), `viewer_colors.dart`, `phosphor_icons.dart`.
- Privacy and Terms (`/legal/:doc`, `lib/features/legal`) render Markdown in the app: the cached copy, else the bundled `docs/legal/*.md` (a `pubspec.yaml` asset), shows first; then `<SUPPORT_CDN_BASE>/legal/<doc>.<locale>.md` (written by `web/IntroductionPage/tools/build.mjs`) is fetched with `ETag` and replaces it. `https` links open as a Custom Tab, `mailto:` externally. Editing `docs/legal` updates the web after its build and the app after that, with no release.
- Shared files (#273): `ShareActivity.kt` (translucent, no Flutter) copies images/PDFs from other apps into `cache/shared_in` and brings `MainActivity` forward; never put a share filter on `MainActivity` (the share sheet would start a second engine). `lib/features/share_in`: `FolderSharedDrop` reads the folder (the layout is the native contract, design §6.11), `SharedFilesListener` (inside `LockGate`) asks only on the 4 tabs and `/item/:id` with no sheet open (`lib/app/navigator_changes.dart`), else the files wait up to 1 h.
- Platform channels in `MainActivity.kt`: `com.xocami.smart_warranty/storage` (`freeBytes`, `syncDirectory`, `saveToDocument`), `com.xocami.smart_warranty/window` (`setSecure`, `openSecuritySettings`), `com.xocami.smart_warranty/calendar` (`insertAllDayEvent`), `com.xocami.smart_warranty/pdf` (`pageCount`, optional: `PrintingPdfRasterizer` reads until a page fails without it) and `com.xocami.smart_warranty/crypto` (`pbkdf2Sha256` on a background executor; `lib/core/crypto/native_kdf.dart`, reached from backup worker isolates through a `RootIsolateToken`, with pure Dart as fallback).

## Gotchas

- UI imports come from `package:material_ui/material_ui.dart` (not `package:flutter/material.dart`). Match that in new code.
- Icons: Phosphor glyphs via `AppIcons` (`lib/app/theme/phosphor_icons.dart`). Do not import `package:phosphor_flutter`: 2.1.0 does not compile on Flutter 3.50 (it extends the final `IconData`); the dependency stays only to bundle its font. Add icons by copying the codepoint from the package's `phosphor_icons_regular.dart`.
- `test/widget_test.dart` boots the real app with fakes from `test/support/fakes.dart` and `test/support/reminder_fakes.dart` (no Drift: its stream timers hang widget tests) and asserts `Home` plus the empty state; update it when Home changes. Other fakes live in `test/support/`.
- UI goldens (`test/goldens/ui_goldens_test.dart`, tag `golden`) only compare on Linux and are skipped elsewhere; regenerate baselines with the Update goldens workflow, not locally. The PDF golden (`integration_test/insurance_report_golden_test.dart`) needs a device/desktop because `printing` rasterises natively.
- Android hardening lives in `android/app/src/main/AndroidManifest.xml`; review new plugins for permissions they add to the manifest (design §13).

## Agent skills

### Issue tracker

Issue nằm trong GitHub Issues của repo (dùng CLI `gh`). Xem `docs/agents/issue-tracker.md`.

### Triage labels

Dùng 5 nhãn chuẩn: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. Xem `docs/agents/triage-labels.md`.

### Domain docs

Single-context: một `GLOSSARY.md` ở gốc repo + `docs/adr/` (chưa tạo; ADR hiện tóm tắt ở `docs/SYSTEM_DESIGN.md` §15). Xem `docs/agents/domain.md`.
