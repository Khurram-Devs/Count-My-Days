import 'dates.dart';

/// A complete, immutable set of life statistics for one calendar day.
class LifeStats {
  const LifeStats({
    required this.birthdate,
    required this.today,
    required this.horizonYears,
    required this.endDate,
    required this.nextBirthday,
    required this.totalDays,
    required this.daysLived,
    required this.daysRemaining,
    required this.weeksLived,
    required this.weeksRemaining,
    required this.totalWeeks,
    required this.currentWeekIndex,
    required this.ageYears,
    required this.ageMonths,
    required this.ageDays,
    required this.daysUntilNextBirthday,
  });

  final DateTime birthdate;
  final DateTime today;
  final int horizonYears;
  final DateTime endDate;
  final DateTime nextBirthday;

  final int totalDays;
  final int daysLived;
  final int daysRemaining;
  final int weeksLived;
  final int weeksRemaining;
  final int totalWeeks;

  /// Zero-based index of the current week since birth, for the week grid.
  final int currentWeekIndex;

  final int ageYears;
  final int ageMonths;
  final int ageDays;

  /// Zero when today is the birthday.
  final int daysUntilNextBirthday;

  double get progress => totalDays == 0 ? 1 : daysLived / totalDays;

  double get percentLived => progress * 100;

  bool get isBeforeBirth => today.isBefore(birthdate);

  bool get isPastHorizon => daysRemaining <= 0;

  bool get isBirthday => daysUntilNextBirthday == 0;

  /// The age rendered as `34 years, 2 months, 8 days`.
  String get ageLabel => '$ageYears years, $ageMonths months, $ageDays days';
}

/// Pure life arithmetic. Everything funnels through here so the numbers on
/// every screen agree with each other.
abstract final class LifeMath {
  static LifeStats compute({
    required DateTime birthdate,
    required int horizonYears,
    required DateTime today,
  }) {
    assert(horizonYears >= 20 && horizonYears <= 150);
    final DateTime birth = dateOnly(birthdate);
    final DateTime now = dateOnly(today);
    final DateTime end = addYearsClamped(birth, horizonYears);
    final int totalDays = end.difference(birth).inDays;
    final int rawLived = now.difference(birth).inDays;
    final int daysLived = rawLived.clamp(0, totalDays).toInt();
    final int daysRemaining = totalDays - daysLived;
    final int totalWeeks = (totalDays / 7).ceil();
    final int weeksLived = daysLived ~/ 7;
    final int weeksRemaining = (daysRemaining / 7).ceil();
    final int currentWeekIndex = weeksLived;
    final DateTime nextBirthday = _nextBirthday(birth, now);
    final _Age age = _ageAt(birth, now);
    return LifeStats(
      birthdate: birth,
      today: now,
      horizonYears: horizonYears,
      endDate: end,
      nextBirthday: nextBirthday,
      totalDays: totalDays,
      daysLived: daysLived,
      daysRemaining: daysRemaining,
      weeksLived: weeksLived,
      weeksRemaining: weeksRemaining,
      totalWeeks: totalWeeks,
      currentWeekIndex: currentWeekIndex,
      ageYears: age.years,
      ageMonths: age.months,
      ageDays: age.days,
      daysUntilNextBirthday: nextBirthday.difference(now).inDays,
    );
  }

  /// The date range covered by week [index] since birth (zero-based).
  static ({DateTime start, DateTime end}) weekRange(
    DateTime birthdate,
    int index,
  ) {
    final DateTime start = dateOnly(birthdate).add(Duration(days: index * 7));
    return (start: start, end: start.add(const Duration(days: 6)));
  }

  /// The age, in whole years on [date].
  static int ageInYears(DateTime birthdate, DateTime date) {
    final DateTime birth = dateOnly(birthdate);
    final DateTime now = dateOnly(date);
    int years = now.year - birth.year;
    if (addYearsClamped(birth, years).isAfter(now)) {
      years -= 1;
    }
    return years < 0 ? 0 : years;
  }

  /// The smallest horizon that still reaches beyond [today].
  ///
  /// The floor is 20 years. Once someone is older than that, the horizon has
  /// to reach at least the next birthday.
  static int minimumHorizonYears({
    required DateTime birthdate,
    required DateTime today,
  }) {
    final int nextYear = ageInYears(birthdate, today) + 1;
    return nextYear < 20 ? 20 : (nextYear > 150 ? 150 : nextYear);
  }

  /// The `[start, end]` range of life year [yearIndex], where 0 is the year
  /// beginning on the birthdate.
  static ({DateTime start, DateTime end}) lifeYearRange(
    DateTime birthdate,
    int yearIndex,
  ) {
    final DateTime start = addYearsClamped(dateOnly(birthdate), yearIndex);
    final DateTime next = addYearsClamped(dateOnly(birthdate), yearIndex + 1);
    return (start: start, end: next.subtract(const Duration(days: 1)));
  }

  /// The zero-based life year containing [date].
  static int lifeYearForDate(DateTime birthdate, DateTime date) {
    final int years = ageInYears(birthdate, date);
    return years < 0 ? 0 : years;
  }

  static DateTime _nextBirthday(DateTime birth, DateTime today) {
    DateTime candidate = birthdayInYear(birth, today.year);
    if (candidate.isBefore(today)) {
      candidate = birthdayInYear(birth, today.year + 1);
    }
    return candidate;
  }

  static _Age _ageAt(DateTime birth, DateTime now) {
    if (now.isBefore(birth)) {
      return const _Age(0, 0, 0);
    }
    int years = now.year - birth.year;
    DateTime anniversary = addYearsClamped(birth, years);
    if (anniversary.isAfter(now)) {
      years -= 1;
      anniversary = addYearsClamped(birth, years);
    }
    int months = 0;
    DateTime cursor = anniversary;
    while (true) {
      final DateTime next = addMonthsClamped(cursor, 1);
      if (next.isAfter(now) || months == 12) {
        break;
      }
      cursor = next;
      months += 1;
    }
    final int days = now.difference(cursor).inDays;
    return _Age(years, months, days);
  }
}

class _Age {
  const _Age(this.years, this.months, this.days);

  final int years;
  final int months;
  final int days;
}
