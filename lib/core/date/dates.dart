/// Date-only helpers.
///
/// Every date the app reasons about is normalized to UTC midnight. The app
/// never stores timestamps for calendar days, so daylight-saving transitions
/// and timezone changes cannot shift a day count by one.
library;

const List<String> _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Returns a UTC date at midnight for the calendar day of [value].
DateTime dateOnly(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

/// Today's calendar day in the device's local timezone, as a UTC date.
DateTime todayDate() {
  final DateTime now = DateTime.now();
  return DateTime.utc(now.year, now.month, now.day);
}

bool isLeapYear(int year) =>
    (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

int daysInMonth(int year, int month) {
  assert(month >= 1 && month <= 12);
  const List<int> days = <int>[31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  if (month == 2 && isLeapYear(year)) {
    return 29;
  }
  return days[month - 1];
}

/// Adds calendar years while clamping February 29 to February 28 in
/// non-leap years.
DateTime addYearsClamped(DateTime date, int years) {
  final int targetYear = date.year + years;
  final int day = date.day > daysInMonth(targetYear, date.month)
      ? daysInMonth(targetYear, date.month)
      : date.day;
  return DateTime.utc(targetYear, date.month, day);
}

/// Adds calendar months while clamping to the last day of the target month.
DateTime addMonthsClamped(DateTime date, int months) {
  final int zeroBased = date.month - 1 + months;
  final int targetYear = date.year + zeroBased ~/ 12;
  final int targetMonth = zeroBased % 12 + 1;
  final int lastDay = daysInMonth(targetYear, targetMonth);
  return DateTime.utc(
    targetYear,
    targetMonth,
    date.day > lastDay ? lastDay : date.day,
  );
}

/// The birthday anniversary in [year], clamped for February 29.
DateTime birthdayInYear(DateTime birthdate, int year) {
  final int day = birthdate.day > daysInMonth(year, birthdate.month)
      ? daysInMonth(year, birthdate.month)
      : birthdate.day;
  return DateTime.utc(year, birthdate.month, day);
}

/// Date key used by reflections: `yyyy-MM-dd`.
String dateKey(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

/// Parses a strict `yyyy-MM-dd` key. Throws [FormatException] otherwise.
DateTime parseDateKey(String key) {
  final RegExp pattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
  final RegExpMatch? match = pattern.firstMatch(key);
  if (match == null) {
    throw FormatException('Expected yyyy-MM-dd', key);
  }
  final int year = int.parse(match.group(1)!);
  final int month = int.parse(match.group(2)!);
  final int day = int.parse(match.group(3)!);
  if (month < 1 || month > 12 || day < 1 || day > daysInMonth(year, month)) {
    throw FormatException('Invalid calendar date', key);
  }
  return DateTime.utc(year, month, day);
}

/// The first day of the week containing [date].
///
/// [mondayFirst] controls whether weeks start on Monday or Sunday.
DateTime startOfWeek(DateTime date, {required bool mondayFirst}) {
  final DateTime day = dateOnly(date);
  final int weekday = day.weekday; // Monday = 1 ... Sunday = 7
  final int offset = mondayFirst ? weekday - 1 : weekday % 7;
  return day.subtract(Duration(days: offset));
}

/// The seven calendar days of the week containing [date].
List<DateTime> weekDays(DateTime date, {required bool mondayFirst}) {
  final DateTime start = startOfWeek(date, mondayFirst: mondayFirst);
  return List<DateTime>.generate(
    7,
    (int index) => start.add(Duration(days: index)),
    growable: false,
  );
}

String monthName(int month) => _monthNames[month - 1];

String monthNameShort(int month) => _monthNames[month - 1].substring(0, 3);
