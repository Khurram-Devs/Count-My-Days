import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/date/dates.dart';
import '../../core/date/life_math.dart';
import '../../core/format/formats.dart';
import '../../core/models/app_snapshot.dart';
import '../../core/models/milestone.dart';
import '../../core/models/reflection.dart';
import '../../core/models/settings.dart';
import '../../core/theme/still_palette.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/layout.dart';
import '../../state/providers.dart';
import '../insights/insights_sheet.dart';
import '../reflections/day_editor_sheet.dart';
import '../reflections/mood_style.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({
    super.key,
    required this.onOpenMilestones,
    required this.onOpenSettings,
  });

  final VoidCallback onOpenMilestones;
  final VoidCallback onOpenSettings;

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  Timer? _minuteTicker;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _minuteTicker = Timer.periodic(const Duration(minutes: 1), (_) {
        if (mounted) {
          setState(() {});
        }
      });
    }
  }

  @override
  void dispose() {
    _minuteTicker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Settings settings = ref.watch(settingsProvider);
    final LifeStats? stats = ref.watch(lifeStatsProvider);
    final DateTime today = ref.watch(todayProvider);
    final AppSnapshot data = ref.watch(appDataProvider);
    final Reflection? reflection = data.reflectionOn(today);
    if (stats == null) {
      return const SizedBox.shrink();
    }
    final double width = MediaQuery.sizeOf(context).width;
    final bool wide = width >= 1020;
    final bool reminderDue =
        kIsWeb &&
        settings.reminderEnabled &&
        reflection?.counted != true &&
        _minutesNow() >= settings.reminderMinutes;

    final List<Widget> intro = <Widget>[
      _DateLine(stats: stats, today: today),
      const SizedBox(height: 20),
      _Hero(stats: stats, wide: wide, onOpenSettings: widget.onOpenSettings),
      const SizedBox(height: 24),
      _Progress(stats: stats),
      if (reminderDue) ...<Widget>[
        const SizedBox(height: 24),
        _InAppReminder(onOpen: () => unawaited(showDayEditor(context, today))),
      ],
    ];

    final Widget reflectionCard = _ReflectionCard(
      date: today,
      reflection: reflection,
      onEdit: () => unawaited(showDayEditor(context, today)),
      onMark: _markToday,
    );
    final Widget statsCard = _StatsCard(
      stats: stats,
      onOpenInsights: () => unawaited(showInsightsSheet(context)),
    );
    final TodayMoments moments = ref.watch(todayMomentsProvider);
    final Widget remembered = _Remembered(
      moments: moments,
      today: today,
      onOpenMilestones: widget.onOpenMilestones,
      onOpenDay: (DateTime date) => unawaited(showDayEditor(context, date)),
    );
    final Widget weekStrip = _WeekStrip(today: today, settings: settings);
    final Widget horizonCard = _HorizonCard(
      stats: stats,
      onOpenSettings: widget.onOpenSettings,
    );

    final Widget left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ...intro,
        const SizedBox(height: 32),
        reflectionCard,
        const SizedBox(height: 28),
        statsCard,
        if (!moments.isEmpty) ...<Widget>[
          const SizedBox(height: 28),
          remembered,
        ],
      ],
    );

    final Widget right = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[weekStrip, const SizedBox(height: 24), horizonCard],
    );

    final Widget compact = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ...intro,
        const SizedBox(height: 28),
        weekStrip,
        const SizedBox(height: 28),
        reflectionCard,
        const SizedBox(height: 28),
        statsCard,
        if (!moments.isEmpty) ...<Widget>[
          const SizedBox(height: 28),
          remembered,
        ],
        const SizedBox(height: 24),
        horizonCard,
      ],
    );

    return SingleChildScrollView(
      child: PageContainer(
        padding: EdgeInsets.fromLTRB(
          pageGutter(context),
          28,
          pageGutter(context),
          52,
        ),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(flex: 7, child: left),
                  const SizedBox(width: 44),
                  Expanded(flex: 5, child: right),
                ],
              )
            : compact,
      ),
    );
  }

  int _minutesNow() {
    final DateTime now = DateTime.now();
    return now.hour * 60 + now.minute;
  }

  Future<void> _markToday() async {
    final DateTime today = ref.read(todayProvider);
    final AppSnapshot data = ref.read(appDataProvider);
    final Reflection existing =
        data.reflectionOn(today) ??
        Reflection(date: dateKey(today), updatedAt: DateTime.now().toUtc());
    final Reflection marked = existing.copyWith(
      counted: true,
      updatedAt: DateTime.now().toUtc(),
    );
    try {
      await ref.read(appDataProvider.notifier).saveReflection(marked);
    } on Object {
      if (!mounted) {
        return;
      }
      showStillSnack(
        context,
        'That mark could not be saved. Please try again.',
      );
    }
  }
}

class _DateLine extends StatelessWidget {
  const _DateLine({required this.stats, required this.today});

  final LifeStats stats;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SectionLabel(formatLongDate(today)),
              const SizedBox(height: 5),
              Text(
                'Week ${formatNumber(stats.weeksLived + 1)} of '
                '${formatNumber(stats.totalWeeks)} · '
                'day ${formatNumber(stats.daysLived + 1)}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: palette.muted),
              ),
            ],
          ),
        ),
        Pill(
          label: stats.isPastHorizon
              ? 'Horizon reached'
              : '${percentLabel(stats.percentLived)} lived',
          color: palette.ember,
          background: palette.emberSoft,
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.stats,
    required this.wide,
    required this.onOpenSettings,
  });

  final LifeStats stats;
  final bool wide;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final TextStyle numberStyle = TextStyle(
      fontFamily: 'Fraunces',
      fontSize: wide ? 88 : 66,
      height: 0.95,
      fontWeight: FontWeight.w400,
      fontVariations: const <FontVariation>[FontVariation('wght', 450)],
      letterSpacing: -2.4,
      color: palette.ink,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final TextStyle suffixStyle = TextStyle(
      fontFamily: 'Fraunces',
      fontSize: wide ? 34 : 27,
      height: 1,
      fontWeight: FontWeight.w400,
      fontVariations: const <FontVariation>[FontVariation('wght', 400)],
      color: palette.muted,
    );

    if (stats.isPastHorizon) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionLabel('The horizon'),
          const SizedBox(height: 10),
          Text(
            'This horizon is behind you.',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Text(
              'I think you have already reached this horizon. Raise it when '
              'you are ready. Your reflections and milestones stay exactly '
              'where they are.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: palette.muted),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onOpenSettings,
            child: const Text('Set a new horizon'),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionLabel('Days remaining'),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: formatNumber(stats.daysRemaining),
                  style: numberStyle,
                ),
                TextSpan(text: '  days left', style: suffixStyle),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'on a ${stats.horizonYears}-year horizon · '
          '${formatNumber(stats.daysLived)} days lived',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: palette.muted),
        ),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.stats});

  final LifeStats stats;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    return Column(
      children: <Widget>[
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: stats.progress),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double value, Widget? child) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 3,
                backgroundColor: palette.hairline,
                color: palette.ember,
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Text(
              '${formatNumber(stats.daysLived)} lived',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: palette.muted),
            ),
            const Spacer(),
            Text(
              '${formatNumber(stats.daysRemaining)} ahead',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: palette.muted),
            ),
          ],
        ),
      ],
    );
  }
}

class _WeekStrip extends ConsumerWidget {
  const _WeekStrip({required this.today, required this.settings});

  final DateTime today;
  final Settings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StillPalette palette = context.still;
    final List<DateTime> days = weekDays(
      today,
      mondayFirst: settings.mondayFirst,
    );
    final Map<String, Reflection> reflections = ref.watch(reflectionsProvider);
    final Set<String> milestones = <String>{
      for (final Milestone milestone in ref.watch(milestonesProvider))
        dateKey(milestone.date),
    };

    return PaperCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const SectionLabel('This week'),
              const Spacer(),
              Text(
                formatMonthYear(today),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: palette.muted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              for (final DateTime day in days)
                Expanded(
                  child: _DayCell(
                    day: day,
                    today: today,
                    reflection: reflections[dateKey(day)],
                    hasMilestone: milestones.contains(dateKey(day)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.today,
    required this.reflection,
    required this.hasMilestone,
  });

  final DateTime day;
  final DateTime today;
  final Reflection? reflection;
  final bool hasMilestone;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final bool isToday = day == today;
    final bool isFuture = day.isAfter(today);
    final bool isCounted = reflection?.counted ?? false;
    final bool hasNote =
        (reflection?.note.trim().isNotEmpty ?? false) && !isCounted;
    final Color textColor = isCounted
        ? palette.paper
        : isToday
        ? palette.ember
        : isFuture
        ? palette.muted.withValues(alpha: 0.45)
        : palette.ink;

    return Semantics(
      button: !isFuture,
      label:
          '${formatFullDate(day)}${isCounted
              ? ', marked'
              : hasNote
              ? ', note'
              : ''}',
      child: InkWell(
        onTap: isFuture ? null : () => unawaited(showDayEditor(context, day)),
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                weekdayInitial(day.weekday),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: palette.muted,
                  fontSize: 9,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 7),
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isCounted ? palette.moss : Colors.transparent,
                  shape: BoxShape.circle,
                  border: isToday
                      ? Border.all(color: palette.ember, width: 1.4)
                      : null,
                ),
                child: Text(
                  '${day.day}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: textColor,
                    fontWeight: isToday || isCounted
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: hasMilestone
                      ? palette.gold
                      : hasNote
                      ? palette.gold.withValues(alpha: 0.55)
                      : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReflectionCard extends StatelessWidget {
  const _ReflectionCard({
    required this.date,
    required this.reflection,
    required this.onEdit,
    required this.onMark,
  });

  final DateTime date;
  final Reflection? reflection;
  final VoidCallback onEdit;
  final VoidCallback onMark;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final Reflection? value = reflection;
    final bool counted = value?.counted ?? false;
    final String note = value?.note.trim() ?? '';
    final String title = counted
        ? 'Today counts.'
        : note.isNotEmpty
        ? 'You wrote about today.'
        : 'What made today count?';

    return PaperCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionLabel("Today's reflection"),
          const SizedBox(height: 10),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          if (note.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              note,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: palette.muted),
            ),
          ] else if (counted) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              'No note needed. The mark is enough.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: palette.muted),
            ),
          ],
          if (value?.mood != null) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                MoodDot(mood: value!.mood!),
                const SizedBox(width: 7),
                Text(
                  '${value.mood!.label} day',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: palette.muted, letterSpacing: 0.5),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              if (!counted)
                FilledButton.icon(
                  onPressed: onMark,
                  icon: const Icon(Icons.check, size: 17),
                  label: const Text('Mark today'),
                )
              else
                Pill(
                  label: 'Counted',
                  color: palette.moss,
                  background: palette.moss.withValues(alpha: 0.12),
                  icon: Icons.check,
                ),
              if (value != null)
                OutlinedButton(
                  onPressed: onEdit,
                  child: Text(note.isEmpty ? 'Add a note' : 'Edit'),
                )
              else if (!counted)
                TextButton(onPressed: onEdit, child: const Text('Add a note')),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats, required this.onOpenInsights});

  final LifeStats stats;
  final VoidCallback onOpenInsights;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    return PaperCard(
      onTap: onOpenInsights,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const SectionLabel('At a glance'),
              const Spacer(),
              Text(
                'Details',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: palette.ember),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: StatBlock(
                  value: '${stats.ageYears}',
                  label: 'Years old',
                  align: CrossAxisAlignment.center,
                ),
              ),
              _Rule(height: 38),
              Expanded(
                child: StatBlock(
                  value: formatNumber(stats.weeksLived),
                  label: 'Weeks lived',
                  align: CrossAxisAlignment.center,
                ),
              ),
              _Rule(height: 38),
              Expanded(
                child: StatBlock(
                  value: stats.isBirthday
                      ? 'Today'
                      : '${stats.daysUntilNextBirthday}',
                  label: stats.isBirthday ? 'Birthday' : 'Days to birthday',
                  align: CrossAxisAlignment.center,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: height, color: context.still.hairline);
  }
}

class _Remembered extends StatelessWidget {
  const _Remembered({
    required this.moments,
    required this.today,
    required this.onOpenMilestones,
    required this.onOpenDay,
  });

  final TodayMoments moments;
  final DateTime today;
  final VoidCallback onOpenMilestones;
  final ValueChanged<DateTime> onOpenDay;

  @override
  Widget build(BuildContext context) {
    final RememberedMoment? behind = moments.behind;
    final RememberedMoment? ahead = moments.ahead;
    if (behind == null && ahead == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const SectionLabel('Remembered'),
            const Spacer(),
            TextButton(
              onPressed: onOpenMilestones,
              child: const Text('Milestones'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        PaperCard(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Column(
            children: <Widget>[
              if (behind != null)
                _MomentRow(
                  moment: behind,
                  today: today,
                  isFuture: false,
                  onTap: () {
                    if (behind.isMilestone) {
                      onOpenMilestones();
                    } else {
                      onOpenDay(behind.date);
                    }
                  },
                ),
              if (behind != null && ahead != null)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18),
                  child: Hairline(),
                ),
              if (ahead != null)
                _MomentRow(
                  moment: ahead,
                  today: today,
                  isFuture: true,
                  onTap: onOpenMilestones,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MomentRow extends StatelessWidget {
  const _MomentRow({
    required this.moment,
    required this.today,
    required this.isFuture,
    required this.onTap,
  });

  final RememberedMoment moment;
  final DateTime today;
  final bool isFuture;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final bool counted = moment.reflection?.counted ?? false;
    final String? mood = moment.reflection?.mood?.label;
    final Color accent = moment.isMilestone
        ? palette.gold
        : counted
        ? palette.moss
        : palette.ink;
    final IconData icon = moment.isMilestone
        ? Icons.flag_outlined
        : counted
        ? Icons.check
        : Icons.notes;
    final String detail = <String>[moment.detail, ?mood].join(' · ');
    final int days = moment.date.difference(today).inDays;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 13, 12, 13),
        child: Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accent.withValues(
                  alpha: moment.isMilestone ? 0.14 : 0.1,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: accent),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    moment.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${formatFullDate(moment.date)} · $detail',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: palette.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              relativeDays(days),
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: isFuture ? palette.ember : palette.muted),
            ),
            Icon(
              Icons.chevron_right,
              size: 16,
              color: palette.muted.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }
}

class _HorizonCard extends StatelessWidget {
  const _HorizonCard({required this.stats, required this.onOpenSettings});

  final LifeStats stats;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    return PaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionLabel('The horizon'),
          const SizedBox(height: 10),
          Text(
            '${stats.horizonYears} years',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Until ${formatFullDate(stats.endDate)}. A horizon, not a prediction.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: palette.muted),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onOpenSettings,
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            child: const Text('Change horizon'),
          ),
        ],
      ),
    );
  }
}

class _InAppReminder extends StatelessWidget {
  const _InAppReminder({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    return PaperCard(
      color: palette.emberSoft,
      borderColor: palette.ember.withValues(alpha: 0.28),
      padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
      child: Row(
        children: <Widget>[
          Icon(Icons.notifications_none, size: 20, color: palette.ember),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'A minute for today?',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          TextButton(onPressed: onOpen, child: const Text('Open note')),
        ],
      ),
    );
  }
}
