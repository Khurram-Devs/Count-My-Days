# Stillliving

**Still here. Still counting.**

Stillliving is a quiet, local-first memento mori: a life calendar that leads with the days you have left, then gives you one small, humane action — mark today.

Formerly **Count My Days**. The GitHub repository keeps its old name to preserve links; the app, package, and platform identities are now Stillliving.

![Stillliving Today screen](docs/screenshots/today-desktop-light.png)

## What it does

- **Days remaining, front and centre.** A 75-year horizon by default, editable from 1 to 150 years. A horizon, not a prediction.
- **A life in weeks.** Every square is one week: lived weeks in ink, this week in ember, the weeks ahead still open. Weeks, years, and months views for exploring the calendar.
- **Daily reflections.** A short note, one of five labelled moods, and an optional “this day counted” mark. Past days are editable from the week strip or the year view.
- **Milestones.** Beginnings, endings, people, places, chapters, work, home. They appear on the calendar and in a quiet “coming up” card.
- **Real reminders where the OS supports them.** A calm daily prompt, scheduled locally. Web gets an in-app nudge while a tab is open.
- **Your data, portable.** Export a versioned JSON backup at any time; import with merge or replace after a strict validation pass.
- **Android home-screen widget.** Days left, percentage lived, and a thin progress line, recomputed from your birthdate.

Everything is offline. There are no accounts, analytics, ads, or cloud sync.

## Screens

| Today | Life | Milestones |
| --- | --- | --- |
| ![Today](docs/screenshots/today-desktop-light.png) | ![Life calendar](docs/screenshots/life-desktop-light.png) | ![Milestones](docs/screenshots/milestones-desktop-light.png) |

## Platform support

| Platform | App | Daily reminders | Home widget |
| --- | --- | --- | --- |
| Android 7.0+ (API 24) | Yes | Yes, inexact local notifications | Yes |
| Windows 10/11 x64 | Yes | Yes, via a 30-day toast queue | No |
| iOS | Yes | Yes, local notifications | No |
| macOS | Yes | Yes, local notifications | No |
| Linux x64 | Yes | While the app is running | No |
| Web | Yes | In-app nudge only | No |

Limitations are honest rather than hidden:

- **Web** keeps data in IndexedDB. Clearing browser storage deletes it, so export a backup. Reminders cannot fire when the tab is closed.
- **Windows** schedules one-off toasts roughly 30 days ahead; the queue is renewed whenever the app opens.
- **Linux** scheduled notifications depend on the app process staying alive.
- **iOS/macOS** widgets are out of scope for this release.
- Native artifacts from CI are compile verification, not signed store releases. Android release APKs are debug-signed.

## Getting started

Requirements:

- Flutter 3.50.2 (Dart 3.14.2)
- Platform toolchain for the targets you want to build locally:
  - Android: Android SDK + Java 17
  - Windows: Visual Studio 2022 with “Desktop development with C++”
  - iOS/macOS: Xcode on macOS
  - Linux: the usual Flutter Linux desktop dependencies

```bash
flutter pub get
flutter run
```

The repository pins no machine-specific paths. CI uses the same commands.

### Screenshot/demo mode

`lib/main_demo.dart` seeds in-memory sample data and is never used by a production build:

```bash
flutter run -d chrome --target lib/main_demo.dart
```

### Useful commands

```bash
dart format --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
flutter build web --release
flutter build apk --release
flutter build windows --release
flutter build linux --release
flutter build macos --release
flutter build ios --release --no-codesign
```

Brand assets are reproducible:

```powershell
pwsh tool/generate_brand_assets.ps1
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Project structure

```text
lib/
  main.dart              production entrypoint
  main_demo.dart         seeded demo/screenshot entrypoint
  app/                   app widget, bootstrap, shell/navigation
  core/                  theme, design tokens, date/life math, models, widgets
  data/                  Sembast database, repositories, backups
  features/              onboarding, today, life, milestones, reflections, settings
  services/              reminders, Android widget bridge
assets/
  brand/                 icon/splash sources and generated marks
  fonts/                 Fraunces, Instrument Sans, OFL licences
docs/
  ARCHITECTURE.md
  DESIGN.md
  screenshots/
test/                    unit and widget tests
```

## Data and privacy

- Native builds store data in a Sembast database under the application support directory (`stillliving.db`).
- Web builds store the same database in IndexedDB.
- Backups are plain, unencrypted JSON (`stillliving-backup-YYYY-MM-DD.json`). You are responsible for where you keep them.
- Import validates the whole document before writing and caps files at 10 MB. Merge keeps the most recently updated record; replace swaps everything.
- There is no telemetry. The only network traffic is whatever the platform itself performs; the app does not fetch fonts, content, or configuration at runtime.

## Builds and CI

`.github/workflows/build.yml` runs:

- **Quality:** format check, `flutter analyze --fatal-infos`, tests, and a web build.
- **Builds:** Android APK, Windows x64, Linux x64, Web, macOS app, and unsigned iOS app.
- Flutter is pinned to **3.50.2**; Java 17 is used for Android.

Artifacts are uploaded per run. No store signing, publishing, or GitHub Pages deployment is configured.

## Status

Version **2.0.0+1**. The app ID `io.github.khurramdevs.stillliving` is provisional and should be changed once before any store release if a domain is acquired.

No open-source licence file has been added to this repository yet. Bundled typefaces are licensed under the SIL Open Font License; their licence files live in `assets/fonts/`.
