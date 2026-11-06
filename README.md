# Electricity Bill Pakistan (Flutter)

Electricity Bill Pakistan (`com.electricitybillpakistan`, version 4.3.2+92) is a
Flutter reconstruction of the original Android *Electricity Bill Check* app.

It bundles bill viewing for the Pakistani distribution companies with the
energy planning tools (electricity estimator, generator sizing, solar plant,
battery runtime, AC tonnage, water pump) that the original app ships.

| | |
| --- | --- |
| Application id | `com.electricitybillpakistan` |
| Side-by-side id | `com.electricitybillpakistan.mod` (built with `APP_ID_SUFFIX=.mod`) |
| Version | 4.3.2 (versionCode 92) |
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
assets/       fonts, lottie animations, company and feature images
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

Both artifacts are written to `build/app/outputs/flutter-apk/app-release.apk`
and copies are kept in `dist/`.

> The keystore and `key.properties` are excluded through `.gitignore` on
> purpose. Keep them in a password manager or a separate secret store, because
> the same key must be reused for every update of the published app.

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
