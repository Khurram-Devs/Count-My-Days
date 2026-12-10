import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/date/dates.dart';
import 'core/models/app_snapshot.dart';
import 'core/models/milestone.dart';
import 'core/models/mood.dart';
import 'core/models/reflection.dart';
import 'core/models/settings.dart';
import 'data/memory_app_repository.dart';
import 'state/providers.dart';

/// Screenshot/demo entrypoint with fixed sample data.
///
/// This is never used by a production build. Run it with:
/// `flutter run -d chrome --target lib/main_demo.dart`
void main() {
  final DateTime today = todayDate();
  final DateTime born = DateTime.utc(1992, 3, 14);
  final DateTime now = DateTime.now().toUtc();

  Reflection reflection(
    int daysAgo,
    Mood mood,
    String note, {
    bool counted = true,
  }) {
    final DateTime date = today.subtract(Duration(days: daysAgo));
    return Reflection(
      date: dateKey(date),
      note: note,
      mood: mood,
      counted: counted,
      updatedAt: now,
    );
  }

  Milestone milestone(
    String id,
    String title,
    int daysFromToday,
    MilestoneKind kind,
    String note,
  ) {
    final DateTime date = today.add(Duration(days: daysFromToday));
    return Milestone(
      id: id,
      title: title,
      date: date,
      kind: kind,
      note: note,
      createdAt: now,
      updatedAt: now,
    );
  }

  final AppSnapshot snapshot = AppSnapshot(
    settings: Settings(
      birthdate: born,
      horizonYears: 75,
      weekStart: WeekStart.monday,
      themeMode: ThemeMode.system,
      reminderEnabled: false,
    ),
    reflections: <String, Reflection>{
      for (final Reflection value in <Reflection>[
        reflection(0, Mood.good, 'A slow morning, then the long walk home.'),
        reflection(1, Mood.steady, 'Finished the chapter I kept putting down.'),
        reflection(
          2,
          Mood.bright,
          'Dinner with people who knew me first.',
          counted: false,
        ),
        reflection(4, Mood.tender, 'Rain all afternoon. I let it be quiet.'),
        reflection(7, Mood.good, 'The first cold morning that felt welcome.'),
        reflection(
          11,
          Mood.low,
          'A hard day. I showed up anyway.',
          counted: false,
        ),
        reflection(
          18,
          Mood.steady,
          'Cleared the desk. Found an old photograph.',
        ),
        reflection(32, Mood.bright, 'Swam in the sea in October.'),
        reflection(60, Mood.good, 'Mum called. We talked for an hour.'),
        reflection(95, Mood.tender, 'Packed the last box.'),
      ])
        value.date: value,
    },
    milestones: <Milestone>[
      milestone(
        'demo-flat',
        'The little flat by the park',
        -900,
        MilestoneKind.home,
        'Two rooms, one good window, and the first place that was ours.',
      ),
      milestone(
        'demo-studio',
        'Started at the studio',
        -420,
        MilestoneKind.work,
        'A smaller room and a longer walk. Worth it.',
      ),
      milestone(
        'demo-sundays',
        'A year of Sundays',
        -180,
        MilestoneKind.chapter,
        'One unhurried day each week, kept clear on purpose.',
      ),
      milestone(
        'demo-japan',
        'Japan, finally',
        47,
        MilestoneKind.place,
        'The trip we kept moving forward. Booked this time.',
      ),
      milestone(
        'demo-seventy',
        "Mum's 70th",
        230,
        MilestoneKind.person,
        'The whole family in one room.',
      ),
    ],
  );

  runApp(
    ProviderScope(
      overrides: [
        initialSnapshotProvider.overrideWithValue(snapshot),
        appRepositoryProvider.overrideWithValue(MemoryAppRepository(snapshot)),
        appVersionProvider.overrideWithValue('2.0.0+1'),
      ],
      child: const StilllivingApp(),
    ),
  );
}
