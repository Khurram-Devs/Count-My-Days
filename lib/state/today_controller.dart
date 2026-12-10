import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/date/dates.dart';

/// Holds today's calendar date and refreshes itself just after local midnight
/// and whenever the app resumes.
class TodayController extends Notifier<DateTime> {
  Timer? _timer;

  @override
  DateTime build() {
    ref.onDispose(() {
      _timer?.cancel();
    });
    final DateTime value = todayDate();
    _scheduleNextMidnight();
    return value;
  }

  void refresh() {
    final DateTime value = todayDate();
    if (value != state) {
      state = value;
    }
    _scheduleNextMidnight();
  }

  void _scheduleNextMidnight() {
    _timer?.cancel();
    final DateTime now = DateTime.now();
    final DateTime nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final Duration wait =
        nextMidnight.difference(now) + const Duration(seconds: 2);
    _timer = Timer(wait, refresh);
  }
}

final NotifierProvider<TodayController, DateTime> todayProvider =
    NotifierProvider<TodayController, DateTime>(TodayController.new);
