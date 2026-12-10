import 'package:intl/intl.dart';

String formatNumber(int value) => NumberFormat.decimalPattern().format(value);

String formatLongDate(DateTime date) => DateFormat('EEEE, d MMMM').format(date);

String formatFullDate(DateTime date) => DateFormat('d MMMM yyyy').format(date);

String formatMonthYear(DateTime date) => DateFormat('MMMM yyyy').format(date);

String formatShortDate(DateTime date) => DateFormat('d MMM yyyy').format(date);

String formatDayMonth(DateTime date) => DateFormat('d MMM').format(date);

String formatTime(int minutesAfterMidnight) {
  final DateTime value = DateTime(
    2000,
    1,
    1,
    minutesAfterMidnight ~/ 60,
    minutesAfterMidnight % 60,
  );
  return DateFormat.jm().format(value);
}

/// Single-letter weekday for the week strip, Monday first.
String weekdayInitial(int weekday) {
  const List<String> letters = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  return letters[weekday - 1];
}

String weekdayShort(DateTime date) => DateFormat('EEE').format(date);

String percentLabel(double value) => '${value.toStringAsFixed(0)}%';

String ageLabel(int years, int months, int days) {
  return '$years ${years == 1 ? 'year' : 'years'}, '
      '$months ${months == 1 ? 'month' : 'months'}, '
      '$days ${days == 1 ? 'day' : 'days'}';
}

String relativeDays(int days) {
  if (days == 0) {
    return 'today';
  }
  if (days == 1) {
    return 'tomorrow';
  }
  if (days > 1) {
    return 'in $days days';
  }
  if (days == -1) {
    return 'yesterday';
  }
  return '${-days} days ago';
}

String plural(int count, String singular, [String? pluralForm]) {
  return '$count ${count == 1 ? singular : pluralForm ?? '${singular}s'}';
}
