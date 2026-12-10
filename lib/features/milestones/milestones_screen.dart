import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/date/dates.dart';
import '../../core/format/formats.dart';
import '../../core/models/milestone.dart';
import '../../core/theme/still_palette.dart';
import '../../core/widgets/layout.dart';
import '../../state/providers.dart';
import 'milestone_editor.dart';

class MilestonesScreen extends ConsumerWidget {
  const MilestonesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StillPalette palette = context.still;
    final DateTime today = ref.watch(todayProvider);
    final List<Milestone> all = ref.watch(milestonesProvider);
    final List<Milestone> ahead = <Milestone>[
      for (final Milestone milestone in all)
        if (!milestone.date.isBefore(today)) milestone,
    ];
    final List<Milestone> behind = <Milestone>[
      for (final Milestone milestone in all)
        if (milestone.date.isBefore(today)) milestone,
    ].reversed.toList(growable: false);

    return SingleChildScrollView(
      child: PageContainer(
        padding: EdgeInsets.fromLTRB(
          pageGutter(context),
          34,
          pageGutter(context),
          56,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Milestones',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: palette.muted,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'The moments you keep.',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 540),
                        child: Text(
                          'Not achievements. Just days that mean something — '
                          'beginnings, endings, and the quiet turning points '
                          'between them.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: palette.muted),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                FilledButton.icon(
                  onPressed: () {
                    unawaited(showMilestoneEditor(context));
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            if (all.isEmpty)
              PaperCard(
                padding: const EdgeInsets.all(24),
                child: EmptyState(
                  title: 'Nothing marked yet.',
                  message:
                      'A milestone can be a move, a meeting, a last day, or a '
                      'first one. Add the moments you want to remember.',
                  action: FilledButton(
                    onPressed: () {
                      unawaited(showMilestoneEditor(context));
                    },
                    child: const Text('Add your first milestone'),
                  ),
                ),
              )
            else ...<Widget>[
              if (ahead.isNotEmpty) ...<Widget>[
                _SectionHeader(
                  title: 'Ahead',
                  count: ahead.length,
                  caption: 'Still to come',
                ),
                const SizedBox(height: 12),
                for (int index = 0; index < ahead.length; index += 1)
                  _MilestoneRow(
                    milestone: ahead[index],
                    today: today,
                    last: index == ahead.length - 1,
                  ),
              ],
              if (ahead.isNotEmpty && behind.isNotEmpty)
                const SizedBox(height: 22),
              if (behind.isNotEmpty) ...<Widget>[
                _SectionHeader(
                  title: 'Behind',
                  count: behind.length,
                  caption: 'Already kept',
                ),
                const SizedBox(height: 12),
                for (int index = 0; index < behind.length; index += 1)
                  _MilestoneRow(
                    milestone: behind[index],
                    today: today,
                    last: index == behind.length - 1,
                    muted: true,
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.count,
    required this.caption,
  });

  final String title;
  final int count;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    return Row(
      children: <Widget>[
        SectionLabel(title),
        const SizedBox(width: 8),
        Text(
          '$count',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: palette.muted),
        ),
        const Spacer(),
        Text(
          caption,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: palette.muted, fontSize: 10.5),
        ),
      ],
    );
  }
}

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({
    required this.milestone,
    required this.today,
    required this.last,
    this.muted = false,
  });

  final Milestone milestone;
  final DateTime today;
  final bool last;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final int delta = milestone.date.difference(today).inDays;
    final String relative = delta == 0
        ? 'today'
        : delta > 0
        ? 'in ${plural(delta, 'day')}'
        : '${plural(-delta, 'day')} ago';
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 56,
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${milestone.date.day}',
                    style: TextStyle(
                      fontFamily: 'Fraunces',
                      fontSize: 26,
                      height: 1,
                      fontWeight: FontWeight.w500,
                      fontVariations: const <FontVariation>[
                        FontVariation('wght', 500),
                      ],
                      color: muted ? palette.muted : palette.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    monthNameShort(milestone.date.month).toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: palette.muted,
                      fontSize: 9,
                      letterSpacing: 1.1,
                    ),
                  ),
                  Text(
                    '${milestone.date.year}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: palette.muted, fontSize: 9),
                  ),
                ],
              ),
            ),
          ),
          Column(
            children: <Widget>[
              const SizedBox(height: 22),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: muted ? palette.hairline : palette.gold,
                  shape: BoxShape.circle,
                ),
              ),
              if (!last)
                Expanded(child: Container(width: 1, color: palette.hairline)),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PaperCard(
                onTap: () {
                  unawaited(showMilestoneEditor(context, existing: milestone));
                },
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            milestone.title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  color: muted
                                      ? palette.ink.withValues(alpha: 0.8)
                                      : palette.ink,
                                ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Pill(
                          label: milestone.kind.label,
                          color: muted ? palette.muted : palette.ember,
                          background: muted ? palette.paper : palette.emberSoft,
                        ),
                      ],
                    ),
                    if (milestone.note.trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        milestone.note.trim(),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: palette.muted, height: 1.55),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      '$relative · ${formatFullDate(milestone.date)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: muted ? palette.muted : palette.ember,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
