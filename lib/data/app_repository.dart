import '../core/models/app_snapshot.dart';
import '../core/models/milestone.dart';
import '../core/models/reflection.dart';
import '../core/models/settings.dart';

/// Persistence contract. Implementations are deliberately small so the
/// in-memory version used by tests and the demo behaves identically.
abstract interface class AppRepository {
  Future<AppSnapshot> load();

  Future<void> saveSettings(Settings settings);

  Future<void> saveReflection(Reflection reflection);

  Future<void> deleteReflection(String date);

  Future<void> saveMilestone(Milestone milestone);

  Future<void> deleteMilestone(String id);

  Future<void> replaceAll(AppSnapshot snapshot);

  Future<void> reset();

  Future<void> close();
}
