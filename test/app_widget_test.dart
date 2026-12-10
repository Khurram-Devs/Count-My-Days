import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stillliving/app/app.dart';
import 'package:stillliving/core/models/app_snapshot.dart';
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
}
