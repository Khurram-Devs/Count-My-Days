import 'package:sembast/sembast.dart';

import '../core/models/app_snapshot.dart';
import '../core/models/milestone.dart';
import '../core/models/reflection.dart';
import '../core/models/settings.dart';
import 'app_database.dart';
import 'app_repository.dart';

class SembastAppRepository implements AppRepository {
  SembastAppRepository(this._database);

  final AppDatabase _database;

  final _settingsStore = stringMapStoreFactory.store('settings');
  final _reflectionsStore = stringMapStoreFactory.store('reflections');
  final _milestonesStore = stringMapStoreFactory.store('milestones');

  Database get _db => _database.database;

  @override
  Future<AppSnapshot> load() async {
    Settings settings = Settings.defaults;
    try {
      final Map<String, Object?>? record = await _settingsStore
          .record('app')
          .get(_db);
      if (record != null) {
        settings = Settings.fromJson(record);
      }
    } on FormatException {
      // A corrupted settings record should not prevent the app opening.
      settings = Settings.defaults;
    }

    final Map<String, Reflection> reflections = <String, Reflection>{};
    for (final RecordSnapshot<String, Map<String, Object?>> record
        in await _reflectionsStore.find(_db)) {
      try {
        final Reflection reflection = Reflection.fromJson(record.value);
        reflections[reflection.date] = reflection;
      } on FormatException {
        continue;
      }
    }

    final List<Milestone> milestones = <Milestone>[];
    for (final RecordSnapshot<String, Map<String, Object?>> record
        in await _milestonesStore.find(_db)) {
      try {
        milestones.add(Milestone.fromJson(record.value));
      } on FormatException {
        continue;
      }
    }

    return AppSnapshot(
      settings: settings,
      reflections: reflections,
      milestones: milestones,
    );
  }

  @override
  Future<void> saveSettings(Settings settings) =>
      _settingsStore.record('app').put(_db, settings.toJson());

  @override
  Future<void> saveReflection(Reflection reflection) {
    if (reflection.isEmpty) {
      return deleteReflection(reflection.date);
    }
    return _reflectionsStore
        .record(reflection.date)
        .put(_db, reflection.toJson());
  }

  @override
  Future<void> deleteReflection(String date) =>
      _reflectionsStore.record(date).delete(_db);

  @override
  Future<void> saveMilestone(Milestone milestone) =>
      _milestonesStore.record(milestone.id).put(_db, milestone.toJson());

  @override
  Future<void> deleteMilestone(String id) =>
      _milestonesStore.record(id).delete(_db);

  @override
  Future<void> replaceAll(AppSnapshot snapshot) async {
    await _db.transaction((Transaction transaction) async {
      await _settingsStore
          .record('app')
          .put(transaction, snapshot.settings.toJson());
      await _reflectionsStore.delete(transaction);
      for (final Reflection reflection in snapshot.reflections.values) {
        if (!reflection.isEmpty) {
          await _reflectionsStore
              .record(reflection.date)
              .put(transaction, reflection.toJson());
        }
      }
      await _milestonesStore.delete(transaction);
      for (final Milestone milestone in snapshot.milestones) {
        await _milestonesStore
            .record(milestone.id)
            .put(transaction, milestone.toJson());
      }
    });
  }

  @override
  Future<void> reset() => replaceAll(AppSnapshot.initial());

  @override
  Future<void> close() => _database.close();
}
