# Architecture

Stillliving is a Flutter application with a small, deliberate surface: one local database, one state container, and platform services hidden behind interfaces. The goal is that every screen can be built from a plain in-memory snapshot, and every platform limitation has a graceful fallback.

## Stack

| Layer | Choice |
| --- | --- |
| UI | Flutter 3.50.2 / Dart 3.14.2, Material 3 via `material_ui` |
| State | `flutter_riverpod` 3.5, hand-written `Notifier`s, no code generation |
| Storage | `sembast` on native, `sembast_web` (IndexedDB) on web |
| Dates | `intl` for formatting; UTC date-only arithmetic in `core/date` |
| Reminders | `flutter_local_notifications`, `timezone`, `flutter_timezone` |
| Widget | `home_widget` + Kotlin `AppWidgetProvider` (Android only) |
| Files | `file_picker` for backup export/import |
| Fonts | Fraunces and Instrument Sans, bundled locally |

No router, no dependency injection framework, no backend. Navigation is an `IndexedStack` inside `AppShell` so each destination keeps its scroll position.

## Startup

`lib/main.dart` calls `bootstrap()` before `runApp`:

1. `WidgetsFlutterBinding.ensureInitialized()`.
2. `AppDatabase.open()` selects the platform factory by conditional import:
   - `database_factory_io.dart` → `getApplicationSupportDirectory()/stillliving.db`
   - `database_factory_web.dart` → IndexedDB database `stillliving.db`
3. `SembastAppRepository.load()` reads settings, reflections, and milestones. Corrupt individual records are skipped rather than blocking startup.
4. The reminder service is created and initialized. Failure is non-fatal: `isReady` stays false.
5. The Android widget is refreshed with the current stats when a birthdate exists.
6. An enabled reminder is rescheduled.
7. `ProviderScope` receives overrides for the loaded snapshot, repository, reminder service, widget service, and app version.

If bootstrap throws, `StartupFailureApp` renders a branded, dependency-free error screen. A storage failure never presents a blank window.

## Source layout

```text
lib/
  main.dart                  production entrypoint
  main_demo.dart             seeded in-memory demo for screenshots
  app/
    app.dart                 MaterialApp, RootGate
    bootstrap.dart           database + services + start-up state
    shell.dart               responsive navigation shell
  core/
    date/                    date-only helpers and LifeMath
    format/                  Intl-based display formatting
    models/                  Settings, Reflection, Milestone, AppSnapshot, Mood
    theme/                   palette extension and Material theme
    widgets/                 brand, layout, dialogs
  data/
    app_database.dart        conditional database opener
    app_repository.dart      repository contract
    sembast_app_repository.dart
    memory_app_repository.dart
    backup_codec.dart        versioned JSON encode/validate/merge
    backup_file_service.dart file dialogs and byte handling
  features/
    onboarding/              two-step introduction
    today/                   hero, week strip, reflection card, stats
    life/                    weeks/years/months calendar
    reflections/             day editor and mood styling
    milestones/              timeline and editor
    insights/                “life in numbers” sheet
    settings/                identity, appearance, reminders, data, about
  services/
    reminders/               native + web fallback
    home_widget/             Android bridge + no-op stub
```

Feature files may import `core`, `data`, and `state`; `core` must not import `features`. Platform-specific code lives in `services` behind the conditional-import pattern so web builds never pull in `dart:io` plugins.

## State and data flow

`AppDataController` is the single source of truth for persisted state. It holds an immutable `AppSnapshot` and exposes intent-level methods:

- `completeOnboarding`
- `updateSettings`
- `saveReflection` / `deleteReflection`
- `saveMilestone` / `deleteMilestone`
- `replaceAll` / `applyImport`
- `resetEverything`
- `syncForResume`
- `exportBackup` / `pickBackup`

Every mutation follows the same shape:

1. Keep the previous snapshot.
2. Apply an optimistic in-memory update so the UI responds immediately.
3. Persist through `AppRepository`.
4. On failure, restore the previous snapshot and rethrow so the caller can show an error.
5. On success, refresh the Android widget and, when relevant, the reminder schedule.

Derived providers keep widgets simple:

- `settingsProvider`, `reflectionsProvider`, `milestonesProvider`
- `lifeStatsProvider` → `LifeStats?` from `LifeMath.compute`
- `todayMomentsProvider` → nearest or stable daily-random mark behind and milestone ahead
- `todayProvider` → refreshes just after local midnight and on app resume

`TodayController` schedules a one-shot timer for the next local midnight. `AppShell` also refreshes it on `AppLifecycleState.resumed`, so a device left asleep overnight never shows stale counts.

## Data model

| Record | Fields |
| --- | --- |
| Settings | `birthdate`, `horizonYears` (20–150), `weekStart`, `themeMode`, `reminderEnabled`, `reminderMinutes`, `todayMarksMode`, `lastBackupAt` |
| Reflection | `date` (`yyyy-MM-dd`, record key), `note`, `mood` (1–5), `counted`, `updatedAt` |
| Milestone | `id`, `title`, `date`, `kind`, `note`, `createdAt`, `updatedAt` |
| Backup document | `app: "stillliving"`, `schemaVersion: 1`, `exportedAt`, `appVersion`, settings, reflections, milestones |

Calendar days are stored as UTC midnight (`DateTime.utc(year, month, day)`). Timestamps such as `updatedAt` and `exportedAt` are UTC instants. This separation is what keeps day counts stable across DST changes and timezone travel.

## Date math

`LifeMath.compute` is pure and returns:

- total days on the horizon
- days lived and remaining (clamped at birth and past-horizon)
- percentage lived
- weeks lived and remaining
- age in years/months/days
- days until the next birthday
- horizon end date

Calendar-year addition clamps 29 February to 28 February in non-leap years. Before-birth and past-horizon states are clamped rather than producing negative numbers. The life grid's 52-column layout is explicitly approximate; all headline statistics come from exact date math.

Unit tests cover leap years, 29 February, month ends, week starts, age, next birthday, past horizon, and horizon changes.

## Platform services

### Reminders

`ReminderService` exposes `supportsScheduledNotifications`, `isReady`, `requestPermission`, `scheduleDaily`, `cancelDaily`, and a tap stream. The conditional import selects:

- `NativeReminderService` (Android, iOS, macOS, Windows, Linux)
- `InAppReminderService` (web)

Native scheduling uses `timezone` with the device's IANA zone. Android uses `AndroidScheduleMode.inexactAllowWhileIdle` to avoid the exact-alarm permission. Notification IDs are stable so rescheduling replaces rather than duplicates. Taps emit on a broadcast stream; `AppShell` listens and returns to Today.

Platform caveats:

- Android needs `POST_NOTIFICATIONS` (API 33+) and boot receivers for rescheduling.
- Windows queues one-off toasts about 30 days ahead (IDs 4200–4229 plus the primary 4100), refreshed on startup and resume.
- Linux can only deliver while the process is alive.
- Web shows an in-app banner; there is no service worker notification path.

### Android widget

`AndroidHomeWidgetService` writes scalar values through `home_widget`:

- `days_remaining`
- `percent_lived`
- `horizon_years`
- `birthdate`
- `widget_ready`

`StilllivingWidgetProvider.kt` recomputes the count from the birthdate with `java.util.Calendar` on every update, so the daily launcher refresh stays accurate even if the app has not been opened. It intentionally avoids `java.time` because `minSdk` is 24. If recomputation fails, it falls back to the saved scalars. Tapping the widget opens `MainActivity`.

The layout is a RemoteViews `LinearLayout` with paper/ink/ember colors, a serif day count, and a thin progress bar. `updatePeriodMillis` is 24 hours.

### Backup

`BackupCodec` owns the format; `BackupFileService` only moves bytes.

- Export: pretty-printed JSON, sorted reflections, file name `stillliving-backup-YYYY-MM-DD.json`.
- Parse: strict validation of app id, schema version, settings range, mood values, calendar dates, timestamps, and record counts; 10 MB cap; clear `BackupFormatException` messages.
- Merge: the record with the newer `updatedAt` wins. Replace swaps the complete snapshot.
- Import is applied through `AppDataController.replaceAll`, so UI state, widget data, and reminder scheduling stay consistent.

The file is unencrypted by design. The UI states that plainly.

## Responsive shell

`AppShell` measures the window once per build:

- **< 1020 px:** top wordmark, `IndexedStack`, `NavigationBar` at the bottom.
- **≥ 1020 px:** 232 px left rail, hairline divider, content pane.

Each feature applies its own `PageContainer` max width (Today 1120, Settings 860, Milestones 900). This keeps prose readable on wide screens without a second navigation system.

## Testing

- `test/life_math_test.dart`: pure date arithmetic.
- `test/backup_codec_test.dart`: encode/parse/validate/merge round trips.
- `test/app_widget_test.dart`: onboarding, Today, Remembered card, and Settings horizon smoke tests with an in-memory repository.
- `test/life_grid_test.dart`: day viewport fit, week scroll, and 13-month coverage.
- `test/today_moments_test.dart`: nearest and stable random selection of remembered marks and milestones.
- `test/support/fakes.dart`: no-op reminder and widget services.

Tests never touch platform plugins or the real database.

## CI

`.github/workflows/build.yml` pins Flutter 3.50.2 and runs only on pull requests and manual dispatch. Pushes to `main` and tag creation do not start builds.

- test matrix on Linux, Windows, and macOS: format check, analyze with `--fatal-infos`, tests
- web release build (`stillliving-web` artifact)
- Android release APK (debug-signed)
- Windows x64 zip
- Linux x64 tar.gz
- macOS + unsigned iOS on one `macos-latest` runner: macOS app zip labeled with the runner architecture (`arm64` on the current hosted runner), and an unsigned IPA built from `Payload/Runner.app`

Pull requests run the test matrix and web build; manual dispatch builds the full matrix. A manual dispatch with a `tag` input strips an optional `+build` suffix, validates the tag against `pubspec.yaml` for stable tags, and marks prerelease tags as prereleases. The `release` job downloads every artifact, names assets with the tag, and creates or updates a draft GitHub Release using a job-scoped `contents: write` token. Because there is no `push` trigger, publishing the draft and creating its tag does not start another run. No signing secrets or store credentials exist in the repository.
