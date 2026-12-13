import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:stillliving/core/models/app_snapshot.dart';
import 'package:stillliving/core/models/milestone.dart';
import 'package:stillliving/core/models/mood.dart';
import 'package:stillliving/core/models/reflection.dart';
import 'package:stillliving/core/models/settings.dart';
import 'package:stillliving/data/backup_codec.dart';

Milestone milestone({
  String id = 'm1',
  String title = 'A beginning',
  DateTime? date,
  DateTime? updatedAt,
  String note = '',
}) {
  final DateTime stamp = updatedAt ?? DateTime.utc(2026, 1, 1);
  return Milestone(
    id: id,
    title: title,
    date: date ?? DateTime.utc(2015, 5, 1),
    note: note,
    kind: MilestoneKind.chapter,
    createdAt: DateTime.utc(2025, 1, 1),
    updatedAt: stamp,
  );
}

Reflection reflection({
  String date = '2026-12-09',
  String note = 'A walk after rain.',
  Mood? mood = Mood.good,
  bool counted = true,
  DateTime? updatedAt,
}) {
  return Reflection(
    date: date,
    note: note,
    mood: mood,
    counted: counted,
    updatedAt: updatedAt ?? DateTime.utc(2026, 12, 9, 20),
  );
}

void main() {
  final AppSnapshot snapshot = AppSnapshot(
    settings: Settings(
      birthdate: DateTime.utc(1990, 4, 12),
      horizonYears: 82,
      weekStart: WeekStart.sunday,
      themeMode: ThemeMode.dark,
      reminderEnabled: true,
      reminderMinutes: 7 * 60 + 30,
      todayMarksMode: TodayMarksMode.nearest,
      lastBackupAt: DateTime.utc(2026, 12, 1, 9),
    ),
    reflections: <String, Reflection>{'2026-12-09': reflection()},
    milestones: <Milestone>[milestone()],
  );

  group('BackupCodec', () {
    test('round-trips every field', () {
      final String encoded = BackupCodec.encode(
        snapshot: snapshot,
        appVersion: '2.0.0+1',
        exportedAt: DateTime.utc(2026, 12, 9, 12),
      );
      final BackupPayload parsed = BackupCodec.parse(encoded);

      expect(parsed.appVersion, '2.0.0+1');
      expect(parsed.exportedAt, DateTime.utc(2026, 12, 9, 12));
      expect(parsed.schemaVersion, BackupCodec.schemaVersion);
      expect(parsed.snapshot.settings.toJson(), snapshot.settings.toJson());
      expect(parsed.snapshot.reflections.length, 1);
      expect(
        parsed.snapshot.reflections['2026-12-09']!.note,
        'A walk after rain.',
      );
      expect(parsed.snapshot.reflections['2026-12-09']!.mood, Mood.good);
      expect(parsed.snapshot.reflections['2026-12-09']!.counted, isTrue);
      expect(parsed.snapshot.milestones.single.title, 'A beginning');
      expect(parsed.reflectionCount, 1);
      expect(parsed.countedCount, 1);
      expect(parsed.milestoneCount, 1);
    });

    test('rejects a file that is not a Stillliving backup', () {
      expect(
        () => BackupCodec.parse('{"app":"other"}'),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('rejects a horizon below twenty years', () {
      final String encoded = BackupCodec.encode(
        snapshot: snapshot,
        appVersion: '2.0.0+1',
      ).replaceFirst('"horizonYears": 82', '"horizonYears": 19');
      expect(
        () => BackupCodec.parse(encoded),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('rejects a backup from a newer schema', () {
      final String encoded = BackupCodec.encode(
        snapshot: snapshot,
        appVersion: '2.0.0+1',
      ).replaceFirst('"schemaVersion": 1', '"schemaVersion": 2');
      expect(
        () => BackupCodec.parse(encoded),
        throwsA(
          isA<BackupFormatException>().having(
            (BackupFormatException error) => error.message,
            'message',
            contains('newer format'),
          ),
        ),
      );
    });

    test('rejects duplicate milestone ids', () {
      final AppSnapshot duplicate = AppSnapshot(
        settings: snapshot.settings,
        reflections: const <String, Reflection>{},
        milestones: <Milestone>[
          milestone(),
          milestone(title: 'Another'),
        ],
      );
      final String encoded = BackupCodec.encode(
        snapshot: duplicate,
        appVersion: '2.0.0+1',
      );
      expect(
        () => BackupCodec.parse(encoded),
        throwsA(isA<BackupFormatException>()),
      );
    });

    test('merges with latest-wins and keeps current settings', () {
      final AppSnapshot current = AppSnapshot(
        settings: snapshot.settings,
        reflections: <String, Reflection>{
          '2026-12-09': reflection(note: 'Newer local note'),
          '2026-12-08': reflection(
            date: '2026-12-08',
            note: 'Local only',
            updatedAt: DateTime.utc(2026, 12, 8),
          ),
        },
        milestones: <Milestone>[
          milestone(
            title: 'Local version',
            updatedAt: DateTime.utc(2026, 2, 1),
          ),
        ],
      );
      final AppSnapshot imported = AppSnapshot(
        settings: Settings(
          birthdate: DateTime.utc(1980, 1, 1),
          horizonYears: 60,
        ),
        reflections: <String, Reflection>{
          '2026-12-09': reflection(
            note: 'Older imported note',
            updatedAt: DateTime.utc(2026, 1, 1),
          ),
          '2026-12-07': reflection(
            date: '2026-12-07',
            note: 'Imported only',
            updatedAt: DateTime.utc(2026, 12, 7),
          ),
        },
        milestones: <Milestone>[
          milestone(
            title: 'Older version',
            updatedAt: DateTime.utc(2026, 1, 1),
          ),
          milestone(
            id: 'm2',
            title: 'Imported milestone',
            updatedAt: DateTime.utc(2026, 3, 1),
          ),
        ],
      );

      final AppSnapshot merged = BackupCodec.merge(
        current: current,
        imported: imported,
      );

      expect(merged.settings.birthdate, DateTime.utc(1990, 4, 12));
      expect(merged.reflections['2026-12-09']!.note, 'Newer local note');
      expect(merged.reflections['2026-12-08']!.note, 'Local only');
      expect(merged.reflections['2026-12-07']!.note, 'Imported only');
      expect(merged.milestones.length, 2);
      expect(
        merged.milestones
            .firstWhere((Milestone value) => value.id == 'm1')
            .title,
        'Local version',
      );
      expect(
        merged.milestones
            .firstWhere((Milestone value) => value.id == 'm2')
            .title,
        'Imported milestone',
      );
    });
  });
}
