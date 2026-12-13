import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillliving/app/app.dart';
import 'package:stillliving/core/date/dates.dart';
import 'package:stillliving/core/models/app_snapshot.dart';
import 'package:stillliving/core/models/milestone.dart';
import 'package:stillliving/core/models/reflection.dart';
import 'package:stillliving/core/models/settings.dart';
import 'package:stillliving/state/providers.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('onboarding introduces the app before asking for a birthdate', (
    WidgetTester tester,
  ) async {
    final FakeRepository repository = FakeRepository(AppSnapshot.initial());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialSnapshotProvider.overrideWithValue(repository.snapshot),
          appRepositoryProvider.overrideWithValue(repository),
          reminderServiceProvider.overrideWithValue(FakeReminderService()),
          homeWidgetServiceProvider.overrideWithValue(FakeHomeWidgetService()),
          appVersionProvider.overrideWithValue('2.0.0+1'),
        ],
        child: const StilllivingApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Still here.\nStill counting.'), findsOneWidget);
    expect(find.text('Begin'), findsOneWidget);

    await tester.ensureVisible(find.text('Begin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin'));
    await tester.pumpAndSettle();

    expect(find.text('When did you begin?'), findsOneWidget);
    expect(find.text('Enter Stillliving'), findsOneWidget);
  });

  testWidgets('the today screen leads with days remaining and can mark today', (
    WidgetTester tester,
  ) async {
    final AppSnapshot snapshot = AppSnapshot(
      settings: Settings(birthdate: DateTime.utc(1990, 1, 1), horizonYears: 75),
      reflections: const <String, Never>{},
      milestones: const <Never>[],
    );
    final FakeRepository repository = FakeRepository(snapshot);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialSnapshotProvider.overrideWithValue(repository.snapshot),
          appRepositoryProvider.overrideWithValue(repository),
          reminderServiceProvider.overrideWithValue(FakeReminderService()),
          homeWidgetServiceProvider.overrideWithValue(FakeHomeWidgetService()),
          appVersionProvider.overrideWithValue('2.0.0+1'),
        ],
        child: const StilllivingApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('DAYS REMAINING'), findsOneWidget);
    expect(find.text('Mark today'), findsOneWidget);

    final Offset weekTop = tester.getTopLeft(find.text('THIS WEEK'));
    final Offset reflectionTop = tester.getTopLeft(
      find.text("TODAY'S REFLECTION"),
    );
    expect(
      weekTop.dy,
      lessThan(reflectionTop.dy),
      reason:
          'On phones the week strip should follow the hero, not the footer.',
    );

    await tester.ensureVisible(find.text('Mark today'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark today'));
    await tester.pumpAndSettle();

    expect(find.text('Today counts.'), findsOneWidget);
    expect(find.text('Counted'), findsOneWidget);
    expect(repository.snapshot.countedDayCount, 1);
  });

  testWidgets('Today remembers the nearest mark and milestone', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final DateTime today = todayDate();
    final AppSnapshot snapshot = AppSnapshot(
      settings: Settings(
        birthdate: DateTime.utc(1990, 1, 1),
        horizonYears: 75,
        todayMarksMode: TodayMarksMode.nearest,
      ),
      reflections: <String, Reflection>{
        dateKey(today.subtract(const Duration(days: 2))): Reflection(
          date: dateKey(today.subtract(const Duration(days: 2))),
          note: 'A walk after rain',
          counted: true,
          updatedAt: DateTime.now().toUtc(),
        ),
      },
      milestones: <Milestone>[
        Milestone(
          id: 'ahead',
          title: 'Japan, finally',
          date: today.add(const Duration(days: 47)),
          kind: MilestoneKind.place,
          createdAt: DateTime.now().toUtc(),
          updatedAt: DateTime.now().toUtc(),
        ),
      ],
    );
    final FakeRepository repository = FakeRepository(snapshot);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialSnapshotProvider.overrideWithValue(repository.snapshot),
          appRepositoryProvider.overrideWithValue(repository),
          reminderServiceProvider.overrideWithValue(FakeReminderService()),
          homeWidgetServiceProvider.overrideWithValue(FakeHomeWidgetService()),
          appVersionProvider.overrideWithValue('2.0.0+1'),
        ],
        child: const StilllivingApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('REMEMBERED'), findsOneWidget);
    expect(find.text('A walk after rain'), findsOneWidget);
    expect(find.text('Japan, finally'), findsOneWidget);
    expect(find.text('2 days ago'), findsOneWidget);
    expect(find.text('in 47 days'), findsOneWidget);
  });

  testWidgets('Today hides the remembered card when nothing is remembered', (
    WidgetTester tester,
  ) async {
    final AppSnapshot snapshot = AppSnapshot(
      settings: Settings(birthdate: DateTime.utc(1990, 1, 1), horizonYears: 75),
      reflections: const <String, Never>{},
      milestones: const <Never>[],
    );
    final FakeRepository repository = FakeRepository(snapshot);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialSnapshotProvider.overrideWithValue(repository.snapshot),
          appRepositoryProvider.overrideWithValue(repository),
          reminderServiceProvider.overrideWithValue(FakeReminderService()),
          homeWidgetServiceProvider.overrideWithValue(FakeHomeWidgetService()),
          appVersionProvider.overrideWithValue('2.0.0+1'),
        ],
        child: const StilllivingApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('REMEMBERED'), findsNothing);
  });

  testWidgets('Settings warns when the horizon is behind the user', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final AppSnapshot snapshot = AppSnapshot(
      settings: Settings(birthdate: DateTime.utc(1990, 1, 1), horizonYears: 30),
      reflections: const <String, Never>{},
      milestones: const <Never>[],
    );
    final FakeRepository repository = FakeRepository(snapshot);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialSnapshotProvider.overrideWithValue(repository.snapshot),
          appRepositoryProvider.overrideWithValue(repository),
          reminderServiceProvider.overrideWithValue(FakeReminderService()),
          homeWidgetServiceProvider.overrideWithValue(FakeHomeWidgetService()),
          appVersionProvider.overrideWithValue('2.0.0+1'),
        ],
        child: const StilllivingApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('You have already reached this horizon.'),
      findsOneWidget,
    );
  });
}
