import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_service_base.dart';

const String _appUserModelId = 'io.github.khurramdevs.stillliving';
const String _windowsGuid = 'f3f7b8c2-6e1a-4b6f-9d3e-2a5c8b7d1e40';
const int _primaryNotificationId = 4100;
const int _windowsWindowDays = 30;

const List<String> _messages = <String>[
  'Still here. Still counting.',
  'A minute for today?',
  'What made today count?',
  'One line is enough.',
];

ReminderService createReminderService() => NativeReminderService();

class NativeReminderService implements ReminderService {
  NativeReminderService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<void> _taps = StreamController<void>.broadcast();
  bool _ready = false;
  bool _initialized = false;

  @override
  bool get supportsScheduledNotifications {
    if (kIsWeb) {
      return false;
    }
    return Platform.isAndroid ||
        Platform.isIOS ||
        Platform.isMacOS ||
        Platform.isWindows ||
        Platform.isLinux;
  }

  @override
  bool get isReady => _ready;

  @override
  Stream<void> get taps => _taps.stream;

  @override
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }
    _initialized = true;
    if (!supportsScheduledNotifications) {
      return;
    }
    try {
      tz_data.initializeTimeZones();
      try {
        final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } on Object {
        // Keep the timezone package's default location; scheduling still
        // works, but the local clock fallback is UTC. Most platforms return a
        // valid identifier.
      }

      const AndroidInitializationSettings android =
          AndroidInitializationSettings('ic_stat_stillliving');
      const DarwinInitializationSettings darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const LinuxInitializationSettings linux = LinuxInitializationSettings(
        defaultActionName: 'Open Stillliving',
      );
      const WindowsInitializationSettings windows =
          WindowsInitializationSettings(
            appName: 'Stillliving',
            appUserModelId: _appUserModelId,
            guid: _windowsGuid,
          );
      final InitializationSettings settings = InitializationSettings(
        android: android,
        iOS: darwin,
        macOS: darwin,
        linux: linux,
        windows: windows,
      );
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          _taps.add(null);
        },
      );
      _ready = true;
    } on Object {
      _ready = false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    if (!_ready) {
      return false;
    }
    try {
      if (Platform.isAndroid) {
        final AndroidFlutterLocalNotificationsPlugin? android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        return await android?.requestNotificationsPermission() ?? true;
      }
      if (Platform.isIOS) {
        final IOSFlutterLocalNotificationsPlugin? ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        return await ios?.requestPermissions(
              alert: true,
              badge: false,
              sound: false,
            ) ??
            false;
      }
      if (Platform.isMacOS) {
        final MacOSFlutterLocalNotificationsPlugin? macos = _plugin
            .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >();
        return await macos?.requestPermissions(
              alert: true,
              badge: false,
              sound: false,
            ) ??
            false;
      }
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> scheduleDaily(int minutesAfterMidnight) async {
    await initialize();
    if (!_ready) {
      throw StateError('Reminders are not available on this system.');
    }
    await cancelDaily();
    final int hour = minutesAfterMidnight ~/ 60;
    final int minute = minutesAfterMidnight % 60;
    final DateTime localNow = DateTime.now();
    final String body = _messageForDay(localNow.month * 31 + localNow.day);

    if (Platform.isWindows) {
      // The Windows plugin schedules single toasts only. Queue a month so the
      // reminder survives without the app being opened every day. Each toast
      // is converted from local wall-clock time to UTC, so DST changes on the
      // Windows side do not shift the chosen time.
      for (int index = 0; index < _windowsWindowDays; index += 1) {
        final DateTime localDate = DateTime(
          localNow.year,
          localNow.month,
          localNow.day + index,
          hour,
          minute,
        );
        if (!localDate.isAfter(localNow)) {
          continue;
        }
        final tz.TZDateTime scheduled = tz.TZDateTime.from(
          localDate.toUtc(),
          tz.UTC,
        );
        await _plugin.zonedSchedule(
          id: _windowsNotificationId(index),
          title: 'Stillliving',
          body: body,
          scheduledDate: scheduled,
          notificationDetails: _details(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: 'today',
        );
      }
      return;
    }

    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime next = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!next.isAfter(now)) {
      next = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + 1,
        hour,
        minute,
      );
    }
    await _plugin.zonedSchedule(
      id: _primaryNotificationId,
      title: 'Stillliving',
      body: body,
      scheduledDate: next,
      notificationDetails: _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'today',
    );
  }

  @override
  Future<void> cancelDaily() async {
    await _plugin.cancel(id: _primaryNotificationId);
    if (!kIsWeb && Platform.isWindows) {
      for (int index = 0; index < _windowsWindowDays; index += 1) {
        await _plugin.cancel(id: _windowsNotificationId(index));
      }
    }
  }

  NotificationDetails _details() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_reflection',
        'Daily reflection',
        channelDescription: 'A quiet daily prompt to mark the day.',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: 'ic_stat_stillliving',
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: false,
      ),
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: false,
      ),
      linux: LinuxNotificationDetails(),
      windows: WindowsNotificationDetails(),
    );
  }

  int _windowsNotificationId(int index) => 4200 + index;

  String _messageForDay(int dayOfYear) =>
      _messages[dayOfYear % _messages.length];
}
