import 'package:material_ui/material_ui.dart';

import '../date/dates.dart';

enum WeekStart {
  monday('Monday'),
  sunday('Sunday');

  const WeekStart(this.label);

  final String label;
}

/// How Today chooses the marks and milestones it shows.
enum TodayMarksMode {
  nearest('Nearest'),
  random('Random');

  const TodayMarksMode(this.label);

  final String label;
}

/// Everything the user can configure. [birthdate] being null means onboarding
/// has not been completed.
class Settings {
  const Settings({
    this.birthdate,
    this.horizonYears = defaultHorizonYears,
    this.weekStart = WeekStart.monday,
    this.themeMode = ThemeMode.system,
    this.reminderEnabled = false,
    this.reminderMinutes = defaultReminderMinutes,
    this.todayMarksMode = TodayMarksMode.random,
    this.lastBackupAt,
  });

  static const int defaultHorizonYears = 75;
  static const int minHorizonYears = 20;
  static const int maxHorizonYears = 150;
  static const int defaultReminderMinutes = 20 * 60;

  static const Settings defaults = Settings();

  final DateTime? birthdate;
  final int horizonYears;
  final WeekStart weekStart;
  final ThemeMode themeMode;
  final bool reminderEnabled;

  /// Minutes after local midnight, from 0 to 1439.
  final int reminderMinutes;
  final TodayMarksMode todayMarksMode;
  final DateTime? lastBackupAt;

  bool get onboardingComplete => birthdate != null;

  bool get mondayFirst => weekStart == WeekStart.monday;

  Settings copyWith({
    DateTime? birthdate,
    int? horizonYears,
    WeekStart? weekStart,
    ThemeMode? themeMode,
    bool? reminderEnabled,
    int? reminderMinutes,
    TodayMarksMode? todayMarksMode,
    DateTime? lastBackupAt,
  }) {
    return Settings(
      birthdate: birthdate ?? this.birthdate,
      horizonYears: horizonYears ?? this.horizonYears,
      weekStart: weekStart ?? this.weekStart,
      themeMode: themeMode ?? this.themeMode,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      todayMarksMode: todayMarksMode ?? this.todayMarksMode,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'birthdate': birthdate == null ? null : dateKey(birthdate!),
    'horizonYears': horizonYears,
    'weekStart': weekStart.name,
    'themeMode': themeMode.name,
    'reminderEnabled': reminderEnabled,
    'reminderMinutes': reminderMinutes,
    'todayMarksMode': todayMarksMode.name,
    'lastBackupAt': lastBackupAt?.toUtc().toIso8601String(),
  };

  factory Settings.fromJson(Map<String, Object?> json) {
    final Object? rawBirthdate = json['birthdate'];
    DateTime? birthdate;
    if (rawBirthdate != null) {
      if (rawBirthdate is! String) {
        throw const FormatException('Settings birthdate must be a string.');
      }
      birthdate = parseDateKey(rawBirthdate);
    }
    final Object? rawHorizon = json['horizonYears'];
    final int horizon = rawHorizon is int ? rawHorizon : defaultHorizonYears;
    if (horizon < minHorizonYears || horizon > maxHorizonYears) {
      throw const FormatException('Horizon must be between 20 and 150 years.');
    }
    final Object? rawReminder = json['reminderMinutes'];
    final int reminder = rawReminder is int
        ? rawReminder
        : defaultReminderMinutes;
    if (reminder < 0 || reminder > 1439) {
      throw const FormatException('Reminder time is invalid.');
    }
    final Object? rawBackup = json['lastBackupAt'];
    DateTime? lastBackup;
    if (rawBackup is String) {
      lastBackup = DateTime.tryParse(rawBackup)?.toUtc();
    }
    return Settings(
      birthdate: birthdate,
      horizonYears: horizon,
      weekStart: _weekStartFromName(json['weekStart']),
      themeMode: _themeModeFromName(json['themeMode']),
      reminderEnabled: json['reminderEnabled'] == true,
      reminderMinutes: reminder,
      todayMarksMode: _todayMarksModeFromName(json['todayMarksMode']),
      lastBackupAt: lastBackup,
    );
  }

  static WeekStart _weekStartFromName(Object? name) {
    for (final WeekStart start in WeekStart.values) {
      if (start.name == name) {
        return start;
      }
    }
    return WeekStart.monday;
  }

  static TodayMarksMode _todayMarksModeFromName(Object? name) {
    for (final TodayMarksMode mode in TodayMarksMode.values) {
      if (mode.name == name) {
        return mode;
      }
    }
    return TodayMarksMode.random;
  }

  static ThemeMode _themeModeFromName(Object? name) {
    for (final ThemeMode mode in ThemeMode.values) {
      if (mode.name == name) {
        return mode;
      }
    }
    return ThemeMode.system;
  }
}
