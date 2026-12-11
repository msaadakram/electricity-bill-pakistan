# Electricity Bill Pakistan (Flutter)

Electricity Bill Pakistan (`com.electricitybillpakistan`, version 4.3.7+97) is a
Flutter reconstruction of the original Android *Electricity Bill Check* app.

It bundles bill viewing for the Pakistani distribution companies with the
energy planning tools (electricity estimator, generator sizing, solar plant,
battery runtime, AC tonnage, water pump) that the original app ships.

| | |
| --- | --- |
| Application id | `com.electricitybillpakistan` |
| Side-by-side id | `com.electricitybillpakistan.mod` (built with `APP_ID_SUFFIX=.mod`) |
| Version | 4.3.7 (versionCode 97) |
| Min SDK | 24 |
| Launcher / splash | `assets/images/brand_mark.png`, `android/app/src/main/res/drawable*/splash_logo.png` |

## Running the app

```bash
flutter pub get
flutter test
flutter run            # or: flutter build apk
```

## What is implemented

| Area | Screen | Notes |
| --- | --- | --- |
| Company selection | `screens/home_screen.dart` | Distribution companies, plus the water, internet and electricity companies payable from outside Pakistan |
| Duplicate bill | `screens/reference_screen.dart` → `screens/bill_web_view_screen.dart` | Reference numbers are remembered per company in `services/bill_history_service.dart` |
| Bill details | `screens/bill_detail_screen.dart` | Structured bill from the bill inquiry service, with the payment page as a fallback |
| Bill PDF | `screens/bill_pdf_screen.dart` + `services/bill_pdf_service.dart` | Professional PDF statement generated from the bill data, with in-app preview, print and share; WebView bills use the system print dialog (Save as PDF) |
| Calculators | `screens/calculator_hub_screen.dart` | Bill estimate, generator, solar plant, battery, AC, water pump |
| Solar load estimation | `screens/solar_load_screen.dart` | Appliance based load planning |
| Info | `screens/info_screen.dart` | About, disclaimer and privacy policy |
| Launch reveal | `ui/launch_reveal.dart` | Branded fade/scale reveal that runs after the native splash, skipped in `FLUTTER_TEST` |

## Bill inquiry service

The original app stored its bill inquiry base URL and company lists encrypted
inside `BuildConfig` and decrypted them at runtime. The same payloads are kept
in `data/bill_api_config.dart` and decrypted with `utils/bill_crypto.dart`
(PBKDF2-HMAC-SHA256 key derivation followed by AES-256/CBC decryption).

`services/bill_api_service.dart` posts `CompanyCode` and `DealerCode` to the
bill inquiry endpoint and parses the answer into `models/bill_detail.dart`.
The service prefers the values embedded in the consumer details string
(`label|value` entries separated by `;`), which is what the original
`BillDetailActivity` displayed.

## Project layout

```
lib/
  data/       company list and encrypted bill inquiry configuration
  models/     company and bill detail models
  screens/    home, reference, bill detail, calculators, info
  services/   bill inquiry HTTP service and reference number history
  ui/         theme, design tokens, motion primitives, launch reveal
  utils/      crypto helper and shared helpers
  widgets/    drawer, hero, company grid, footer, tools section
android/      native project, splash resources, release signing config
assets/       fonts, company and feature images
test/         unit, widget and golden screenshot tests
store/        Play Store / App Store listing artwork
dist/         signed release APKs
```

## Release builds

The release build is signed with a dedicated keystore that is **not** part of
this repository. Create `android/key.properties` before building:

```properties
storePassword=<keystore password>
keyPassword=<key password>
keyAlias=billchecker
storeFile=/absolute/path/to/billchecker-release.jks
```

Then build the two distributable variants:

```bash
flutter build apk --release                              # com.electricitybillpakistan
APP_ID_SUFFIX=.mod flutter build apk --release           # com.electricitybillpakistan.mod
```

Artifacts are written to `build/app/outputs/flutter-apk/app-release.apk`
(app bundle: `build/app/outputs/bundle/release/app-release.aab`). Copy the
artifacts you publish to `dist/` — that directory is git-ignored, so attach
the files to a GitHub Release or upload them to the Play Console instead of
committing binaries.

Release builds fail during configuration if `android/key.properties` is
missing, rather than silently producing a debug-signed artifact.

> The keystore and `key.properties` are excluded through `.gitignore` on
> purpose. Keep them in a password manager or a separate secret store, because
> the same key must be reused for every update of the published app. Losing
> the key means existing installs can never be updated in place.

## Tests

```bash
flutter test
```

Covers the energy calculations, the AES decryption of the shipped payloads, the
bill inquiry request and response parsing, and the widget flows of the home,
reference and bill detail screens. `test/screenshot_test.dart` also renders the
golden screenshots under `test/shots/`; refresh them with:

```bash
flutter test --update-goldens test/screenshot_test.dart
```
