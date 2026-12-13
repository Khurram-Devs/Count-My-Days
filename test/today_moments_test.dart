import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stillliving/core/date/dates.dart';
import 'package:stillliving/core/models/app_snapshot.dart';
import 'package:stillliving/core/models/milestone.dart';
import 'package:stillliving/core/models/reflection.dart';
import 'package:stillliving/core/models/settings.dart';
import 'package:stillliving/state/providers.dart';

AppSnapshot _snapshot({required TodayMarksMode mode, required DateTime today}) {
  Reflection reflection(int daysAgo, String note) {
    final DateTime date = today.subtract(Duration(days: daysAgo));
    return Reflection(
      date: dateKey(date),
      note: note,
      counted: true,
      updatedAt: DateTime.utc(2026, 12, 1),
    );
  }

  Milestone milestone(String title, int daysAhead) {
    return Milestone(
      id: title,
      title: title,
      date: today.add(Duration(days: daysAhead)),
      kind: MilestoneKind.place,
      createdAt: DateTime.utc(2026, 12, 1),
      updatedAt: DateTime.utc(2026, 12, 1),
    );
  }

  final Reflection recent = reflection(2, 'A walk after rain');
  final Reflection older = reflection(9, 'The quiet Sunday');
  return AppSnapshot(
    settings: Settings(
      birthdate: DateTime.utc(1990, 1, 1),
      horizonYears: 75,
      todayMarksMode: mode,
    ),
    reflections: <String, Reflection>{recent.date: recent, older.date: older},
    milestones: <Milestone>[
      milestone('Past move', -20),
      milestone('Japan, finally', 47),
      milestone('Mum turns seventy', 230),
    ],
  );
}

void main() {
  test('nearest shows the latest mark and the next milestone', () {
    final DateTime today = todayDate();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        initialSnapshotProvider.overrideWithValue(
          _snapshot(mode: TodayMarksMode.nearest, today: today),
        ),
      ],
    );
    addTearDown(container.dispose);

    final TodayMoments moments = container.read(todayMomentsProvider);
    expect(moments.behind?.title, 'A walk after rain');
    expect(moments.behind?.isMilestone, isFalse);
    expect(moments.ahead?.title, 'Japan, finally');
    expect(moments.ahead?.isMilestone, isTrue);
  });

  test(
    'random is stable for the day and still pairs a mark with a milestone',
    () {
      final DateTime today = todayDate();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          initialSnapshotProvider.overrideWithValue(
            _snapshot(mode: TodayMarksMode.random, today: today),
          ),
        ],
      );
      addTearDown(container.dispose);

      final TodayMoments first = container.read(todayMomentsProvider);
      final TodayMoments second = container.read(todayMomentsProvider);
      expect(first.behind?.title, second.behind?.title);
      expect(first.ahead?.title, second.ahead?.title);
      expect(first.behind?.isMilestone, isFalse);
      expect(first.ahead?.isMilestone, isTrue);
    },
  );
}
