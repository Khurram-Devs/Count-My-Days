import 'dart:async';

import 'package:stillliving/core/models/app_snapshot.dart';
import 'package:stillliving/core/models/milestone.dart';
import 'package:stillliving/core/models/reflection.dart';
import 'package:stillliving/core/models/settings.dart';
import 'package:stillliving/data/app_repository.dart';
import 'package:stillliving/services/home_widget/home_widget_service_base.dart';
import 'package:stillliving/services/reminders/reminder_service_base.dart';

class FakeRepository implements AppRepository {
  FakeRepository(this.snapshot);

  AppSnapshot snapshot;

  @override
  Future<AppSnapshot> load() async => snapshot;

  @override
  Future<void> saveSettings(Settings settings) async {
    snapshot = snapshot.copyWith(settings: settings);
  }

  @override
  Future<void> saveReflection(Reflection reflection) async {
    final Map<String, Reflection> next = Map<String, Reflection>.of(
      snapshot.reflections,
    )..[reflection.date] = reflection;
    snapshot = snapshot.copyWith(reflections: next);
  }

  @override
  Future<void> deleteReflection(String date) async {
    final Map<String, Reflection> next = Map<String, Reflection>.of(
      snapshot.reflections,
    )..remove(date);
    snapshot = snapshot.copyWith(reflections: next);
  }

  @override
  Future<void> saveMilestone(Milestone milestone) async {
    final List<Milestone> next =
        snapshot.milestones
            .where((Milestone value) => value.id != milestone.id)
            .toList(growable: true)
          ..add(milestone);
    snapshot = snapshot.copyWith(milestones: next);
  }

  @override
  Future<void> deleteMilestone(String id) async {
    snapshot = snapshot.copyWith(
      milestones: snapshot.milestones
          .where((Milestone value) => value.id != id)
          .toList(growable: false),
    );
  }

  @override
  Future<void> replaceAll(AppSnapshot next) async {
    snapshot = next;
  }

  @override
  Future<void> reset() async {
    snapshot = AppSnapshot.initial();
  }

  @override
  Future<void> close() async {}
}

class FakeReminderService implements ReminderService {
  FakeReminderService({this.supports = true, this.ready = true});

  final bool supports;
  final bool ready;
  final StreamController<void> _taps = StreamController<void>.broadcast();

  int? scheduledMinutes;
  bool cancelled = false;

  @override
  bool get supportsScheduledNotifications => supports;

  @override
  bool get isReady => ready;

  @override
  Stream<void> get taps => _taps.stream;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleDaily(int minutesAfterMidnight) async {
    scheduledMinutes = minutesAfterMidnight;
  }

  @override
  Future<void> cancelDaily() async {
    cancelled = true;
    scheduledMinutes = null;
  }
}

class FakeHomeWidgetService implements HomeWidgetService {
  bool? lastEnabled;
  int? lastDaysRemaining;

  @override
  bool get supported => true;

  @override
  Future<void> update({
    required int daysRemaining,
    required int percentLived,
    required int horizonYears,
    required String birthdate,
  }) async {
    lastEnabled = true;
    lastDaysRemaining = daysRemaining;
  }

  @override
  Future<void> clear() async {
    lastEnabled = false;
  }
}
