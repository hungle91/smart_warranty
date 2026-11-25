# Smart Warranty

Local-first, privacy-first warranty tracker for household items. Store items, receipts and warranty cards on the device (sensitive fields and files encrypted), get reminded before a warranty ends, export an insurance PDF, and back up to an encrypted `.swbackup` file. No account, no backend.

Flutter app, Android only for now (`minSdk 26`, app id `com.xocami.smart_warranty`). UI languages: English (default) and Vietnamese.

## Features

- Items with category and room, photos, receipts and warranty cards (images or PDF)
- Warranty status (active, expiring soon, expired, none), search, filters and sort
- Warranty reminders at 30/7/0 days (configurable, per-item override), custom reminders, snooze and done from the notification
- On-device receipt OCR (ML Kit) and barcode/QR scan
- Insurance PDF report, encrypted backup/restore, CSV import/export
- App Lock (biometric or device passcode), Comfort View, light/dark theme, dynamic color
- Premium through RevenueCat; no analytics or crash reporting

## Getting started

Requires Flutter 3.50 (CI uses 3.50.1). Every Android run or build needs a flavor (`dev` or `prod`) and its env file.

```powershell
flutter pub get
flutter run --flavor dev --dart-define-from-file=env/dev.json
```

Checks run by CI:

```powershell
dart format --set-exit-if-changed .
dart analyze
flutter test --coverage
dart run tool/check_domain_coverage.dart coverage/lcov.info 90
```

Release bundle (needs signing, see `CLAUDE.md`):

```powershell
flutter build appbundle --flavor prod --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols
```

APK (output `build/app/outputs/flutter-apk/app-<flavor>-release.apk`; omitting `--flavor` fails with "Gradle build failed to produce an .apk file"):

```powershell
flutter build apk --flavor prod --dart-define-from-file=env/prod.json
flutter build apk --flavor dev --dart-define-from-file=env/dev.json
```

## Documentation

- `docs/SYSTEM_DESIGN.md`: architecture, data model, business rules, ADRs, roadmap
- `docs/UI_UX_DESIGN.md`, `docs/design/`: screens, mockups, design tokens
- `docs/ANDROID_PERMISSIONS.md`: reviewed Android permissions and Data safety
- `GLOSSARY.md`: domain vocabulary
- `CLAUDE.md`: commands, wiring and gotchas for contributors
