import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/date/life_math.dart';
import '../../core/format/formats.dart';
import '../../core/models/settings.dart';
import '../../core/theme/still_palette.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/layout.dart';
import '../../state/providers.dart';

Future<void> showInsightsSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) => const InsightsSheet(),
  );
}

class InsightsSheet extends ConsumerWidget {
  const InsightsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StillPalette palette = context.still;
    final LifeStats? stats = ref.watch(lifeStatsProvider);
    final Settings settings = ref.watch(settingsProvider);
    final int marked = ref.watch(appDataProvider).countedDayCount;
    final int milestoneCount = ref.watch(milestonesProvider).length;
    if (stats == null) {
      return const SizedBox.shrink();
    }
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 720, maxHeight: maxHeight),
        child: Material(
          color: palette.paper,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
              child: Column(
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
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            BrandWordmark(size: 18),
                            SizedBox(height: 10),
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
                  Text(
                    'Life in numbers',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  const SizedBox(height: 22),
                  _InsightGrid(
                    stats: stats,
                    marked: marked,
                    milestones: milestoneCount,
                  ),
                  const SizedBox(height: 22),
                  Hairline(),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 18,
                    runSpacing: 8,
                    children: <Widget>[
                      _Footnote(
                        label: 'Horizon ends',
                        value: formatFullDate(stats.endDate),
                      ),
                      _Footnote(
                        label: 'Birthdate',
                        value: formatFullDate(stats.birthdate),
                      ),
                      _Footnote(
                        label: 'Horizon',
                        value: plural(settings.horizonYears, 'year'),
                      ),
                    ],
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

class _InsightGrid extends StatelessWidget {
  const _InsightGrid({
    required this.stats,
    required this.marked,
    required this.milestones,
  });

  final LifeStats stats;
  final int marked;
  final int milestones;

  @override
  Widget build(BuildContext context) {
    final List<Widget> tiles = <Widget>[
      _InsightTile(value: formatNumber(stats.daysLived), label: 'Days lived'),
      _InsightTile(
        value: formatNumber(stats.daysRemaining),
        label: 'Days remaining',
        accent: true,
      ),
      _InsightTile(value: formatNumber(stats.weeksLived), label: 'Weeks lived'),
      _InsightTile(
        value: formatNumber(stats.weeksRemaining),
        label: 'Weeks remaining',
      ),
      _InsightTile(
        value: percentLabel(stats.percentLived),
        label: 'Life lived',
      ),
      _InsightTile(
        value: formatShortDate(stats.nextBirthday),
        label: stats.isBirthday ? 'Birthday today' : 'Next birthday',
        caption: stats.isBirthday
            ? 'Happy birthday.'
            : relativeDays(stats.daysUntilNextBirthday),
      ),
      _InsightTile(value: formatNumber(marked), label: 'Days marked'),
      _InsightTile(value: formatNumber(milestones), label: 'Milestones'),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double gap = 12;
        final double width = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            for (final Widget tile in tiles)
              SizedBox(width: width, child: tile),
          ],
        );
      },
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({
    required this.value,
    required this.label,
    this.caption,
    this.accent = false,
  });

  final String value;
  final String label;
  final String? caption;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Fraunces',
              fontSize: 25,
              height: 1.1,
              fontWeight: FontWeight.w500,
              fontVariations: const <FontVariation>[FontVariation('wght', 500)],
              color: accent ? palette.ember : palette.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: palette.muted,
              fontSize: 10,
              letterSpacing: 1.2,
            ),
          ),
          if (caption != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              caption!,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: palette.muted),
            ),
          ],
        ],
      ),
    );
  }
}

class _Footnote extends StatelessWidget {
  const _Footnote({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: palette.muted, fontSize: 9, letterSpacing: 1.1),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: palette.ink),
        ),
      ],
    );
  }
}
