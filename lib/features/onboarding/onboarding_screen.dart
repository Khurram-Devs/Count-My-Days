import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/date/dates.dart';
import '../../core/date/life_math.dart';
import '../../core/format/formats.dart';
import '../../core/models/settings.dart';
import '../../core/theme/still_palette.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/layout.dart';
import '../../state/providers.dart';

/// Two quiet steps: why the app exists, then the single fact it needs.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  DateTime? _birthdate;
  double _horizon = Settings.defaultHorizonYears.toDouble();
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final DateTime? birthdate = _birthdate;
    final int minimumHorizon = birthdate == null
        ? Settings.minHorizonYears
        : LifeMath.minimumHorizonYears(
            birthdate: birthdate,
            today: todayDate(),
          );
    final int horizon = _horizon
        .round()
        .clamp(minimumHorizon, Settings.maxHorizonYears)
        .toInt();
    final LifeStats? preview = birthdate == null
        ? null
        : LifeMath.compute(
            birthdate: birthdate,
            horizonYears: horizon,
            today: todayDate(),
          );

    return Scaffold(
      body: SafeArea(
        child: PageContainer(
          maxWidth: 1040,
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width < 640 ? 22 : 48,
            vertical: 22,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const BrandWordmark(size: 19),
                  const Spacer(),
                  Text(
                    'A quiet life calendar',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: palette.muted, letterSpacing: 0.3),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 320),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: _step == 0
                            ? _welcome(context, palette)
                            : _details(
                                context,
                                palette,
                                preview: preview,
                                horizon: horizon,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              Text(
                'Private by design · Everything stays on this device',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: palette.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _welcome(BuildContext context, StillPalette palette) {
    return Column(
      key: const ValueKey<String>('welcome'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const TallyMark(size: 58),
        const SizedBox(height: 30),
        Text(
          'Still here.\nStill counting.',
          style: TextStyle(
            fontFamily: 'Fraunces',
            fontSize: MediaQuery.sizeOf(context).width < 520 ? 54 : 72,
            height: 0.98,
            letterSpacing: -1.6,
            fontWeight: FontWeight.w400,
            fontVariations: const <FontVariation>[FontVariation('wght', 400)],
            color: palette.ink,
          ),
        ),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Text(
            'Stillliving is a memento mori for ordinary days. One square for '
            'every week, one line for the days that counted. No streaks, no '
            'scores. Just a clear view of a finite, precious life.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: palette.muted, height: 1.65),
          ),
        ),
        const SizedBox(height: 30),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const <Widget>[
            Pill(label: 'Days remaining', icon: Icons.hourglass_bottom),
            Pill(label: 'Life in weeks', icon: Icons.grid_view_outlined),
            Pill(label: 'Daily reflections', icon: Icons.edit_outlined),
          ],
        ),
        const SizedBox(height: 38),
        FilledButton(
          onPressed: () {
            setState(() {
              _step = 1;
            });
          },
          child: const Text('Begin'),
        ),
      ],
    );
  }

  Widget _details(
    BuildContext context,
    StillPalette palette, {
    required LifeStats? preview,
    required int horizon,
  }) {
    final DateTime? birthdate = _birthdate;
    final int minimumHorizon = birthdate == null
        ? Settings.minHorizonYears
        : LifeMath.minimumHorizonYears(
            birthdate: birthdate,
            today: todayDate(),
          );
    return Column(
      key: const ValueKey<String>('details'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SectionLabel('One question first'),
        const SizedBox(height: 12),
        Text(
          'When did you begin?',
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'Stillliving uses only your birthdate to count the days. It never '
            'leaves this device and you can change it later.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: palette.muted),
          ),
        ),
        const SizedBox(height: 26),
        PaperCard(
          onTap: _pickBirthdate,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.emberSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cake_outlined,
                  size: 19,
                  color: palette.ember,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Birthdate',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: palette.muted, letterSpacing: 1.1),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _birthdate == null
                          ? 'Choose a date'
                          : formatFullDate(_birthdate!),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: palette.muted),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SectionLabel('Your horizon'),
                  const SizedBox(height: 7),
                  Text(
                    '$horizon years',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
            Text(
              'A frame, not a prediction',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: palette.muted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Slider(
          value: horizon.toDouble(),
          min: minimumHorizon.toDouble(),
          max: Settings.maxHorizonYears.toDouble(),
          divisions: Settings.maxHorizonYears - minimumHorizon,
          label: '$horizon',
          onChanged: birthdate == null
              ? null
              : (double value) {
                  setState(() {
                    _horizon = value;
                  });
                },
        ),
        Text(
          birthdate == null
              ? 'Choose a birthdate first.'
              : 'Most people start with 75. Raise it if you intend to stay '
                    'longer.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: palette.muted),
        ),
        if (preview != null) ...<Widget>[
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.emberSoft.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Text(
                  formatNumber(preview.daysRemaining),
                  style: TextStyle(
                    fontFamily: 'Fraunces',
                    fontSize: 34,
                    height: 1,
                    letterSpacing: -0.6,
                    fontWeight: FontWeight.w500,
                    fontVariations: const <FontVariation>[
                      FontVariation('wght', 500),
                    ],
                    color: palette.ember,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'days ahead on a $horizon-year horizon. '
                    '${formatNumber(preview.daysLived)} already lived.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: palette.ink),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 30),
        Row(
          children: <Widget>[
            FilledButton(
              onPressed: _birthdate == null || _saving ? null : _finish,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Enter Stillliving'),
            ),
            const SizedBox(width: 10),
            TextButton(
              onPressed: _saving
                  ? null
                  : () {
                      setState(() {
                        _step = 0;
                      });
                    },
              child: const Text('Back'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'You can change your birthdate and horizon any time in Settings.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: palette.muted),
        ),
      ],
    );
  }

  Future<void> _pickBirthdate() async {
    final DateTime now = DateTime.now();
    final DateTime initial =
        _birthdate ?? DateTime.utc(now.year - 30, now.month, now.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Select your birthdate',
    );
    if (picked == null) {
      return;
    }
    final DateTime nextBirthdate = dateOnly(picked);
    final int minimum = LifeMath.minimumHorizonYears(
      birthdate: nextBirthdate,
      today: todayDate(),
    );
    setState(() {
      _birthdate = nextBirthdate;
      if (_horizon < minimum) {
        _horizon = minimum.toDouble();
      }
    });
  }

  Future<void> _finish() async {
    final DateTime? birthdate = _birthdate;
    if (birthdate == null) {
      return;
    }
    final int minimum = LifeMath.minimumHorizonYears(
      birthdate: birthdate,
      today: todayDate(),
    );
    final int horizon = _horizon
        .round()
        .clamp(minimum, Settings.maxHorizonYears)
        .toInt();
    setState(() {
      _saving = true;
    });
    try {
      await ref
          .read(appDataProvider.notifier)
          .completeOnboarding(birthdate: birthdate, horizonYears: horizon);
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
      });
      showStillSnack(
        context,
        'Could not save your birthdate. Please try again.',
      );
    }
  }
}
