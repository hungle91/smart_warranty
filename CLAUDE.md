# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Rules

- Trao đổi với user bằng tiếng Việt. Chỉ dùng ngôn ngữ khác khi user yêu cầu.
- Mọi file tài liệu tạo ra đều lưu trong thư mục `docs/`. Nếu cần lưu ở nơi khác, hỏi user trước khi lưu.
- Hạn chế comment trong code. Chỉ comment khi cần giải thích lý do mà code không tự thể hiện.

## Project state

Smart Warranty: local-first, privacy-first warranty tracker for household assets. Flutter, **Android only for now** (only `android/` exists; iOS planned). Package/app id `com.xocami.smart_warranty`, `minSdk = 26`.

The repo is a **scaffold**: theme, router, l10n, env and an empty Home page exist. Almost every `lib/features/*` and `lib/core/*` directory holds only `.gitkeep`. The design docs are the source of truth for what to build:

- `docs/SYSTEM_DESIGN.md` (Vietnamese) — architecture, data model (§4), business rules (§5), components (§6), ADRs (§15), roadmap/sprints (§14), requirement→module trace (§16).
- `docs/UI_UX_DESIGN.md`, `docs/design/*.html|png` (screen mockups), `docs/design/design-tokens.md` (colors/spacing/type tokens).
- `docs/APK_FEATURE_ANALYSIS.md` — competitor app analysis.

Read the relevant design section before implementing a feature; code comments reference sections (e.g. "design section 10", "design-tokens.md 1.3").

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
```

- Android has two flavors, `dev` (id suffix `.dev`, app name "Smart Warranty Dev") and `prod`; every Android run/build needs `--flavor`. Pair `dev` with `env/dev.json` and `prod` with `env/prod.json`.
- A release build refuses to run without signing: set `ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` (or `android/key.properties` with `storeFile`, `storePassword`, `keyAlias`, `keyPassword`, which is gitignored; the environment wins when `ANDROID_KEYSTORE_PATH` is set). `ALLOW_UNSIGNED_RELEASE=true` builds an unsigned bundle (CI on PRs). Release is minified with R8 (`android/app/proguard-rules.pro`).
- CI is `.github/workflows/ci.yml`. A new plugin's permissions must be reviewed against `docs/ANDROID_PERMISSIONS.md` and added to `android/permissions.allowlist`.

- Generated code (`riverpod_generator`, `drift_dev`, `freezed`, `json_serializable`) is declared in `pubspec.yaml` but none is generated yet. When adding annotated code: `dart run build_runner build --delete-conflicting-outputs`.
- l10n: ARB files in `lib/app/l10n/` (`app_en.arb` is the template, `app_vi.arb`). `flutter: generate: true` regenerates `app_localizations*.dart` on build/`flutter gen-l10n`. Those generated files are **committed** but excluded from analysis (`analysis_options.yaml`). Design targets 20 languages (`SYSTEM_DESIGN.md` NFR-07; `en` is default); only en/vi exist.
- Build-time config via `--dart-define-from-file=env/dev.json|prod.json`, read through `lib/core/env.dart` (`Env.revenueCatApiKey`, `supportCdnBase`, `supportPubKey`). These are public SDK keys, not secrets; values are currently empty.

## Architecture

Feature-first + layered (design §3.2): Presentation → Application → Domain ← Data. Each feature under `lib/features/<name>/` is meant to have `domain/ application/ data/ presentation/`. Rules that matter:

- **Domain** is pure Dart (no Flutter imports): `freezed` immutable entities, value objects (`Money`, `WarrantyPeriod`), pure rules (`WarrantyStatusCalculator`, `ReminderPlanner`).
- **Presentation** never touches DB or plugins directly; goes through Application use cases via Riverpod (`flutter_riverpod` + `riverpod_generator` for DI and state).
- Data conventions from ADRs: UUID TEXT primary keys, money as integer minor units, rows carry `rev` + `deleted_at` (future sync), per-field + per-file encryption with a Keystore-wrapped DEK (not SQLCipher), notification rolling window of 50.
- Stack: `go_router`, `drift` (+ `sqlite3`), `freezed`/`json_serializable`, `intl`, `logging`.

Current wiring:

- `lib/main.dart` → `bootstrap()` (`lib/bootstrap.dart`) → `ProviderScope(SmartWarrantyApp)`. Init order per design §10: DB/settings before first frame; RevenueCat, Firebase, scheduler after first frame.
- `lib/app/app.dart`: `MaterialApp.router` with light/dark themes, `ThemeMode.system`, `AppLocalizations` delegates.
- `lib/app/router.dart`: `createRouter()` (global `appRouter` for the app; tests build their own). A `StatefulShellRoute` with 4 tabs (`/` Home, `/reminders`, `/reports`, `/settings` → `/settings/categories-rooms`) inside `AppShell`'s `NavigationBar`; `/item/new` and `/item/:id/edit` (`ItemFormPage`) sit outside the shell so they cover the bar. Planned deep links: `/item/:id`, `/reminders` (from notifications).
- `lib/app/theme/`: `app_theme.dart` (`buildTheme(Brightness)`), `color_schemes.dart`, `spacing.dart`, `typography.dart` (bundled BeVietnamPro font), `status_colors.dart` (`StatusColors` `ThemeExtension` for warranty status chips/rings; status is always shown as icon + text, never color alone).

## Gotchas

- UI imports come from `package:material_ui/material_ui.dart` (not `package:flutter/material.dart`). Match that in new code.
- Icons: Phosphor glyphs via `AppIcons` (`lib/app/theme/phosphor_icons.dart`). Do not import `package:phosphor_flutter`: 2.1.0 does not compile on Flutter 3.50 (it extends the final `IconData`); the dependency stays only to bundle its font. Add icons by copying the codepoint from the package's `phosphor_icons_regular.dart`.
- `test/widget_test.dart` boots the real app with fakes from `test/support/fakes.dart` (no Drift: its stream timers hang widget tests) and asserts `Home` plus the empty state; update it when Home changes.
- Android hardening lives in `android/app/src/main/AndroidManifest.xml` (last commit); review new plugins for permissions they add to the manifest (design §13).

## Agent skills

### Issue tracker

Issue nằm trong GitHub Issues của repo (dùng CLI `gh`). Xem `docs/agents/issue-tracker.md`.

### Triage labels

Dùng 5 nhãn chuẩn: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. Xem `docs/agents/triage-labels.md`.

### Domain docs

Single-context: một `GLOSSARY.md` + `docs/adr/` ở gốc repo. Xem `docs/agents/domain.md`.
