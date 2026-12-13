import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/date/dates.dart';
import '../core/date/life_math.dart';
import '../core/models/app_snapshot.dart';
import '../core/models/milestone.dart';
import '../core/models/reflection.dart';
import '../core/models/settings.dart';
import '../data/app_repository.dart';
import '../data/backup_codec.dart';
import '../data/backup_file_service.dart';
import '../services/home_widget/home_widget_service_base.dart';
import '../services/home_widget/home_widget_service_stub.dart';
import '../services/reminders/reminder_service_base.dart';
import '../services/reminders/reminder_service_stub.dart';
import 'today_controller.dart';

export 'today_controller.dart';

/// Injected in `main` before the app starts.
final Provider<AppSnapshot> initialSnapshotProvider = Provider<AppSnapshot>(
  (Ref ref) => throw StateError('initialSnapshotProvider was not overridden.'),
);

final Provider<AppRepository> appRepositoryProvider = Provider<AppRepository>(
  (Ref ref) => throw StateError('appRepositoryProvider was not overridden.'),
);

final Provider<ReminderService> reminderServiceProvider =
    Provider<ReminderService>((Ref ref) => const InAppReminderService());

final Provider<HomeWidgetService> homeWidgetServiceProvider =
    Provider<HomeWidgetService>((Ref ref) => const NoopHomeWidgetService());

final Provider<String> appVersionProvider = Provider<String>(
  (Ref ref) => '2.0.0',
);

final Provider<BackupFileService> backupFileServiceProvider =
    Provider<BackupFileService>((Ref ref) => const BackupFileService());

final NotifierProvider<AppDataController, AppSnapshot> appDataProvider =
    NotifierProvider<AppDataController, AppSnapshot>(AppDataController.new);

final Provider<Settings> settingsProvider = Provider<Settings>(
  (Ref ref) => ref.watch(appDataProvider).settings,
);

final Provider<Map<String, Reflection>> reflectionsProvider =
    Provider<Map<String, Reflection>>(
      (Ref ref) => ref.watch(appDataProvider).reflections,
    );

final Provider<List<Milestone>> milestonesProvider = Provider<List<Milestone>>(
  (Ref ref) => ref.watch(appDataProvider).milestones,
);

final Provider<LifeStats?> lifeStatsProvider = Provider<LifeStats?>((Ref ref) {
  final Settings settings = ref.watch(settingsProvider);
  final DateTime? birthdate = settings.birthdate;
  if (birthdate == null) {
    return null;
  }
  return LifeMath.compute(
    birthdate: birthdate,
    horizonYears: settings.horizonYears,
    today: ref.watch(todayProvider),
  );
});

/// One remembered moment on Today: either a marked day or a milestone.
class RememberedMoment {
  const RememberedMoment({
    required this.date,
    required this.title,
    required this.isMilestone,
    required this.detail,
    this.milestone,
    this.reflection,
  });

  final DateTime date;
  final String title;
  final bool isMilestone;
  final String detail;
  final Milestone? milestone;
  final Reflection? reflection;
}

/// The pair of moments Today remembers. Either side may be absent.
class TodayMoments {
  const TodayMoments({this.behind, this.ahead});

  final RememberedMoment? behind;
  final RememberedMoment? ahead;

  bool get isEmpty => behind == null && ahead == null;
}

/// The nearest or a stable random mark behind, and the nearest or a stable
/// random milestone ahead. Random choices change once a day, not on rebuild.
final Provider<TodayMoments> todayMomentsProvider = Provider<TodayMoments>((
  Ref ref,
) {
  final DateTime today = ref.watch(todayProvider);
  final TodayMarksMode mode = ref.watch(settingsProvider).todayMarksMode;
  final Map<String, Reflection> reflections = ref.watch(reflectionsProvider);
  final List<Milestone> milestones = ref.watch(milestonesProvider);

  final List<RememberedMoment> marksBehind = <RememberedMoment>[
    for (final Reflection reflection in reflections.values)
      if (parseDateKey(reflection.date).isBefore(today) &&
          (reflection.counted ||
              reflection.note.trim().isNotEmpty ||
              reflection.mood != null))
        RememberedMoment(
          date: parseDateKey(reflection.date),
          title: reflection.note.trim().isNotEmpty
              ? reflection.note.trim()
              : reflection.counted
              ? 'A day marked'
              : 'A day felt',
          isMilestone: false,
          detail: reflection.counted ? 'Counted' : 'A note',
          reflection: reflection,
        ),
  ]..sort((RememberedMoment a, RememberedMoment b) => b.date.compareTo(a.date));

  final List<RememberedMoment> milestonesBehind = <RememberedMoment>[
    for (final Milestone milestone in milestones)
      if (milestone.date.isBefore(today))
        RememberedMoment(
          date: milestone.date,
          title: milestone.title,
          isMilestone: true,
          detail: milestone.kind.label,
          milestone: milestone,
        ),
  ]..sort((RememberedMoment a, RememberedMoment b) => b.date.compareTo(a.date));

  // Prefer a marked day behind. Past milestones are the fallback when no day
  // has been marked yet.
  final List<RememberedMoment> behind = marksBehind.isNotEmpty
      ? marksBehind
      : milestonesBehind;

  final List<RememberedMoment> ahead = <RememberedMoment>[
    for (final Milestone milestone in milestones)
      if (!milestone.date.isBefore(today))
        RememberedMoment(
          date: milestone.date,
          title: milestone.title,
          isMilestone: true,
          detail: milestone.kind.label,
          milestone: milestone,
        ),
  ]..sort((RememberedMoment a, RememberedMoment b) => a.date.compareTo(b.date));

  final int seed = today.year * 10000 + today.month * 100 + today.day;
  RememberedMoment? pick(List<RememberedMoment> items, int slot) {
    if (items.isEmpty) {
      return null;
    }
    if (mode == TodayMarksMode.nearest) {
      return items.first;
    }
    return items[Random(seed + slot).nextInt(items.length)];
  }

  return TodayMoments(behind: pick(behind, 1), ahead: pick(ahead, 2));
});

class AppDataController extends Notifier<AppSnapshot> {
  @override
  AppSnapshot build() => ref.watch(initialSnapshotProvider);

  AppRepository get _repository => ref.read(appRepositoryProvider);

  Future<void> completeOnboarding({
    required DateTime birthdate,
    required int horizonYears,
  }) {
    return updateSettings(
      state.settings.copyWith(
        birthdate: dateOnly(birthdate),
        horizonYears: horizonYears,
      ),
    );
  }

  Future<void> updateSettings(Settings next) async {
    final AppSnapshot previous = state;
    final bool reminderChanged =
        previous.settings.reminderEnabled != next.reminderEnabled ||
        previous.settings.reminderMinutes != next.reminderMinutes;
    state = state.copyWith(settings: next);
    try {
      await _repository.saveSettings(next);
    } on Object {
      state = previous;
      rethrow;
    }
    await _syncWidget();
    if (reminderChanged) {
      await _syncReminder(swallowErrors: true);
    }
  }

  Future<void> saveReflection(Reflection reflection) async {
    final AppSnapshot previous = state;
    final Map<String, Reflection> next = Map<String, Reflection>.of(
      state.reflections,
    );
    if (reflection.isEmpty) {
      next.remove(reflection.date);
    } else {
      next[reflection.date] = reflection;
    }
    state = state.copyWith(reflections: next);
    try {
      if (reflection.isEmpty) {
        await _repository.deleteReflection(reflection.date);
      } else {
        await _repository.saveReflection(reflection);
      }
    } on Object {
      state = previous;
      rethrow;
    }
    await _syncWidget();
  }

  Future<void> deleteReflection(String date) async {
    final AppSnapshot previous = state;
    final Map<String, Reflection> next = Map<String, Reflection>.of(
      state.reflections,
    )..remove(date);
    state = state.copyWith(reflections: next);
    try {
      await _repository.deleteReflection(date);
    } on Object {
      state = previous;
      rethrow;
    }
    await _syncWidget();
  }

  Future<void> saveMilestone(Milestone milestone) async {
    final AppSnapshot previous = state;
    final List<Milestone> next =
        state.milestones
            .where((Milestone value) => value.id != milestone.id)
            .toList(growable: true)
          ..add(milestone);
    state = state.copyWith(milestones: next);
    try {
      await _repository.saveMilestone(milestone);
    } on Object {
      state = previous;
      rethrow;
    }
  }

  Future<void> deleteMilestone(String id) async {
    final AppSnapshot previous = state;
    final List<Milestone> next = state.milestones
        .where((Milestone value) => value.id != id)
        .toList(growable: false);
    state = state.copyWith(milestones: next);
    try {
      await _repository.deleteMilestone(id);
    } on Object {
      state = previous;
      rethrow;
    }
  }

  Future<void> replaceAll(AppSnapshot snapshot) async {
    final AppSnapshot previous = state;
    state = snapshot;
    try {
      await _repository.replaceAll(snapshot);
    } on Object {
      state = previous;
      rethrow;
    }
    await _syncWidget();
    await _syncReminder(swallowErrors: true);
  }

  Future<void> applyImport(
    AppSnapshot imported, {
    required bool replace,
  }) async {
    if (replace) {
      await replaceAll(imported);
      return;
    }
    await replaceAll(BackupCodec.merge(current: state, imported: imported));
  }

  Future<void> resetEverything() async {
    final AppSnapshot previous = state;
    state = AppSnapshot.initial();
    try {
      await _repository.reset();
    } on Object {
      state = previous;
      rethrow;
    }
    try {
      await ref.read(reminderServiceProvider).cancelDaily();
    } on Object {
      // Reset must not fail because a notification could not be cancelled.
    }
    try {
      await ref.read(homeWidgetServiceProvider).clear();
    } on Object {
      // The data is already gone; a stale widget is not worth failing over.
    }
  }

  /// Reschedules the daily prompt, surfacing scheduling errors to Settings.
  Future<void> rescheduleReminder() async {
    final Settings settings = state.settings;
    final ReminderService service = ref.read(reminderServiceProvider);
    if (!settings.reminderEnabled ||
        !service.supportsScheduledNotifications ||
        !service.isReady) {
      return;
    }
    await service.scheduleDaily(settings.reminderMinutes);
  }

  /// Called when the app resumes: keep the widget and notification schedule
  /// honest without blocking the UI.
  Future<void> syncForResume() async {
    await _syncWidget();
    await _syncReminder(swallowErrors: true);
  }

  Future<Uri?> exportBackup() async {
    final Uri? uri = await ref
        .read(backupFileServiceProvider)
        .export(snapshot: state, appVersion: ref.read(appVersionProvider));
    if (uri != null) {
      final Settings updated = state.settings.copyWith(
        lastBackupAt: DateTime.now().toUtc(),
      );
      await updateSettings(updated);
    }
    return uri;
  }

  Future<BackupPayload?> pickBackup() {
    return ref.read(backupFileServiceProvider).import();
  }

  Future<void> _syncReminder({required bool swallowErrors}) async {
    final Settings settings = state.settings;
    final ReminderService service = ref.read(reminderServiceProvider);
    try {
      if (!settings.reminderEnabled) {
        await service.cancelDaily();
        return;
      }
      if (service.supportsScheduledNotifications && service.isReady) {
        await service.scheduleDaily(settings.reminderMinutes);
      }
    } on Object {
      if (!swallowErrors) {
        rethrow;
      }
    }
  }

  Future<void> _syncWidget() async {
    final Settings settings = state.settings;
    final DateTime? birthdate = settings.birthdate;
    if (birthdate == null) {
      return;
    }
    final LifeStats stats = LifeMath.compute(
      birthdate: birthdate,
      horizonYears: settings.horizonYears,
      today: todayDate(),
    );
    try {
      await ref
          .read(homeWidgetServiceProvider)
          .update(
            daysRemaining: stats.daysRemaining,
            percentLived: stats.percentLived.round(),
            horizonYears: settings.horizonYears,
            birthdate: dateKey(birthdate),
          );
    } on Object {
      // The widget is a bonus surface; never fail a data write over it.
    }
  }
}
