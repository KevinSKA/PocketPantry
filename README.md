# PocketPantry

Record the food you have at home and see what expires soon, so you use it in time.

**Author:** _TODO: name_ · **Student ID:** _TODO_

## Rules

| Rule | Value | How it was derived from the ID |
| --- | --- | --- |
| A. Soon threshold | _TODO_ days | Last digit = _?_ |
| B. Sort order | _TODO_ | Second-to-last digit = _?_ (even → by expiry date, odd → by name) |
| C. Extra field | _TODO_ | Sum of digits = _?_; _?_ mod 3 = _?_ (0 → Price, 1 → Storage location, 2 → Quantity and unit) |

## Framework

**Flutter** (Dart).

- One codebase for Android and iOS.
- Hot reload makes UI iteration fast.
- `flutter_test` ships with the SDK, so unit and widget tests need no extra setup.

Packages: `shared_preferences` (local persistence), `http` (barcode lookup via Open Food Facts), `intl` (date formatting).

## Running the app

Requirements: Flutter SDK (stable, Dart ≥ 3.12) and an Android emulator/device or iOS simulator.

```bash
flutter pub get
flutter run
```

Build a release APK:

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/app-release.apk
```

## Running the tests

```bash
flutter test
```

## Screenshots

_TODO: add one screenshot per screen in `docs/screenshots/`._

| List | Add / Edit | Detail |
| --- | --- | --- |
| | | |

## What I would improve

_TODO_
