# Stillliving — project instructions

Quiet editorial memento-mori app. Flutter 3.50.2 / Dart 3.14.2. Formerly Count My Days; the repo name stays, the product is Stillliving.

## Commands

Flutter is not on PATH here. Use:

```powershell
& "$env:USERPROFILE\development\flutter\bin\flutter.bat" pub get
& "$env:USERPROFILE\development\flutter\bin\flutter.bat" analyze --fatal-infos
& "$env:USERPROFILE\development\flutter\bin\flutter.bat" test
& "$env:USERPROFILE\development\flutter\bin\dart.bat" format lib test
```

Format, analyze, and test before handing work back. A production web build (`flutter build web --release`) is the quickest full compile check available locally. Android/iOS/macOS/Linux/Windows native builds are verified through GitHub Actions, not on this machine. Do not install Android SDK, Visual Studio, or global tooling without being asked.

Screenshot/demo build:

```powershell
flutter build web --release --target lib\main_demo.dart
python -m http.server 4173 --directory build\web
```

## Architecture rules

- Keep the layering: `core` must not import `features`; features import `core`, `data`, and `state`; platform code lives in `services`.
- Persist through `AppRepository` only. Never write Sembast records from a widget.
- All mutations go through `AppDataController` in `lib/state/providers.dart`; preserve the optimistic-update/rollback pattern.
- Calendar days are UTC midnight (`DateTime.utc(y, m, d)`). Use `core/date` helpers; never do date arithmetic with local `DateTime` or raw durations across months.
- Platform services are interfaces with web stubs selected by conditional imports. Keep web builds free of `dart:io`, `home_widget`, and notification plugin imports.
- Android `minSdk` is 24: no `java.time` in Kotlin widget code; use `java.util.Calendar`.

## Flutter/package gotchas

- Import UI from `package:material_ui/material_ui.dart`, not `package:flutter/material.dart` (deprecated in Flutter 3.50).
- `flutter_riverpod` still needs its own import for `ConsumerWidget`, `ConsumerState`, `WidgetRef`, and `ref`.
- `Override` is not exported by `flutter_riverpod.dart`. Use an inferred `overrides: [...]` list.
- Riverpod 3 uses `Notifier` / `NotifierProvider`; there is no code generation.
- Fonts are bundled variable TTFs in `assets/fonts/`. Do not add runtime font fetching or substitute fonts without discussing it.

## Design

- Read `docs/DESIGN.md` before changing palette, typography, spacing, or screen composition.
- Use `StillPalette` via `context.still`; never hard-code brand hex values in widgets.
- Days remaining is the hero statistic. Do not demote it to a secondary card.
- Copy is calm and direct: no exclamation marks, streaks, guilt, or productivity jargon.
- Gold is decorative in light mode (2.75:1 on paper); never use it for small text.

## Data and platform notes

- Backup format is versioned in `lib/data/backup_codec.dart` (`schemaVersion: 1`). Validate strictly; keep the 10 MB cap.
- Reminder IDs and the Windows 30-day queue are intentional. Rescheduling must replace, not duplicate.
- Android widget prefs keys: `days_remaining`, `percent_lived`, `horizon_years`, `birthdate`, `widget_ready`.
- App ID `io.github.khurramdevs.stillliving` is provisional until a domain is owned.

## Workflow

- Feature work goes on a feature branch, never directly on `main`.
- Preserve uncommitted user changes. Do not reset, clean, or force-push.
- Ask before opening a PR, merging, changing repository settings, or releasing.
- Update `README.md` / docs when commands, setup, or user-visible behaviour changes.
- Generated assets: edit `tool/generate_brand_assets.ps1`, then regenerate icons/splash; do not hand-edit platform icon PNGs.
