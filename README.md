# PocketPantry

Record the food you have at home and see what expires soon, so you use it in time.

**Author:** Kevin Skayem · **Student ID:** 202400169

## Rules

| Rule | Value | How it was derived from the ID 202400169 |
| --- | --- | --- |
| A. Soon threshold | **6 days** | The last digit is **9** → column "4 or 9" → 6 days |
| B. Sort order | **By expiry date** | The second-to-last digit is **6**, which is even → by expiry date (fewest days left first; same days left in A–Z name order) |
| C. Extra field | **Price** | 2+0+2+4+0+0+1+6+9 = **24**; 24 ÷ 3 = 8 remainder **0** → Price (a number ≥ 0, shown as e.g. `3.50 USD`) |

The rules live in [`lib/config/app_rules.dart`](lib/config/app_rules.dart).

## Features

- **Status rule:** `daysLeft` = expiry date − today in calendar days. `< 0` → **Expired** (red), `0–6` → **Soon** (orange), `> 6` → **OK** (green).
- **List screen:** name, status label, days text ("in 3 days", "today", "2 days ago") and price. The list is sorted by expiry date, and the title shows the count, e.g. `PocketPantry (6)`. When the list is empty it shows "Your pantry is empty".
- **Add / Edit form:** name is required, 40 characters max. The expiry date comes from a date picker and can't be in the past when adding (editing may set a past date). Price must be a number ≥ 0. Each invalid field shows its own error, and nothing is saved until the form is valid.
- **Barcode lookup:** an optional barcode field with a **Look up** button calls Open Food Facts and fills in the name. While the request runs, the button is disabled and shows a spinner. Errors are "Product not found" or "No connection, try again". Test barcode: `3017624010701`.
- **Detail screen:** shows all fields, with **Edit** and **Delete** buttons. Delete opens a "Delete <name>?" confirmation dialog.
- **Persistence:** items are stored on the device with `shared_preferences` as JSON.

## Framework

**Flutter** (Dart).

- One codebase for Android and iOS.
- Hot reload makes UI iteration fast.
- `flutter_test` ships with the SDK, so unit and widget tests need no extra setup, and `package:http/testing.dart` lets the barcode lookup be tested without the network.

Packages: `shared_preferences` (local persistence), `http` (barcode lookup), `intl` (date formatting).

## Project structure

```
lib/
  main.dart                      App entry point
  config/app_rules.dart          The three rules (threshold, currency)
  models/pantry_item.dart        PantryItem + JSON conversion
  logic/expiry.dart              daysLeft, status rule, days text
  logic/sorting.dart             Sort rule (by expiry date, A–Z tie-break)
  logic/validators.dart          Form validation
  logic/formatting.dart          Price and date formatting
  data/pantry_repository.dart    Load/save items with shared_preferences
  services/barcode_lookup_service.dart  Open Food Facts lookup
  screens/                       List, Add/Edit form, Detail
  widgets/                       Status badge, list row
test/
  status_rule_test.dart          -1, 0, 6, 7 days and daysLeft
  sort_rule_test.dart            Order and A–Z tie-break
  validators_test.dart           Name, price, expiry date
  barcode_lookup_service_test.dart  Found / not found / no connection
  pantry_repository_test.dart    Save, reload, update, delete
  widget_test.dart               Screens end to end
```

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

| List (sorted, three statuses) | Empty list | Add (validation errors) |
| --- | --- | --- |
| <img src="docs/screenshots/list.png" width="250"> | <img src="docs/screenshots/empty-list.png" width="250"> | <img src="docs/screenshots/add-validation.png" width="250"> |

| Edit | Detail | Delete dialog |
| --- | --- | --- |
| <img src="docs/screenshots/edit.png" width="250"> | <img src="docs/screenshots/detail.png" width="250"> | <img src="docs/screenshots/delete-dialog.png" width="250"> |

## What I would improve

- **Scan the barcode with the camera.** Right now the barcode is typed in by hand. A camera scanner (for example the `mobile_scanner` package) would read it and run the lookup straight away, which is faster and avoids typing mistakes.
- **Add items automatically from purchases.** Connecting the app to payment methods or digital receipts (or reading a photo of a paper receipt) would fill in each bought item's name and price automatically, so the user only has to set the expiry date.
