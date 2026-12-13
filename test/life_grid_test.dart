import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillliving/app/app.dart';
import 'package:stillliving/core/models/app_snapshot.dart';
import 'package:stillliving/core/models/settings.dart';
import 'package:stillliving/features/life/life_grid.dart';
import 'package:stillliving/state/providers.dart';

import 'support/fakes.dart';

Future<void> _pumpLife(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(1440, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final AppSnapshot snapshot = AppSnapshot(
    settings: Settings(birthdate: DateTime.utc(1992, 3, 14), horizonYears: 75),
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

  await tester.tap(find.text('Life'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the day grid fits the viewport and covers every day', (
    WidgetTester tester,
  ) async {
    await _pumpLife(tester);

    final Finder grid = find.byWidgetPredicate(
      (Widget widget) =>
          widget is CustomPaint && widget.painter is DayGridPainter,
    );
    expect(grid, findsOneWidget);

    final DayGridPainter painter =
        tester.widget<CustomPaint>(grid).painter! as DayGridPainter;
    final Size size = tester.getSize(grid);
    expect(size.width, greaterThan(300));
    expect(size.height, lessThan(700));
    expect(painter.totalDays, greaterThan(20000));
    expect(
      painter.geometry.columns * painter.geometry.rows,
      greaterThanOrEqualTo(painter.totalDays),
    );
  });

  testWidgets('the week grid uses the width and scrolls internally', (
    WidgetTester tester,
  ) async {
    await _pumpLife(tester);

    await tester.tap(find.text('Weeks'));
    await tester.pumpAndSettle();

    final Finder grid = find.byWidgetPredicate(
      (Widget widget) =>
          widget is CustomPaint && widget.painter is LifeGridPainter,
    );
    expect(grid, findsOneWidget);
    final Size size = tester.getSize(grid);
    expect(size.width, greaterThan(900));
    expect(size.height, greaterThan(700));
    expect(
      find.ancestor(of: grid, matching: find.byType(SingleChildScrollView)),
      findsOneWidget,
    );
  });

  testWidgets('the month view covers the whole life year', (
    WidgetTester tester,
  ) async {
    await _pumpLife(tester);

    await tester.tap(find.text('Months'));
    await tester.pumpAndSettle();

    expect(find.text('Mar 2026'), findsOneWidget);
    expect(find.text('Mar 2027'), findsOneWidget);
  });
}
