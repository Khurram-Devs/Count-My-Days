import '../date/dates.dart';
import 'milestone.dart';
import 'reflection.dart';
import 'settings.dart';

/// The complete, in-memory state of the app.
class AppSnapshot {
  AppSnapshot({
    required this.settings,
    required Map<String, Reflection> reflections,
    required List<Milestone> milestones,
  }) : reflections = Map<String, Reflection>.unmodifiable(reflections),
       milestones = List<Milestone>.unmodifiable(
         List<Milestone>.of(milestones)..sort(_compareMilestones),
       );

  factory AppSnapshot.initial() => AppSnapshot(
    settings: Settings.defaults,
    reflections: const <String, Reflection>{},
    milestones: const <Milestone>[],
  );

  final Settings settings;
  final Map<String, Reflection> reflections;
  final List<Milestone> milestones;

  Reflection? reflectionOn(DateTime date) => reflections[dateKey(date)];

  int get countedDayCount =>
      reflections.values.where((Reflection value) => value.counted).length;

  AppSnapshot copyWith({
    Settings? settings,
    Map<String, Reflection>? reflections,
    List<Milestone>? milestones,
  }) {
    return AppSnapshot(
      settings: settings ?? this.settings,
      reflections: reflections ?? this.reflections,
      milestones: milestones ?? this.milestones,
    );
  }

  static int _compareMilestones(Milestone a, Milestone b) {
    final int byDate = a.date.compareTo(b.date);
    if (byDate != 0) {
      return byDate;
    }
    return a.createdAt.compareTo(b.createdAt);
  }
}
