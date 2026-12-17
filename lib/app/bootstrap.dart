import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/date/dates.dart';
import '../core/date/life_math.dart';
import '../core/models/app_snapshot.dart';
import '../data/app_database.dart';
import '../data/app_repository.dart';
import '../data/sembast_app_repository.dart';
import '../services/home_widget/home_widget_service.dart';
import '../services/reminders/reminder_service.dart';

class BootstrapResult {
  const BootstrapResult({
    required this.database,
    required this.repository,
    required this.snapshot,
    required this.reminders,
    required this.homeWidget,
    required this.appVersion,
  });

  final AppDatabase database;
  final AppRepository repository;
  final AppSnapshot snapshot;
  final ReminderService reminders;
  final HomeWidgetService homeWidget;
  final String appVersion;

  void dispose() {
    unawaited(database.close());
  }
}

Future<BootstrapResult> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final AppDatabase database = await AppDatabase.open();
  final SembastAppRepository repository = SembastAppRepository(database);
  final AppSnapshot snapshot = await repository.load();

  final ReminderService reminders = createReminderService();
  await reminders.initialize();

  final HomeWidgetService homeWidget = createHomeWidgetService();

  String appVersion = '2.0.1+2';
  try {
    final PackageInfo info = await PackageInfo.fromPlatform();
    appVersion = '${info.version}+${info.buildNumber}';
  } on Object {
    // The version is cosmetic; a missing platform channel is not fatal.
  }

  final DateTime? birthdate = snapshot.settings.birthdate;
  if (birthdate != null) {
    try {
      final LifeStats stats = LifeMath.compute(
        birthdate: birthdate,
        horizonYears: snapshot.settings.horizonYears,
        today: todayDate(),
      );
      await homeWidget.update(
        daysRemaining: stats.daysRemaining,
        percentLived: stats.percentLived.round(),
        horizonYears: snapshot.settings.horizonYears,
        birthdate: dateKey(birthdate),
      );
    } on Object {
      // Widgets are optional; startup continues.
    }
  }

  if (snapshot.settings.reminderEnabled &&
      reminders.isReady &&
      reminders.supportsScheduledNotifications) {
    try {
      await reminders.scheduleDaily(snapshot.settings.reminderMinutes);
    } on Object {
      // Startup must continue even if the OS refuses to schedule.
    }
  }

  return BootstrapResult(
    database: database,
    repository: repository,
    snapshot: snapshot,
    reminders: reminders,
    homeWidget: homeWidget,
    appVersion: appVersion,
  );
}
