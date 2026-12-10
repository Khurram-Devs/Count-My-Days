import '../core/models/app_snapshot.dart';
import '../core/models/milestone.dart';
import '../core/models/reflection.dart';
import '../core/models/settings.dart';
import 'app_repository.dart';

/// An in-memory repository for tests, screenshots and the demo entrypoint.
class MemoryAppRepository implements AppRepository {
  MemoryAppRepository([AppSnapshot? snapshot])
    : _snapshot = snapshot ?? AppSnapshot.initial();

  AppSnapshot _snapshot;

  AppSnapshot get snapshot => _snapshot;

  @override
  Future<AppSnapshot> load() async => _snapshot;

  @override
  Future<void> saveSettings(Settings settings) async {
    _snapshot = _snapshot.copyWith(settings: settings);
  }

  @override
  Future<void> saveReflection(Reflection reflection) async {
    final Map<String, Reflection> next = Map<String, Reflection>.of(
      _snapshot.reflections,
    );
    if (reflection.isEmpty) {
      next.remove(reflection.date);
    } else {
      next[reflection.date] = reflection;
    }
    _snapshot = _snapshot.copyWith(reflections: next);
  }

  @override
  Future<void> deleteReflection(String date) async {
    final Map<String, Reflection> next = Map<String, Reflection>.of(
      _snapshot.reflections,
    )..remove(date);
    _snapshot = _snapshot.copyWith(reflections: next);
  }

  @override
  Future<void> saveMilestone(Milestone milestone) async {
    final Map<String, Milestone> next = <String, Milestone>{
      for (final Milestone value in _snapshot.milestones) value.id: value,
    }..[milestone.id] = milestone;
    _snapshot = _snapshot.copyWith(
      milestones: next.values.toList(growable: false),
    );
  }

  @override
  Future<void> deleteMilestone(String id) async {
    _snapshot = _snapshot.copyWith(
      milestones: _snapshot.milestones
          .where((Milestone value) => value.id != id)
          .toList(growable: false),
    );
  }

  @override
  Future<void> replaceAll(AppSnapshot snapshot) async {
    _snapshot = snapshot;
  }

  @override
  Future<void> reset() async {
    _snapshot = AppSnapshot.initial();
  }

  @override
  Future<void> close() async {}
}
