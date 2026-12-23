# Smart Warranty

Local-first, privacy-first warranty tracker for household items. Store items, receipts and warranty cards on the device (sensitive fields and files encrypted), get reminded before a warranty ends, export an insurance PDF, and back up to an encrypted `.swbackup` file. No account, no backend.

Released on [Google Play](https://play.google.com/store/apps/details?id=com.xocami.smart_warranty). Website: <https://smart-warranty.xocami.com>.

Flutter app, Android only for now, iOS planned soon (`minSdk 26`, app id `com.xocami.smart_warranty`). UI languages: 20, English by default (all but English and Vietnamese are machine-translated).

## Features

- Items with category and room, photos, receipts and warranty cards (images or PDF)
- Warranty status (active, expiring soon, expired, none), search, filters and sort
- Warranty reminders at 30/7/0 days (configurable, per-item override), custom reminders, snooze and done from the notification
- On-device receipt OCR (ML Kit) and barcode/QR scan
- Receive images and PDFs shared from other apps
- Insurance PDF report, encrypted backup/restore, CSV import/export
- App Lock (biometric or device passcode), Comfort View, light/dark theme, dynamic color
- Premium through RevenueCat; no analytics or crash reporting

## Getting started

Requires Flutter 3.50 (CI uses 3.50.1). Every Android run or build needs a flavor (`dev` or `prod`) and its env file.

```powershell
flutter pub get
flutter run --flavor dev --dart-define-from-file=env/dev.json
```

### Run on an Android emulator

No physical phone needed. There is no Windows desktop build: several plugins (ML Kit, `mobile_scanner`, `workmanager`, RevenueCat) are Android-only.

1. Create an AVD in Android Studio (Device Manager), x86_64 system image. Enable Windows Hypervisor Platform for speed.
2. List and launch it:

   ```powershell
   flutter emulators
   flutter emulators --launch <emulator id>
   ```
NOTE some useful commands:
- List emulators: `emulator -list-avds`
- Restart an ADB device: `adb reboot`
- Shut down the emulator: `adb emu kill`
- Check devices: `adb devices`
- Start a specific emulator: `emulator -avd Pixel_8_API_35`
- Wipe data: `emulator -avd <ten_avd> -wipe-data`

3. Run the app (it picks the emulator if it is the only device; otherwise add `-d emulator-5554`):

   ```powershell
   flutter run --flavor dev --dart-define-from-file=env/dev.json
   ```

If the emulator shows only the status bar on a black screen, host GPU rendering is crashing. Switch to software rendering: set `hw.gpu.mode=swiftshader_indirect` in `%USERPROFILE%\.android\avd\<avd name>.avd\config.ini` (or Android Studio: Edit device → Graphics: Software), then cold boot. Camera scanning uses a virtual camera; fingerprint is simulated in the emulator's Extended Controls.

### Preview Pro-only screens

Premium is normally decided by RevenueCat, so the free build hides Pro-only UI. To check those screens without a store purchase, force Premium with a compile-time flag (`lib/core/entitlements` reads `Env.forcePremium`):

```powershell
flutter run --flavor dev --dart-define-from-file=env/dev.json --dart-define=FORCE_PREMIUM=true
```

The `FORCE_PREMIUM` flag defaults to `false`; never pass it in a store build. For clean screenshots (no Flutter `DEBUG` ribbon, no `Dev` launcher label) run the prod flavor in profile mode, which needs no signing:

```powershell
flutter run --flavor prod --profile --dart-define-from-file=env/prod.json --dart-define=FORCE_PREMIUM=true
adb exec-out screencap -p > screen.png
```

Checks run by CI:

```powershell
dart format --set-exit-if-changed .
dart analyze
flutter test --coverage
dart run tool/check_domain_coverage.dart coverage/lcov.info 90
```

The build job also checks the merged manifest's permissions (`tool/check_manifest.dart`). A separate workflow, `.github/workflows/osv.yml`, scans `pubspec.lock` with OSV-Scanner on PRs, `main` pushes and weekly.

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
