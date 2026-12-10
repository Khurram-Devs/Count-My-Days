/// Cross-platform reminder contract. The web implementation is an in-app
/// fallback; native implementations schedule real OS notifications.
abstract interface class ReminderService {
  bool get supportsScheduledNotifications;

  /// False when the platform plugin failed to initialise at startup.
  bool get isReady;

  Future<void> initialize();

  Future<bool> requestPermission();

  Future<void> scheduleDaily(int minutesAfterMidnight);

  Future<void> cancelDaily();

  /// Emits when the user taps a notification. The shell returns to Today.
  Stream<void> get taps;
}
