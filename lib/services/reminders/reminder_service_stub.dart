import 'reminder_service_base.dart';

ReminderService createReminderService() => const InAppReminderService();

/// Web (and any platform without OS notification support): the app shows a
/// gentle in-app reminder while it is open.
class InAppReminderService implements ReminderService {
  const InAppReminderService();

  @override
  bool get supportsScheduledNotifications => false;

  @override
  bool get isReady => true;

  @override
  Stream<void> get taps => const Stream<void>.empty();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleDaily(int minutesAfterMidnight) async {}

  @override
  Future<void> cancelDaily() async {}
}
