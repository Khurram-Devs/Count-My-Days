import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stillliving/app/app.dart';
import 'package:stillliving/core/models/app_snapshot.dart';
import 'package:stillliving/core/models/settings.dart';
import 'package:stillliving/features/life/life_grid.dart';
import 'package:stillliving/state/providers.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('the week grid lays out the full horizon', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final AppSnapshot snapshot = AppSnapshot(
      settings: Settings(
        birthdate: DateTime.utc(1992, 3, 14),
        horizonYears: 75,
      ),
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

    final Finder grid = find.byWidgetPredicate(
      (Widget widget) =>
          widget is CustomPaint && widget.painter is LifeGridPainter,
    );
    expect(grid, findsOneWidget);

    final Size size = tester.getSize(grid);
    expect(size.width, greaterThan(600));
    expect(size.height, greaterThan(1000));
  });
}
