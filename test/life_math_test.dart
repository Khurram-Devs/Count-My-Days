import 'package:flutter_test/flutter_test.dart';
import 'package:stillliving/core/date/dates.dart';
import 'package:stillliving/core/date/life_math.dart';

void main() {
  group('LifeMath.compute', () {
    test('counts a thirty-year-old on a seventy-five-year horizon', () {
      final LifeStats stats = LifeMath.compute(
        birthdate: DateTime.utc(1990, 1, 1),
        horizonYears: 75,
        today: DateTime.utc(2020, 1, 1),
      );

      expect(stats.endDate, DateTime.utc(2065, 1, 1));
      expect(stats.totalDays, 27394);
      expect(stats.daysLived, 10957);
      expect(stats.daysRemaining, 16437);
      expect(stats.totalWeeks, 3914);
      expect(stats.weeksLived, 1565);
      expect(stats.currentWeekIndex, 1565);
      expect(stats.ageYears, 30);
      expect(stats.ageMonths, 0);
      expect(stats.ageDays, 0);
      expect(stats.isBirthday, isTrue);
      expect(stats.daysUntilNextBirthday, 0);
      expect(stats.nextBirthday, DateTime.utc(2020, 1, 1));
    });

    test('clamps a leap-day horizon and birthday to February 28', () {
      final LifeStats stats = LifeMath.compute(
        birthdate: DateTime.utc(2000, 2, 29),
        horizonYears: 20,
        today: DateTime.utc(2001, 2, 27),
      );

      expect(stats.endDate, DateTime.utc(2020, 2, 29));
      expect(stats.totalDays, 7305);
      expect(stats.daysLived, 364);
      expect(stats.daysRemaining, 6941);
      expect(stats.nextBirthday, DateTime.utc(2001, 2, 28));
      expect(stats.daysUntilNextBirthday, 1);
      expect(stats.ageYears, 0);
      expect(stats.ageMonths, 11);
      expect(stats.ageDays, 29);
    });

    test('stops at zero when the horizon is behind the user', () {
      final LifeStats stats = LifeMath.compute(
        birthdate: DateTime.utc(1990, 1, 1),
        horizonYears: 30,
        today: DateTime.utc(2020, 1, 2),
      );

      expect(stats.isPastHorizon, isTrue);
      expect(stats.daysRemaining, 0);
      expect(stats.daysLived, stats.totalDays);
      expect(stats.progress, 1);
    });

    test('keeps the minimum horizon at twenty for the young', () {
      expect(
        LifeMath.minimumHorizonYears(
          birthdate: DateTime.utc(2016, 1, 1),
          today: DateTime.utc(2026, 1, 1),
        ),
        20,
      );
    });

    test('raises the minimum horizon past the next birthday', () {
      expect(
        LifeMath.minimumHorizonYears(
          birthdate: DateTime.utc(1980, 12, 12),
          today: DateTime.utc(2026, 12, 12),
        ),
        47,
      );
      expect(
        LifeMath.minimumHorizonYears(
          birthdate: DateTime.utc(1980, 12, 12),
          today: DateTime.utc(2026, 12, 11),
        ),
        46,
      );
    });

    test('caps the minimum horizon at the maximum', () {
      expect(
        LifeMath.minimumHorizonYears(
          birthdate: DateTime.utc(1800, 1, 1),
          today: DateTime.utc(2026, 1, 1),
        ),
        150,
      );
    });

    test('is stable for a date before birth', () {
      final LifeStats stats = LifeMath.compute(
        birthdate: DateTime.utc(2000, 6, 1),
        horizonYears: 75,
        today: DateTime.utc(1999, 1, 1),
      );

      expect(stats.isBeforeBirth, isTrue);
      expect(stats.daysLived, 0);
      expect(stats.ageYears, 0);
      expect(stats.daysUntilNextBirthday, greaterThan(0));
    });
  });

  group('calendar helpers', () {
    test('clamps month arithmetic to the end of shorter months', () {
      expect(
        addMonthsClamped(DateTime.utc(2024, 1, 31), 1),
        DateTime.utc(2024, 2, 29),
      );
      expect(
        addMonthsClamped(DateTime.utc(2023, 1, 31), 1),
        DateTime.utc(2023, 2, 28),
      );
      expect(
        addYearsClamped(DateTime.utc(2000, 2, 29), 1),
        DateTime.utc(2001, 2, 28),
      );
    });

    test('builds week and life-year ranges', () {
      final ({DateTime start, DateTime end}) week = LifeMath.weekRange(
        DateTime.utc(2020, 1, 1),
        2,
      );
      expect(week.start, DateTime.utc(2020, 1, 15));
      expect(week.end, DateTime.utc(2020, 1, 21));

      final ({DateTime start, DateTime end}) year = LifeMath.lifeYearRange(
        DateTime.utc(2000, 2, 29),
        1,
      );
      expect(year.start, DateTime.utc(2001, 2, 28));
      expect(year.end, DateTime.utc(2002, 2, 27));
    });

    test('thirteen month cards cover a full life year', () {
      final DateTime birthdate = DateTime.utc(2026, 5, 12);
      final ({DateTime start, DateTime end}) range = LifeMath.lifeYearRange(
        birthdate,
        0,
      );
      final DateTime firstMonth = DateTime.utc(
        range.start.year,
        range.start.month,
        1,
      );
      final DateTime lastMonth = addMonthsClamped(firstMonth, 12);
      final DateTime lastDay = DateTime.utc(
        lastMonth.year,
        lastMonth.month,
        daysInMonth(lastMonth.year, lastMonth.month),
      );
      expect(lastDay.isBefore(range.end), isFalse);

      final DateTime twelfth = addMonthsClamped(firstMonth, 11);
      final DateTime twelfthEnd = DateTime.utc(
        twelfth.year,
        twelfth.month,
        daysInMonth(twelfth.year, twelfth.month),
      );
      expect(twelfthEnd.isBefore(range.end), isTrue);
    });

    test('starts weeks on the requested day', () {
      final DateTime wednesday = DateTime.utc(2026, 12, 9);
      expect(
        startOfWeek(wednesday, mondayFirst: true),
        DateTime.utc(2026, 12, 7),
      );
      expect(
        startOfWeek(wednesday, mondayFirst: false),
        DateTime.utc(2026, 12, 6),
      );
      expect(weekDays(wednesday, mondayFirst: true).length, 7);
    });

    test('parses only canonical date keys', () {
      expect(parseDateKey('2024-02-29'), DateTime.utc(2024, 2, 29));
      expect(() => parseDateKey('2023-02-29'), throwsFormatException);
      expect(() => parseDateKey('2023-2-3'), throwsFormatException);
      expect(dateKey(DateTime.utc(2026, 1, 5)), '2026-01-05');
    });
  });
}
