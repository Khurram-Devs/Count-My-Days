import 'dart:async';

import 'package:flutter/gestures.dart' show PointerHoverEvent;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/date/dates.dart';
import '../../core/date/life_math.dart';
import '../../core/format/formats.dart';
import '../../core/models/milestone.dart';
import '../../core/models/reflection.dart';
import '../../core/theme/still_palette.dart';
import '../../core/widgets/layout.dart';
import '../../state/providers.dart';
import '../reflections/day_editor_sheet.dart';
import '../reflections/mood_style.dart';
import 'life_grid.dart';

enum _LifeView { days, weeks, years, months }

class LifeScreen extends ConsumerStatefulWidget {
  const LifeScreen({super.key});

  @override
  ConsumerState<LifeScreen> createState() => _LifeScreenState();
}

class _LifeScreenState extends ConsumerState<LifeScreen> {
  _LifeView _view = _LifeView.days;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final LifeStats? stats = ref.watch(lifeStatsProvider);
    if (stats == null) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool compact =
            constraints.maxWidth < 760 || constraints.maxHeight < 620;
        final bool tightHeight = constraints.maxHeight < 500;
        final (String headline, String copy) = switch (_view) {
          _LifeView.days => (
            'One square, one day.',
            'Each square is a day of your life. Move across the grid to read '
                'a day, then tap to open it.',
          ),
          _LifeView.weeks => (
            'One square, one week.',
            'Each square is a week of your life. The ones behind you are ink; '
                'this week is ember; the rest are still open.',
          ),
          _LifeView.years => (
            'One block, one year.',
            'Each block is a year of life, counted from your birthdate. Tap '
                'one to see its dates.',
          ),
          _LifeView.months => (
            'One card, one month.',
            'A life year, birthday to birthday. Tap a day to write it down.',
          ),
        };
        final Widget body = AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: switch (_view) {
            _LifeView.days => _DaysView(
              key: const ValueKey<String>('days'),
              stats: stats,
            ),
            _LifeView.weeks => _WeeksView(
              key: const ValueKey<String>('weeks'),
              stats: stats,
            ),
            _LifeView.years => _YearsView(
              key: const ValueKey<String>('years'),
              stats: stats,
            ),
            _LifeView.months => _MonthsView(
              key: const ValueKey<String>('months'),
              stats: stats,
            ),
          },
        );
        final bool scrollsInternally =
            _view == _LifeView.weeks ||
            _view == _LifeView.years ||
            _view == _LifeView.months;

        return PageContainer(
          padding: EdgeInsets.fromLTRB(
            pageGutter(context),
            compact ? 18 : 28,
            pageGutter(context),
            compact ? 12 : 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Your life',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: palette.muted, letterSpacing: 1.6),
              ),
              SizedBox(height: compact ? 4 : 8),
              Text(
                headline,
                style: compact
                    ? Theme.of(context).textTheme.headlineMedium
                    : Theme.of(context).textTheme.displaySmall,
              ),
              SizedBox(height: compact ? 4 : 8),
              if (!tightHeight) ...<Widget>[
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Text(
                    copy,
                    maxLines: compact ? 2 : 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: palette.muted),
                  ),
                ),
                SizedBox(height: compact ? 12 : 20),
              ],
              if (tightHeight) const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  SegmentedButton<_LifeView>(
                    segments: const <ButtonSegment<_LifeView>>[
                      ButtonSegment<_LifeView>(
                        value: _LifeView.days,
                        label: Text('Days'),
                      ),
                      ButtonSegment<_LifeView>(
                        value: _LifeView.weeks,
                        label: Text('Weeks'),
                      ),
                      ButtonSegment<_LifeView>(
                        value: _LifeView.years,
                        label: Text('Years'),
                      ),
                      ButtonSegment<_LifeView>(
                        value: _LifeView.months,
                        label: Text('Months'),
                      ),
                    ],
                    selected: <_LifeView>{_view},
                    onSelectionChanged: (Set<_LifeView> values) {
                      setState(() {
                        _view = values.first;
                      });
                    },
                    showSelectedIcon: false,
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      textStyle: WidgetStatePropertyAll<TextStyle?>(
                        Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  ),
                  _Legend(view: _view),
                ],
              ),
              SizedBox(height: compact ? 12 : 18),
              Expanded(
                child: scrollsInternally
                    ? SingleChildScrollView(child: body)
                    : body,
              ),
              SizedBox(height: compact ? 8 : 12),
              Hairline(),
              const SizedBox(height: 10),
              _LifeFooter(stats: stats, view: _view),
            ],
          ),
        );
      },
    );
  }
}

class _LifeFooter extends StatelessWidget {
  const _LifeFooter({required this.stats, required this.view});

  final LifeStats stats;
  final _LifeView view;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final TextStyle? style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: palette.muted);
    final String position = switch (view) {
      _LifeView.days =>
        'Day ${formatNumber(stats.daysLived.clamp(1, stats.totalDays))} '
            'of ${formatNumber(stats.totalDays)}',
      _LifeView.weeks =>
        'Week ${formatNumber(stats.weeksLived + 1)} of '
            '${formatNumber(stats.totalWeeks)}',
      _LifeView.years || _LifeView.months =>
        'Year ${formatNumber(LifeMath.lifeYearForDate(stats.birthdate, stats.today).clamp(0, stats.horizonYears - 1).toInt() + 1)} '
            'of ${stats.horizonYears}',
    };
    return Wrap(
      spacing: 22,
      runSpacing: 6,
      children: <Widget>[
        Text(position, style: style),
        Text(
          '${percentLabel(stats.percentLived)} of a '
          '${stats.horizonYears}-year horizon',
          style: style,
        ),
        Text('Until ${formatShortDate(stats.endDate)}', style: style),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.view});

  final _LifeView view;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final List<({Color color, String label, bool dot})> items = switch (view) {
      _LifeView.days => <({Color color, String label, bool dot})>[
        (color: palette.ink, label: 'Lived', dot: false),
        (color: palette.ember, label: 'Today', dot: false),
        (color: palette.moss, label: 'Marked', dot: false),
        (color: palette.gold, label: 'Milestone', dot: true),
        (color: palette.hairline, label: 'Ahead', dot: false),
      ],
      _LifeView.weeks => <({Color color, String label, bool dot})>[
        (color: palette.ink, label: 'Lived', dot: false),
        (color: palette.ember, label: 'This week', dot: false),
        (color: palette.hairline, label: 'Ahead', dot: false),
        (color: palette.gold, label: 'Milestone', dot: true),
      ],
      _LifeView.years => <({Color color, String label, bool dot})>[
        (color: palette.ink, label: 'Lived', dot: false),
        (color: palette.ember, label: 'This year', dot: false),
        (color: palette.hairline, label: 'Ahead', dot: false),
        (color: palette.gold, label: 'Milestone', dot: true),
      ],
      _LifeView.months => <({Color color, String label, bool dot})>[
        (color: palette.moss, label: 'Marked', dot: false),
        (color: palette.gold, label: 'Milestone', dot: true),
        (color: palette.ember, label: 'Today', dot: false),
        (color: palette.hairline, label: 'Ahead', dot: false),
      ],
    };
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: <Widget>[
        for (final ({Color color, String label, bool dot}) item in items)
          _LegendItem(color: item.color, label: item.label, dot: item.dot),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.dot = false,
  });

  final Color color;
  final String label;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: dot ? 5 : 8,
          height: dot ? 5 : 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.still.muted, fontSize: 10.5),
        ),
      ],
    );
  }
}

class _WeeksView extends ConsumerStatefulWidget {
  const _WeeksView({super.key, required this.stats});

  final LifeStats stats;

  @override
  ConsumerState<_WeeksView> createState() => _WeeksViewState();
}

class _WeeksViewState extends ConsumerState<_WeeksView> {
  int? _hover;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final Set<int> milestoneWeeks = <int>{
      for (final Milestone milestone in ref.watch(milestonesProvider))
        if (!milestone.date.isBefore(widget.stats.birthdate))
          milestone.date.difference(widget.stats.birthdate).inDays ~/ 7,
    };

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final bool compact = width < 600;
        final double gutter = compact ? 0 : 30;
        final double gap = width < 480 ? 1.25 : 2.0;
        final int rows = (widget.stats.totalWeeks / 52).ceil();
        final double cell = ((width - gutter - gap * 51) / 52)
            .clamp(2.2, 18)
            .toDouble();
        final LifeGridGeometry geometry = LifeGridGeometry(
          cell: cell,
          gap: gap,
          gutter: gutter,
          rows: rows,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            MouseRegion(
              onHover: (PointerHoverEvent event) {
                final int? index = geometry.indexAtOffset(event.localPosition);
                if (index != _hover) {
                  setState(() {
                    _hover = index;
                  });
                }
              },
              onExit: (_) {
                if (_hover != null) {
                  setState(() {
                    _hover = null;
                  });
                }
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (TapUpDetails details) {
                  final int? index = geometry.indexAtOffset(
                    details.localPosition,
                  );
                  if (index == null || index >= widget.stats.totalWeeks) {
                    return;
                  }
                  unawaited(_showWeekDetails(context, widget.stats, index));
                },
                child: SizedBox(
                  width: geometry.width,
                  height: geometry.height,
                  child: CustomPaint(
                    painter: LifeGridPainter(
                      geometry: geometry,
                      totalWeeks: widget.stats.totalWeeks,
                      currentWeek: widget.stats.currentWeekIndex,
                      milestoneWeeks: milestoneWeeks,
                      palette: palette,
                      hoverIndex: _hover,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 20,
              child: Text(
                _hover != null && _hover! < widget.stats.totalWeeks
                    ? _weekSummary(widget.stats, _hover!)
                    : 'Each square is a week. Tap one to open it.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: palette.muted),
              ),
            ),
            if (compact) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                'Turn your phone sideways or use the Months view for more room.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: palette.muted, fontSize: 10.5),
              ),
            ],
          ],
        );
      },
    );
  }

  String _weekSummary(LifeStats stats, int index) {
    final ({DateTime start, DateTime end}) range = LifeMath.weekRange(
      stats.birthdate,
      index,
    );
    return 'Week ${formatNumber(index + 1)} · '
        '${formatDayMonth(range.start)} – ${formatFullDate(range.end)}';
  }
}

class _DaysView extends ConsumerStatefulWidget {
  const _DaysView({super.key, required this.stats});

  final LifeStats stats;

  @override
  ConsumerState<_DaysView> createState() => _DaysViewState();
}

class _DaysViewState extends ConsumerState<_DaysView> {
  int? _hover;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final DateTime birthdate = widget.stats.birthdate;
    final int totalDays = widget.stats.totalDays;
    final Map<String, Reflection> reflections = ref.watch(reflectionsProvider);
    final Set<int> countedDays = <int>{};
    final Set<int> notedDays = <int>{};
    final Map<int, List<Milestone>> milestonesByDay = <int, List<Milestone>>{};

    for (final Reflection reflection in reflections.values) {
      final int index = parseDateKey(reflection.date)
          .difference(birthdate)
          .inDays;
      if (index < 0 || index >= totalDays) {
        continue;
      }
      if (reflection.counted) {
        countedDays.add(index);
      }
      if (reflection.note.trim().isNotEmpty) {
        notedDays.add(index);
      }
    }
    for (final Milestone milestone in ref.watch(milestonesProvider)) {
      final int index = milestone.date.difference(birthdate).inDays;
      if (index < 0 || index >= totalDays) {
        continue;
      }
      (milestonesByDay[index] ??= <Milestone>[]).add(milestone);
    }
    final Set<int> milestoneDays = milestonesByDay.keys.toSet();

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double height = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : 420;
        final DayGridGeometry geometry = DayGridGeometry.fit(
          width: constraints.maxWidth,
          height: height - 38,
          totalDays: totalDays,
        );
        final String detail = _hover == null
            ? 'Each square is a day. Tap one to open it.'
            : _describeDay(
                _hover!,
                birthdate: birthdate,
                reflections: reflections,
                milestonesByDay: milestonesByDay,
              );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              height: 30,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: palette.muted),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ClipRect(
                child: Center(
                  child: MouseRegion(
                    onHover: (PointerHoverEvent event) {
                      final int? index = geometry.indexAtOffset(
                        event.localPosition,
                        totalDays,
                      );
                      if (index != _hover) {
                        setState(() {
                          _hover = index;
                        });
                      }
                    },
                    onExit: (_) {
                      if (_hover != null) {
                        setState(() {
                          _hover = null;
                        });
                      }
                    },
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (TapUpDetails details) {
                        final int? index = geometry.indexAtOffset(
                          details.localPosition,
                          totalDays,
                        );
                        if (index == null) {
                          return;
                        }
                        final DateTime day = birthdate.add(
                          Duration(days: index),
                        );
                        if (day.isAfter(widget.stats.today)) {
                          return;
                        }
                        unawaited(showDayEditor(context, day));
                      },
                      child: Semantics(
                        label:
                            'Life in days, ${formatNumber(totalDays)} squares',
                        child: SizedBox(
                          width: geometry.width,
                          height: geometry.height,
                          child: Stack(
                            children: <Widget>[
                              Positioned.fill(
                                child: RepaintBoundary(
                                  child: CustomPaint(
                                    painter: DayGridPainter(
                                      geometry: geometry,
                                      totalDays: totalDays,
                                      daysLived: widget.stats.daysLived,
                                      countedDays: countedDays,
                                      notedDays: notedDays,
                                      milestoneDays: milestoneDays,
                                      palette: palette,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: CustomPaint(
                                    painter: DayHoverPainter(
                                      geometry: geometry,
                                      index: _hover,
                                      daysLived: widget.stats.daysLived,
                                      countedDays: countedDays,
                                      notedDays: notedDays,
                                      milestoneDays: milestoneDays,
                                      palette: palette,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _describeDay(
    int index, {
    required DateTime birthdate,
    required Map<String, Reflection> reflections,
    required Map<int, List<Milestone>> milestonesByDay,
  }) {
    final DateTime day = birthdate.add(Duration(days: index));
    final Reflection? reflection = reflections[dateKey(day)];
    final List<String> parts = <String>[
      formatFullDate(day),
      'age ${LifeMath.ageInYears(birthdate, day)}',
    ];
    if (reflection?.counted ?? false) {
      parts.add('Counted');
    }
    final mood = reflection?.mood;
    if (mood != null) {
      parts.add(mood.label);
    }
    final String note = reflection?.note.trim() ?? '';
    if (note.isNotEmpty) {
      parts.add('“$note”');
    }
    final List<Milestone>? milestones = milestonesByDay[index];
    if (milestones != null && milestones.isNotEmpty) {
      parts.add(milestones.map((Milestone value) => value.title).join(', '));
    }
    return parts.join(' · ');
  }
}

class _YearsView extends ConsumerWidget {
  const _YearsView({super.key, required this.stats});

  final LifeStats stats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StillPalette palette = context.still;
    final List<Milestone> milestones = ref.watch(milestonesProvider);
    final Set<int> milestoneYears = <int>{
      for (final Milestone milestone in milestones)
        if (!milestone.date.isBefore(stats.birthdate))
          LifeMath.lifeYearForDate(stats.birthdate, milestone.date),
    };
    final int currentYear = LifeMath.lifeYearForDate(
      stats.birthdate,
      stats.today,
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final int columns = width < 460
            ? 5
            : width < 720
            ? 10
            : 15;
        const double gap = 8;
        final double blockWidth = (width - gap * (columns - 1)) / columns;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: <Widget>[
                for (int index = 0; index < stats.horizonYears; index += 1)
                  _YearBlock(
                    width: blockWidth,
                    index: index,
                    isPast: index < currentYear,
                    isCurrent: index == currentYear,
                    hasMilestone: milestoneYears.contains(index),
                    onTap: () {
                      unawaited(_showYearDetails(context, stats, index));
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Each block is a year of life, counted from your birthdate. '
              'Tap one to see its dates.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: palette.muted),
            ),
          ],
        );
      },
    );
  }
}

class _YearBlock extends StatelessWidget {
  const _YearBlock({
    required this.width,
    required this.index,
    required this.isPast,
    required this.isCurrent,
    required this.hasMilestone,
    required this.onTap,
  });

  final double width;
  final int index;
  final bool isPast;
  final bool isCurrent;
  final bool hasMilestone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final Color background = isCurrent
        ? palette.ember
        : isPast
        ? palette.ink
        : palette.hairline.withValues(alpha: 0.55);
    final Color foreground = isCurrent || isPast
        ? palette.paper
        : palette.muted;
    return Semantics(
      button: true,
      label: 'Life year ${index + 1}',
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(7),
          child: SizedBox(
            width: width,
            height: 46,
            child: Stack(
              children: <Widget>[
                Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontFamily: 'Instrument Sans',
                      fontSize: 11,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                      color: foreground,
                    ),
                  ),
                ),
                if (hasMilestone)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: palette.gold,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthsView extends ConsumerStatefulWidget {
  const _MonthsView({super.key, required this.stats});

  final LifeStats stats;

  @override
  ConsumerState<_MonthsView> createState() => _MonthsViewState();
}

class _MonthsViewState extends ConsumerState<_MonthsView> {
  int? _year;

  int get _selectedYear =>
      (_year ??
              LifeMath.lifeYearForDate(
                widget.stats.birthdate,
                widget.stats.today,
              ))
          .clamp(0, widget.stats.horizonYears - 1)
          .toInt();

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final int yearIndex = _selectedYear;
    final ({DateTime start, DateTime end}) range = LifeMath.lifeYearRange(
      widget.stats.birthdate,
      yearIndex,
    );
    final Map<String, Reflection> reflections = ref.watch(reflectionsProvider);
    final Set<String> milestoneDates = <String>{
      for (final Milestone milestone in ref.watch(milestonesProvider))
        dateKey(milestone.date),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            IconButton(
              onPressed: yearIndex > 0
                  ? () {
                      setState(() {
                        _year = yearIndex - 1;
                      });
                    }
                  : null,
              tooltip: 'Previous year',
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Year ${yearIndex + 1} of ${widget.stats.horizonYears}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatFullDate(range.start)} – '
                    '${formatFullDate(range.end)}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: palette.muted),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: yearIndex < widget.stats.horizonYears - 1
                  ? () {
                      setState(() {
                        _year = yearIndex + 1;
                      });
                    }
                  : null,
              tooltip: 'Next year',
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.maxWidth;
            final int columns = width < 520
                ? 1
                : width < 900
                ? 2
                : 3;
            const double gap = 12;
            final double cardWidth = (width - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: <Widget>[
                for (int monthIndex = 0; monthIndex < 13; monthIndex += 1)
                  SizedBox(
                    width: cardWidth,
                    child: _MonthCard(
                      stats: widget.stats,
                      firstMonth: DateTime.utc(
                        range.start.year,
                        range.start.month,
                        1,
                      ),
                      monthIndex: monthIndex,
                      rangeStart: range.start,
                      rangeEnd: range.end,
                      reflections: reflections,
                      milestoneDates: milestoneDates,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({
    required this.stats,
    required this.firstMonth,
    required this.monthIndex,
    required this.rangeStart,
    required this.rangeEnd,
    required this.reflections,
    required this.milestoneDates,
  });

  final LifeStats stats;
  final DateTime firstMonth;
  final int monthIndex;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final Map<String, Reflection> reflections;
  final Set<String> milestoneDates;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final DateTime month = addMonthsClamped(firstMonth, monthIndex);
    final DateTime lastDay = DateTime.utc(
      month.year,
      month.month,
      daysInMonth(month.year, month.month),
    );
    final DateTime visibleStart = month.isBefore(rangeStart)
        ? rangeStart
        : month;
    final DateTime visibleEnd = lastDay.isAfter(rangeEnd) ? rangeEnd : lastDay;
    final int marked = <String>{
      for (final Reflection reflection in reflections.values)
        if (reflection.counted &&
            reflection.date.startsWith(
              '${month.year.toString().padLeft(4, '0')}-'
              '${month.month.toString().padLeft(2, '0')}',
            ) &&
            !parseDateKey(reflection.date).isBefore(visibleStart) &&
            !parseDateKey(reflection.date).isAfter(visibleEnd))
          reflection.date,
    }.length;

    return PaperCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                '${monthNameShort(month.month)} ${month.year}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const Spacer(),
              if (marked > 0)
                Text(
                  '$marked marked',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: palette.moss, fontSize: 9.5),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              for (int index = 0; index < 7; index += 1)
                Expanded(
                  child: Center(
                    child: Text(
                      weekdayInitial(index + 1),
                      style: TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontSize: 8,
                        height: 1.4,
                        letterSpacing: 0.2,
                        color: palette.muted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          _MonthDays(
            month: month,
            visibleStart: visibleStart,
            visibleEnd: visibleEnd,
            today: stats.today,
            reflections: reflections,
            milestoneDates: milestoneDates,
          ),
        ],
      ),
    );
  }
}

class _MonthDays extends StatelessWidget {
  const _MonthDays({
    required this.month,
    required this.visibleStart,
    required this.visibleEnd,
    required this.today,
    required this.reflections,
    required this.milestoneDates,
  });

  final DateTime month;
  final DateTime visibleStart;
  final DateTime visibleEnd;
  final DateTime today;
  final Map<String, Reflection> reflections;
  final Set<String> milestoneDates;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final DateTime gridStart = startOfWeek(month, mondayFirst: true);
    final int leading = month.difference(gridStart).inDays;
    final int total = leading + daysInMonth(month.year, month.month);
    final int rows = (total / 7).ceil();

    return Column(
      children: <Widget>[
        for (int row = 0; row < rows; row += 1)
          Row(
            children: <Widget>[
              for (int column = 0; column < 7; column += 1)
                Expanded(
                  child: Builder(
                    builder: (BuildContext context) {
                      final int dayOffset = row * 7 + column - leading;
                      final DateTime day = DateTime.utc(
                        month.year,
                        month.month,
                        1 + dayOffset,
                      );
                      final bool inMonth =
                          day.month == month.month && day.year == month.year;
                      final bool inRange =
                          !day.isBefore(visibleStart) &&
                          !day.isAfter(visibleEnd);
                      if (!inMonth || !inRange) {
                        return const SizedBox(height: 24);
                      }
                      final Reflection? reflection = reflections[dateKey(day)];
                      final bool counted = reflection?.counted ?? false;
                      final bool hasNote =
                          reflection?.note.trim().isNotEmpty ?? false;
                      final bool hasMilestone = milestoneDates.contains(
                        dateKey(day),
                      );
                      final bool isToday = day == today;
                      final bool isFuture = day.isAfter(today);
                      final Color fill = counted
                          ? palette.moss
                          : hasMilestone
                          ? palette.gold
                          : isFuture
                          ? Colors.transparent
                          : hasNote
                          ? palette.ink.withValues(alpha: 0.72)
                          : palette.ink.withValues(alpha: 0.22);
                      final Color text = counted || hasMilestone
                          ? palette.paper
                          : isFuture
                          ? palette.muted.withValues(alpha: 0.5)
                          : palette.ink;

                      return Semantics(
                        button: !isFuture,
                        label: formatFullDate(day),
                        child: InkWell(
                          onTap: isFuture
                              ? null
                              : () {
                                  unawaited(showDayEditor(context, day));
                                },
                          borderRadius: BorderRadius.circular(7),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Center(
                              child: Container(
                                width: 20,
                                height: 20,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: fill,
                                  shape: BoxShape.circle,
                                  border: isToday
                                      ? Border.all(
                                          color: palette.ember,
                                          width: 1.3,
                                        )
                                      : null,
                                ),
                                child: Text(
                                  '${day.day}',
                                  style: TextStyle(
                                    fontFamily: 'Instrument Sans',
                                    fontSize: 8.5,
                                    height: 1,
                                    fontWeight: isToday
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontFeatures: const <FontFeature>[
                                      FontFeature.tabularFigures(),
                                    ],
                                    color: isToday && !counted
                                        ? palette.ember
                                        : text,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

Future<void> _showWeekDetails(
  BuildContext context,
  LifeStats stats,
  int index,
) async {
  final ({DateTime start, DateTime end}) range = LifeMath.weekRange(
    stats.birthdate,
    index,
  );
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) =>
        _WeekSheet(stats: stats, weekIndex: index, range: range),
  );
}

class _WeekSheet extends ConsumerWidget {
  const _WeekSheet({
    required this.stats,
    required this.weekIndex,
    required this.range,
  });

  final LifeStats stats;
  final int weekIndex;
  final ({DateTime start, DateTime end}) range;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StillPalette palette = context.still;
    final Map<String, Reflection> reflections = ref.watch(reflectionsProvider);
    final List<Milestone> milestones = <Milestone>[
      for (final Milestone milestone in ref.watch(milestonesProvider))
        if (!milestone.date.isBefore(range.start) &&
            !milestone.date.isAfter(range.end))
          milestone,
    ];
    final int age = LifeMath.ageInYears(stats.birthdate, range.start);
    final List<DateTime> days = List<DateTime>.generate(
      7,
      (int offset) => range.start.add(Duration(days: offset)),
      growable: false,
    );

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Material(
          color: palette.paper,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: palette.hairline,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const SectionLabel('A week of your life'),
                            const SizedBox(height: 4),
                            Text(
                              'Week ${formatNumber(weekIndex + 1)}',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${formatFullDate(range.start)} – '
                              '${formatFullDate(range.end)} · age $age',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: palette.muted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Close',
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      for (final DateTime day in days)
                        Expanded(
                          child: _WeekDay(
                            day: day,
                            today: stats.today,
                            reflection: reflections[dateKey(day)],
                          ),
                        ),
                    ],
                  ),
                  if (milestones.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 20),
                    const SectionLabel('Milestones this week'),
                    const SizedBox(height: 8),
                    for (final Milestone milestone in milestones)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: palette.gold,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                milestone.title,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            Text(
                              formatShortDate(milestone.date),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: palette.muted),
                            ),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    'Tap any day to write, mark, or revisit it.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: palette.muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WeekDay extends StatelessWidget {
  const _WeekDay({
    required this.day,
    required this.today,
    required this.reflection,
  });

  final DateTime day;
  final DateTime today;
  final Reflection? reflection;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final bool isFuture = day.isAfter(today);
    final bool isToday = day == today;
    final bool counted = reflection?.counted ?? false;
    final String note = reflection?.note.trim() ?? '';

    return Semantics(
      button: !isFuture,
      label: formatFullDate(day),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1.5),
        child: Material(
          color: counted
              ? palette.moss
              : isToday
              ? palette.emberSoft
              : palette.surface,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: isFuture
                ? null
                : () {
                    unawaited(showDayEditor(context, day));
                  },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 96,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isToday ? palette.ember : palette.hairline,
                ),
              ),
              child: Column(
                children: <Widget>[
                  Text(
                    weekdayInitial(day.weekday),
                    style: TextStyle(
                      fontFamily: 'Instrument Sans',
                      fontSize: 8.5,
                      height: 1,
                      letterSpacing: 0.4,
                      color: counted ? palette.paper : palette.muted,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontFamily: 'Fraunces',
                      fontSize: 17,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      fontVariations: const <FontVariation>[
                        FontVariation('wght', 500),
                      ],
                      color: counted
                          ? palette.paper
                          : isFuture
                          ? palette.muted.withValues(alpha: 0.5)
                          : palette.ink,
                    ),
                  ),
                  const Spacer(),
                  if (reflection?.mood != null)
                    MoodDot(mood: reflection!.mood!, size: 5)
                  else if (counted)
                    Icon(Icons.check, size: 11, color: palette.paper)
                  else if (note.isNotEmpty)
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: palette.gold,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showYearDetails(
  BuildContext context,
  LifeStats stats,
  int index,
) async {
  final ({DateTime start, DateTime end}) range = LifeMath.lifeYearRange(
    stats.birthdate,
    index,
  );
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) =>
        _YearSheet(stats: stats, yearIndex: index, range: range),
  );
}

class _YearSheet extends ConsumerWidget {
  const _YearSheet({
    required this.stats,
    required this.yearIndex,
    required this.range,
  });

  final LifeStats stats;
  final int yearIndex;
  final ({DateTime start, DateTime end}) range;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StillPalette palette = context.still;
    final Iterable<Reflection> reflections = ref
        .watch(reflectionsProvider)
        .values
        .where((Reflection value) {
          final DateTime date = parseDateKey(value.date);
          return !date.isBefore(range.start) && !date.isAfter(range.end);
        });
    final int marked = reflections.where((Reflection r) => r.counted).length;
    final int notes = reflections
        .where((Reflection r) => r.note.trim().isNotEmpty)
        .length;
    final List<Milestone> milestones = <Milestone>[
      for (final Milestone milestone in ref.watch(milestonesProvider))
        if (!milestone.date.isBefore(range.start) &&
            !milestone.date.isAfter(range.end))
          milestone,
    ];

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Material(
          color: palette.paper,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: palette.hairline,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const SectionLabel('A year of your life'),
                            const SizedBox(height: 4),
                            Text(
                              'Year ${yearIndex + 1}',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${formatFullDate(range.start)} – '
                              '${formatFullDate(range.end)}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: palette.muted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        tooltip: 'Close',
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: StatBlock(
                          value: '$marked',
                          label: 'Days marked',
                        ),
                      ),
                      Expanded(
                        child: StatBlock(value: '$notes', label: 'Notes'),
                      ),
                      Expanded(
                        child: StatBlock(
                          value: '${milestones.length}',
                          label: 'Milestones',
                        ),
                      ),
                    ],
                  ),
                  if (milestones.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 18),
                    Hairline(),
                    const SizedBox(height: 14),
                    for (final Milestone milestone in milestones)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.flag_outlined,
                              size: 14,
                              color: palette.gold,
                            ),
                            const SizedBox(width: 9),
                            Expanded(child: Text(milestone.title)),
                            Text(
                              formatShortDate(milestone.date),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: palette.muted),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
