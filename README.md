# Stillliving

**Still here. Still counting.**

Stillliving is a quiet, local-first memento mori: a life calendar that leads with the days you have left, then offers one small, humane action: mark today.

![Stillliving Today screen](docs/screenshots/today-desktop-light.png)

## Contents

- [Why Stillliving](#why-stillliving)
- [Features](#features)
- [Screens](#screens)
- [Design](#design)
- [Platform support](#platform-support)
- [Getting started](#getting-started)
- [How it works](#how-it-works)
- [Your data](#your-data)
- [Reminders](#reminders)
- [Android home widget](#android-home-widget)
- [Builds and CI](#builds-and-ci)
- [Releasing](#releasing)
- [Installing release assets](#installing-release-assets)
- [Testing](#testing)
- [Brand assets](#brand-assets)
- [Project structure](#project-structure)
- [Troubleshooting](#troubleshooting)
- [Known limitations](#known-limitations)
- [Version and identity](#version-and-identity)
- [Contributing](#contributing)
- [Acknowledgements](#acknowledgements)
- [License](#license)

## Why Stillliving

Most productivity software asks you to do more. Stillliving starts from the opposite fact: the calendar is finite. It shows the count honestly, without urgency theatre, then gets out of the way.

The rules behind the interface:

- **Days remaining is the hero.** It is the first number on Today, set in Fraunces at display scale. Nothing competes with it.
- **A horizon, not a prediction.** The default life expectancy is 75 years, editable from 20 to 150. The floor rises to your next birthday once you pass twenty, so the horizon always reaches ahead of today. The app never presents the end date as fate.
- **One humane action.** Mark today, add a note, or leave it. There are no streaks, scores, guilt, or productivity jargon.
- **Local first.** No account, no analytics, no ads, no cloud sync. Your data stays in a local database until you export it.
- **Honest platform limits.** If a platform cannot deliver a reminder in the background, the app says so instead of pretending.

## Features

### Today

- Date line, current week of the horizon, and percentage lived.
- **Days remaining** at display scale, with days lived, horizon basis, and a thin lived/ahead progress bar.
- A week strip with an ember ring for today, moss fill for counted days, and gold marks for notes and milestones.
- A reflection card with a prompt, saved note, labelled mood, and counted state.
- Age, weeks lived, and days to the next birthday, with a route into “Life in numbers.”
- The nearest or a random memory behind, and the nearest or a random milestone ahead, in one “Remembered” card.
- A past-horizon state that states the fact and offers a direct action to raise the horizon.

### Life calendar

- **Days:** one square per day for the whole horizon, fitted to the available window with no page scroll. Hovering enlarges a day and reads it out; tapping a past or present day opens the editor.
- **Weeks:** one square per week, 52 columns per year, decade labels in the gutter. Lived weeks in ink, the current week in ember, future weeks as hairlines, milestones as gold dots. The grid keeps legible squares and scrolls inside the page.
- **Years:** a compact year-by-year view for stepping back.
- **Months:** a closer view for seeing a single chapter. Each life year runs birthday to birthday across 13 month cards, with the partial first and last months clipped to the days inside the year.
- Hover captions, tappable week sheets, reflection and milestone details, and a route into the surrounding year.
- On desktop, the sidebar collapses to an icon rail to give the grid more room.
- A screen-reader summary and year chips, because individual week cells are not usable touch targets on their own.

### Reflections

- A free-form note, one of five labelled moods: **Low, Tender, Steady, Good, Bright**.
- An optional “this day counted” mark.
- Past days are editable from the week strip, the month view, or the year view.
- Saving an empty entry removes it; deleting a reflection always asks first.
- No word limits, prompts, or streaks. One line is enough.

### Milestones

- Beginnings, endings, chapters, people, places, work, and home.
- A timeline grouped into **Ahead** and **Behind**, with date blocks, relative-day copy, and kind chips.
- Milestones appear on the life calendar and in Today's “Remembered” card.
- Empty state: “No marks yet. The first can be today.”

### Settings

- Birthdate and horizon. The horizon is disabled until a birthdate exists, and a birthdate change that would fall behind the saved horizon is refused with a prompt to raise it first.
- A Today marks mode: nearest, or a stable random memory that changes once a day.
- System, light, or dark appearance.
- Week starts on Monday or Sunday.
- Platform-aware reminder controls and a chosen time.
- Backup export and import, record counts, and last-backup time.
- Version, privacy statement, typeface licences, and a confirmed “Reset everything.”

### Backup

- Export a pretty-printed, versioned JSON file at any time.
- Import with **merge** or **replace** after a strict validation pass.
- A 10 MB cap, clear format errors, and no silent partial writes.

## Screens

| Today, light | Today, dark | Life calendar |
| --- | --- | --- |
| ![Today light](docs/screenshots/today-desktop-light.png) | ![Today dark](docs/screenshots/today-desktop-dark.png) | ![Life calendar](docs/screenshots/life-desktop-light.png) |

| Milestones | Settings | Phone |
| --- | --- | --- |
| ![Milestones](docs/screenshots/milestones-desktop-light.png) | ![Settings](docs/screenshots/settings-desktop-light.png) | ![Today on a phone](docs/screenshots/today-phone-light.png) |

The screenshots use the seeded demo profile. `lib/main_demo.dart` is never included in a production build.

## Design

Stillliving should feel like a well-made book left open on a quiet table: warm paper, dark ink, one ember accent, and enough space for the number to land. The full system is documented in [docs/DESIGN.md](docs/DESIGN.md).

### Palette

The palette is a Flutter `ThemeExtension` (`StillPalette`), not a set of hard-coded widget colours.

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| Paper | `#F6F0E5` | `#12100E` | App background |
| Surface | `#FFFBF4` | `#1C1916` | Cards, sheets |
| Ink | `#1C1A17` | `#F3ECDF` | Primary text |
| Muted ink | `#6E675B` | `#A89E8D` | Secondary text, labels |
| Hairline | `#E5DAC8` | `#302A22` | Borders, rules |
| Ember | `#A94B2F` | `#E18962` | Primary action, today, focus |
| Moss | `#5F6F57` | `#95A585` | Counted days |
| Gold | `#B58B45` | `#D6B36C` | Milestone marks |

Light ink on paper measures 15.31:1 and dark ink on paper 16.16:1. Gold is 2.75:1 on light paper and is restricted to decorative dots and rings; it is never used for small text. Moods are always labelled in words, so colour is never the only signal.

### Type

Both typefaces are bundled variable TTFs with their OFL licence files. Nothing is fetched at runtime.

- **Fraunces**: display serif for hero numbers, headlines, pull quotes, and the wordmark.
- **Instrument Sans**: UI grotesk for labels, forms, navigation, body copy, and buttons.

### Layout

- Spacing scale: 4 / 8 / 12 / 16 / 24 / 32 / 48 / 64.
- Radii: 8–12 px for controls, 16 px for cards and dialogs, 20 px for the top of sheets.
- Flat surfaces, hairline rules, no glassmorphism, no decorative gradients, no emoji.

| Width | Layout |
| --- | --- |
| **< 640 px** | One column, bottom navigation, 20 px gutters |
| **640–1019 px** | One column, bottom navigation, 32 px gutters |
| **≥ 1020 px** | 232 px left rail, content pane, two-column Today |

Content widths are 1120 px for Today, 900 px for Milestones, and 860 px for Settings. Cards fill their available width rather than shrink-wrapping.

### Motion and accessibility

Transitions are short fades and 8–12 px translations. Progress bars animate once on entry and never loop. Focus rings use the ember token, day cells expose full dates and state through semantics, icon-only controls carry tooltips, and layouts reflow at phone, tablet, and desktop widths. Text scaling is expected to wrap rather than clip.

## Platform support

| Platform | App | Daily reminders | Home widget | Release asset |
| --- | --- | --- | --- | --- |
| Android 7.0+ (API 24) | Yes | Inexact local notifications | Yes, 4×2 cells | Debug-signed APK |
| Windows 10/11 x64 | Yes | 30-day toast queue | No | Portable x64 zip |
| iOS | Yes | Local notifications | No | Unsigned IPA |
| macOS | Yes | Local notifications | No | Unsigned arm64 app zip |
| Linux x64 | Yes | While the app is running | No | Portable x64 tar.gz |
| Web | Yes | In-app nudge only | No | Static web zip |

Limitations are stated in the product as well as here:

- **Web** keeps data in IndexedDB. Clearing browser storage deletes it, so export a backup. A reminder cannot fire when the tab is closed.
- **Windows** schedules one-off toasts roughly 30 days ahead; the queue is renewed whenever the app opens or resumes.
- **Linux** scheduled notifications depend on the app process staying alive.
- **iOS and macOS widgets** are out of scope for this release.
- **Release assets are unsigned.** Android APKs use the debug signing key, the iOS IPA is unsigned, the macOS app is not notarized, and the Windows and Linux bundles carry no signatures.

## Getting started

### Requirements

- **Flutter 3.50.2** stable (Dart 3.14.2 is bundled). The project does not use FVM.
- A platform toolchain for the targets you want to build:
  - **Android:** Android SDK platform 37, build tools, Java 17, and the Gradle wrapper (9.5.0) downloaded on first build.
  - **Windows:** Visual Studio 2022 with “Desktop development with C++.”
  - **iOS/macOS:** Xcode and CocoaPods on macOS.
  - **Linux:** `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, and `liblzma-dev`.
- No backend, API keys, or environment variables are required.

Check the local setup with `flutter doctor`, then:

```bash
flutter pub get
flutter run
```

To choose a target explicitly:

```bash
flutter run -d windows
flutter run -d macos
flutter run -d linux
flutter run -d chrome
flutter run -d <android-device-id>
```

### Demo and screenshot mode

`lib/main_demo.dart` seeds an in-memory profile with sample reflections and milestones. It never touches the real database and is never used by a production build.

```bash
flutter run -d chrome --target lib/main_demo.dart
```

For a local production web preview:

```bash
flutter build web --release
python -m http.server 4173 --directory build/web
```

Then open `http://127.0.0.1:4173`.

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

`flutter build web` also works with `--no-wasm-dry-run` when you want a faster local check and do not need the WASM compatibility probe.

### Brand assets

All launcher icons and splash screens are generated from one source. Edit `tool/generate_brand_assets.ps1`, run it, then regenerate the platform outputs:

```powershell
pwsh tool/generate_brand_assets.ps1
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Do not hand-edit the generated PNGs in platform folders.

## How it works

The architecture is documented in full in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). The short version:

### Stack

| Layer | Choice |
| --- | --- |
| UI | Flutter 3.50.2 / Dart 3.14.2, Material 3 via `material_ui` |
| State | `flutter_riverpod` 3.5, hand-written `Notifier`s, no code generation |
| Storage | `sembast` on native, `sembast_web` (IndexedDB) on web |
| Dates | `intl` for formatting; UTC date-only arithmetic in `core/date` |
| Reminders | `flutter_local_notifications`, `timezone`, `flutter_timezone` |
| Widget | `home_widget` plus a Kotlin `AppWidgetProvider` (Android only) |
| Files | `file_picker` for backup export and import |
| Fonts | Fraunces and Instrument Sans, bundled locally |

There is no router, dependency-injection framework, or backend. Navigation is an `IndexedStack` inside `AppShell`, so each destination keeps its scroll position.

### Layering

```text
core  <-  features  ->  data
  ^          |           ^
  |          v           |
services  <-  state  ----
```

- `core` contains theme, date math, models, formatting, and shared widgets. It must not import `features`.
- `features` contain onboarding, Today, Life, reflections, milestones, insights, and settings.
- `state` owns the single `AppDataController` and derived providers.
- `data` owns the repository contract, Sembast implementation, in-memory test repository, and backup codec.
- `services` wrap platform capabilities behind interfaces with conditional imports for web.

Platform code never leaks into the web bundle: `dart:io`, notification plugins, and `home_widget` are selected through conditional imports and no-op stubs.

### State and persistence

`AppDataController` is the single source of truth for persisted state. It holds an immutable `AppSnapshot` and exposes intent-level methods such as:

- `completeOnboarding`
- `updateSettings`
- `saveReflection` / `deleteReflection`
- `saveMilestone` / `deleteMilestone`
- `replaceAll` / `applyImport`
- `resetEverything`
- `syncForResume`
- `exportBackup` / `pickBackup`

Every mutation keeps the previous snapshot, applies an optimistic update, persists through `AppRepository`, and restores the previous snapshot if persistence fails. On success it refreshes the Android widget and, when relevant, the reminder schedule.

Derived providers keep widgets simple: `settingsProvider`, `reflectionsProvider`, `milestonesProvider`, `lifeStatsProvider`, `todayMomentsProvider`, and `todayProvider`. `TodayController` schedules a one-shot timer for the next local midnight, and `AppShell` refreshes it when the app resumes, so a device left asleep overnight never shows stale counts.

### Date math

Calendar days are stored as UTC midnight (`DateTime.utc(year, month, day)`). Timestamps such as `createdAt`, `updatedAt`, and `exportedAt` are UTC instants. This separation keeps day counts stable across DST changes and timezone travel.

`LifeMath.compute` is pure and returns:

- total days on the horizon
- days lived and remaining, clamped at birth and past the horizon
- percentage lived
- weeks lived and remaining
- age in years, months, and days
- days until the next birthday
- horizon end date

Calendar-year addition clamps 29 February to 28 February in non-leap years. The life grid's 52-column layout is deliberately approximate; every headline statistic comes from the exact date math.

### Data model

| Record | Fields |
| --- | --- |
| Settings | `birthdate`, `horizonYears` (20–150), `weekStart`, `themeMode`, `reminderEnabled`, `reminderMinutes`, `todayMarksMode`, `lastBackupAt` |
| Reflection | `date` (`yyyy-MM-dd`, record key), `note`, `mood` (1–5), `counted`, `updatedAt` |
| Milestone | `id`, `title`, `date`, `kind`, `note`, `createdAt`, `updatedAt` |
| Backup | `app`, `schemaVersion`, `exportedAt`, `appVersion`, `settings`, `reflections`, `milestones` |

## Your data

### Where it lives

- **Native apps:** a Sembast database named `stillliving.db` in the platform application-support directory.
- **Web:** the same database shape in IndexedDB.
- **Backups:** wherever you choose to save the JSON file. The app does not upload it anywhere.

There is no telemetry, no analytics SDK, no account system, and no remote configuration. The app does not fetch fonts or content at runtime. Network access is whatever the platform itself performs for installation and updates.

### Backup format

Exports are plain, unencrypted JSON named `stillliving-backup-YYYY-MM-DD.json`. A minimal document looks like this:

```json
{
  "app": "stillliving",
  "schemaVersion": 1,
  "exportedAt": "2026-12-10T02:45:01.557Z",
  "appVersion": "2.0.1+2",
  "settings": {
    "birthdate": "1992-03-14",
    "horizonYears": 75,
    "weekStart": "monday",
    "themeMode": "light",
    "reminderEnabled": true,
    "reminderMinutes": 1200,
    "todayMarksMode": "random",
    "lastBackupAt": null
  },
  "reflections": [
    {
      "date": "2026-12-10",
      "note": "A slow morning, then the long walk home.",
      "mood": 4,
      "counted": true,
      "updatedAt": "2026-12-10T02:38:30.073Z"
    }
  ],
  "milestones": [
    {
      "id": "m-hoxqwstzmo",
      "title": "Japan, finally",
      "date": "2027-01-25",
      "kind": "place",
      "note": "",
      "createdAt": "2026-12-10T02:41:38.244Z",
      "updatedAt": "2026-12-10T02:41:38.244Z"
    }
  ]
}
```

Import validates the whole document before writing: app id, schema version, settings ranges, mood values, calendar dates, timestamps, record counts, and the 10 MB cap. Merge keeps the record with the newer `updatedAt`; replace swaps the complete snapshot. Import is applied through the same controller as every other mutation, so the UI, widget, and reminder schedule stay consistent.

**The backup is not encrypted.** Store it somewhere you trust. Anyone with the file can read your birthdate, notes, and milestones.

## Reminders

Reminders are scheduled locally; there is no push server. The chosen time is stored as minutes after midnight, defaulting to 20:00.

- **Android:** channel `daily_reflection`, name “Daily reflection,” default importance and priority, inexact scheduling to avoid the exact-alarm permission. Android 13+ asks for notification permission. Boot receivers restore the schedule after a restart.
- **iOS and macOS:** local notifications with alert permission; badge and sound are not requested.
- **Windows:** one-off toasts queued roughly 30 days ahead. The primary ID is 4100 and the daily queue uses 4200–4229. The queue is refreshed on startup and resume.
- **Linux:** delivered while the process is alive.
- **Web:** an in-app nudge only. There is no service-worker notification path.

Notifications reschedule by stable ID, so changing the time replaces the old schedule instead of duplicating it. Tapping a reminder returns to Today.

## Android home widget

The widget is a 4×2 RemoteViews layout with a 250 dp minimum width, a 90 dp minimum height, and a 24-hour update period. It shows days remaining, percentage lived, and a thin progress line.

`AndroidHomeWidgetService` writes these values through `home_widget`:

- `days_remaining`
- `percent_lived`
- `horizon_years`
- `birthdate`
- `widget_ready`

`StilllivingWidgetProvider.kt` recomputes the count from the birthdate on every update with `java.util.Calendar`, so the daily launcher refresh stays accurate even if the app has not been opened. It avoids `java.time` because `minSdk` is 24. If recomputation fails, it falls back to the saved scalars. Tapping the widget opens `MainActivity`.

## Builds and CI

`.github/workflows/build.yml` pins Flutter **3.50.2** and Java **17** for Android. It runs only on pull requests and manual dispatch; pushes to `main` and tag creation do not start builds.

- **Test matrix:** `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze --fatal-infos`, and `flutter test` on Linux, Windows, and macOS.
- **Web:** release web build, uploaded as the `stillliving-web` artifact.
- **Android APK:** release build, debug-signed, staged as `stillliving-android.apk` in the `stillliving-android-apk` artifact.
- **Windows x64:** release build packaged as `stillliving-windows-x64.zip`.
- **Linux x64:** release bundle packaged as `stillliving-linux-x64.tar.gz`.
- **Apple:** the macOS and unsigned iOS builds share one `macos-latest` runner. macOS is packaged as `stillliving-macos-<arch>.zip` (unsigned, not notarized; the hosted runner produces `arm64`). iOS is built with `--no-codesign` and packaged as an unsigned IPA (`Payload/Runner.app`) at `stillliving-ios-unsigned.ipa`.

Pull requests run only the three-platform test matrix and the web build; native jobs are skipped to conserve CI minutes. Manual runs build the full matrix. There are no signing secrets, store credentials, or store publishing steps.

### Releasing

Releases are built only by manual dispatch, so publishing a release or pushing a tag never starts a build:

1. Update `version:` in `pubspec.yaml` (for example `2.0.1+2`) and commit it to `main`.
2. Open **Actions → Build Stillliving → Run workflow**, choose `main`, and enter the release version in the `tag` input. Either `v2.0.1` or the full `v2.0.1+2` works; the `+build` suffix is stripped before validation. From the command line:

   ```bash
   gh workflow run build.yml --repo Khurram-Devs/Stillliving --ref main -f tag=v2.0.1
   ```

   Leave `tag` empty to build the full matrix without creating a release.
3. Stable tags must match the base version in `pubspec.yaml`. Prerelease tags such as `v2.0.1-rc.1` skip the version match and are marked as prereleases.
4. When every job succeeds, `Draft GitHub Release` creates a **draft** release with generated notes and six versioned assets:
   - `stillliving-v2.0.1-android.apk`
   - `stillliving-v2.0.1-ios-unsigned.ipa`
   - `stillliving-v2.0.1-windows-x64.zip`
   - `stillliving-v2.0.1-linux-x64.tar.gz`
   - `stillliving-v2.0.1-macos-arm64.zip`
   - `stillliving-v2.0.1-web.zip`
5. Review the draft on the Releases page and publish it. The tag is created when the draft is published; because the workflow has no `push` trigger, this does not start another run. Re-running the dispatch with the same tag uploads fresh assets to the existing release in place.

The individual build artifacts are also available from the workflow run.

### Installing release assets

The builds are unsigned, so each platform shows a security prompt or needs a workaround:

| Asset | How to install |
| --- | --- |
| Android APK | Allow installs from unknown sources when prompted. |
| Windows x64 zip | Extract the zip and run `stillliving.exe`. SmartScreen may warn; choose **More info** then **Run anyway**. |
| macOS arm64 zip | Unzip, then right-click `Stillliving.app` and choose **Open**, or run `xattr -dr com.apple.quarantine Stillliving.app`. Built for Apple Silicon. |
| Linux x64 tar.gz | Extract, then run `./bundle/stillliving`. GTK 3 and the usual desktop libraries are required. |
| iOS unsigned IPA | Cannot install directly. Use a sideloading tool such as AltStore or Sideloadly with your own Apple ID. |
| Web zip | Unzip and serve the folder over HTTP or HTTPS; opening `index.html` directly from disk will not work. |

## Testing

```bash
flutter test
```

The suite currently covers:

- `test/life_math_test.dart`: leap years, 29 February, month ends, week starts, age, next birthday, past horizon, and horizon changes.
- `test/backup_codec_test.dart`: encode, parse, validate, and merge round trips, including malformed documents.
- `test/app_widget_test.dart`: onboarding, Today, Remembered card, and Settings horizon smoke tests with an in-memory repository.
- `test/life_grid_test.dart`: day viewport fit, week scroll, and 13-month coverage.
- `test/today_moments_test.dart`: nearest and stable random selection of remembered marks and milestones.
- `test/support/fakes.dart`: no-op reminder and widget services.

Tests never touch platform plugins or the real database. CI runs the same format, analyze, and test commands on Linux, Windows, and macOS, and treats analyzer infos as failures.

## Project structure

```text
lib/
  main.dart                 production entrypoint
  main_demo.dart            seeded demo for screenshots
  app/                      app widget, bootstrap, responsive shell
  core/
    date/                   date-only helpers and LifeMath
    format/                 Intl-based display formatting
    models/                 Settings, Reflection, Milestone, AppSnapshot, Mood
    theme/                  StillPalette extension and Material theme
    widgets/                brand, layout, dialogs
  data/                     Sembast database, repositories, backup codec
  features/                 onboarding, today, life, reflections, milestones,
                            insights, settings
  services/                 reminders and Android widget bridge
assets/
  brand/                    icon and splash sources
  fonts/                    Fraunces, Instrument Sans, OFL licences
docs/
  ARCHITECTURE.md
  DESIGN.md
  screenshots/
test/                       unit and widget tests
tool/
  generate_brand_assets.ps1
```

## Troubleshooting

**`flutter pub get` fails.** Confirm Flutter 3.50.2 with `flutter --version`; older SDKs cannot resolve the pinned dependency set.

**Android build stops at Gradle validation.** Flutter 3.50 requires Gradle 9.3.1 or newer. The wrapper is pinned to 9.5.0 and AGP to 9.3.1; update both together rather than bypassing the check with `--android-skip-build-dependency-validation`.

**Android release build uses a debug key.** That is intentional for these unsigned release assets. Add a real signing config before distributing through a store.

**Web data disappeared.** Browser storage was cleared. IndexedDB is the only web store; export backups regularly.

**A reminder did not fire.** Check notification permission, battery optimisation, and whether the platform can deliver in the background. Windows needs the app opened within the last 30 days; Linux needs the process alive; web needs the tab open.

**The Android widget is stale.** Add the widget after the first launch has saved a birthdate, then let the launcher refresh. Opening the app also refreshes it.

**`flutter doctor` reports missing desktop toolchains.** Install only the toolchain for the platform you intend to build. CI builds the others.

## Known limitations

- The app is English-only. There is no localization framework in this release.
- There are no profiles, accounts, or cloud sync. One local life per device.
- Backup files are unencrypted JSON.
- iOS and macOS home-screen widgets are not implemented.
- The Android widget is Android-only; no Wear OS, lock-screen, or Live Activity variants.
- Windows and Linux packages are portable artifacts, not installers.
- The app is not a medical, financial, or actuarial tool. The horizon is a framing device.

Possible future work, not committed to this release:

- Signed and notarized store builds.
- Final application ID once a domain is owned.
- iOS/macOS widgets.
- Optional backup encryption.
- Localization.

## Version and identity

| Item | Value |
| --- | --- |
| Version | **2.0.1+2** |
| Product name | Stillliving |
| Tagline | Still here. Still counting. |
| Application ID | `io.github.khurramdevs.stillliving` |
| Android `minSdk` | 24 |
| Android `compileSdk` | 37 |
| Linux application ID | `io.github.khurramdevs.stillliving` |
| Database | `stillliving.db` |

The application ID is **provisional** and should be changed once, before any store release, if a domain is acquired.

## Contributing

- Work on a feature branch, never directly on `main`.
- By opening a pull request, you agree to the contribution terms in [LICENSE](LICENSE). Only submit work you have the right to contribute.
- Run `dart format lib test`, `flutter analyze --fatal-infos`, and `flutter test` before opening a pull request.
- Keep the layering rules: `core` must not import `features`; widgets must not write Sembast records; mutations belong in `AppDataController`.
- Keep calendar days as UTC midnight; do not do date arithmetic with local `DateTime` or raw durations across months.
- Preserve the optimistic-update/rollback pattern.
- Read [docs/DESIGN.md](docs/DESIGN.md) before changing palette, typography, spacing, or screen composition.
- Update this README and the relevant docs when commands, setup, APIs, or user-visible behaviour change.
- Do not hand-edit generated platform icons or splash PNGs; update the generator and regenerate.

## Acknowledgements

- [Flutter](https://flutter.dev) and the Material team.
- [Fraunces](https://fonts.google.com/specimen/Fraunces) by Undercase Type, and [Instrument Sans](https://fonts.google.com/specimen/Instrument+Sans) by Rodrigo Fuenzalida, both under the SIL Open Font License.
- The Sembast, Riverpod, `flutter_local_notifications`, `home_widget`, `file_picker`, and `timezone` maintainers.
- Everyone who keeps a quiet calendar.

## License

Stillliving is source-available, not open source. The [Stillliving Source-Available License 1.0](LICENSE) allows you to install and run the official app for personal, non-commercial use. It does not allow redistribution, rebranding, resale, public hosting, or private modification.

Contributions are welcome through pull requests. Submitting a pull request grants Khurram-Devs the contribution rights described in the license.

Bundled typefaces remain under the SIL Open Font License; their licence files live in `assets/fonts/`.
