import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/date/dates.dart';
import '../../core/date/life_math.dart';
import '../../core/format/formats.dart';
import '../../core/models/app_snapshot.dart';
import '../../core/models/settings.dart';
import '../../core/theme/still_palette.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/layout.dart';
import '../../data/backup_codec.dart';
import '../../services/reminders/reminder_service_base.dart';
import '../../state/providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  double? _horizonDraft;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final Settings settings = ref.watch(settingsProvider);
    final AppSnapshot data = ref.watch(appDataProvider);
    final ReminderService reminders = ref.watch(reminderServiceProvider);
    final String version = ref.watch(appVersionProvider);
    final DateTime today = todayDate();
    final int minimumHorizon = settings.birthdate == null
        ? Settings.minHorizonYears
        : LifeMath.minimumHorizonYears(
            birthdate: settings.birthdate!,
            today: today,
          );
    final double horizon = (_horizonDraft ?? settings.horizonYears.toDouble())
        .clamp(minimumHorizon.toDouble(), Settings.maxHorizonYears.toDouble())
        .toDouble();

    return SingleChildScrollView(
      child: PageContainer(
        maxWidth: 860,
        padding: EdgeInsets.fromLTRB(
          pageGutter(context),
          34,
          pageGutter(context),
          56,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Settings',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: palette.muted, letterSpacing: 1.6),
            ),
            const SizedBox(height: 8),
            Text(
              'Keep it yours.',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Your birthdate, your horizon, your data. Nothing leaves this '
              'device unless you export it.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: palette.muted),
            ),
            const SizedBox(height: 34),

            _SettingsSection(
              title: 'You',
              children: <Widget>[
                _SettingRow(
                  title: 'Birthdate',
                  subtitle: settings.birthdate == null
                      ? 'Not set'
                      : formatFullDate(settings.birthdate!),
                  onTap: () {
                    unawaited(_pickBirthdate(settings));
                  },
                ),
                Hairline(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'Horizon',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          Text(
                            '${horizon.round()} years',
                            style: TextStyle(
                              fontFamily: 'Fraunces',
                              fontSize: 19,
                              height: 1,
                              fontWeight: FontWeight.w500,
                              color: palette.ember,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        settings.birthdate == null
                            ? 'Set your birthdate to adjust the horizon.'
                            : 'A frame for the count, not a prediction.',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: palette.muted, fontSize: 11),
                      ),
                      Slider(
                        value: horizon,
                        min: minimumHorizon.toDouble(),
                        max: Settings.maxHorizonYears.toDouble(),
                        divisions: Settings.maxHorizonYears - minimumHorizon,
                        label: '${horizon.round()}',
                        onChanged: settings.birthdate == null
                            ? null
                            : (double value) {
                                setState(() {
                                  _horizonDraft = value;
                                });
                              },
                        onChangeEnd: settings.birthdate == null
                            ? null
                            : (double value) {
                                unawaited(_saveHorizon(value.round()));
                              },
                      ),
                      if (settings.birthdate != null &&
                          settings.horizonYears < minimumHorizon)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            'You have already reached this horizon. Raise it to '
                            'at least $minimumHorizon years.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: palette.ember),
                          ),
                        ),
                    ],
                  ),
                ),
                Hairline(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Appearance',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<ThemeMode>(
                        segments: const <ButtonSegment<ThemeMode>>[
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            label: Text('System'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            label: Text('Light'),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                          ),
                        ],
                        selected: <ThemeMode>{settings.themeMode},
                        onSelectionChanged: (Set<ThemeMode> values) {
                          unawaited(
                            _update(settings.copyWith(themeMode: values.first)),
                          );
                        },
                        showSelectedIcon: false,
                      ),
                    ],
                  ),
                ),
                Hairline(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Weeks begin on',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<WeekStart>(
                        segments: <ButtonSegment<WeekStart>>[
                          for (final WeekStart start in WeekStart.values)
                            ButtonSegment<WeekStart>(
                              value: start,
                              label: Text(start.label),
                            ),
                        ],
                        selected: <WeekStart>{settings.weekStart},
                        onSelectionChanged: (Set<WeekStart> values) {
                          unawaited(
                            _update(settings.copyWith(weekStart: values.first)),
                          );
                        },
                        showSelectedIcon: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),
            _SettingsSection(
              title: 'Today',
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Marks and milestones',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        settings.todayMarksMode == TodayMarksMode.nearest
                            ? 'The closest mark behind, and the closest '
                                  'milestone ahead.'
                            : 'A different memory behind, and a milestone '
                                  'ahead, each day.',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: palette.muted, fontSize: 11),
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<TodayMarksMode>(
                        segments: <ButtonSegment<TodayMarksMode>>[
                          for (final TodayMarksMode mode
                              in TodayMarksMode.values)
                            ButtonSegment<TodayMarksMode>(
                              value: mode,
                              label: Text(mode.label),
                            ),
                        ],
                        selected: <TodayMarksMode>{settings.todayMarksMode},
                        onSelectionChanged: (Set<TodayMarksMode> values) {
                          unawaited(
                            _update(
                              settings.copyWith(todayMarksMode: values.first),
                            ),
                          );
                        },
                        showSelectedIcon: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),
            _SettingsSection(
              title: 'Reminders',
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              reminders.supportsScheduledNotifications
                                  ? 'A quiet daily nudge'
                                  : 'An in-app nudge',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _reminderNote(reminders),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: palette.muted,
                                    fontSize: 11,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: settings.reminderEnabled,
                        onChanged:
                            _busy ||
                                (reminders.supportsScheduledNotifications &&
                                    !reminders.isReady)
                            ? null
                            : (bool value) {
                                unawaited(_toggleReminder(value));
                              },
                      ),
                    ],
                  ),
                ),
                if (settings.reminderEnabled) ...<Widget>[
                  Hairline(),
                  _SettingRow(
                    title: 'Remind me at',
                    subtitle: formatTime(settings.reminderMinutes),
                    trailing: Icon(Icons.schedule, color: palette.muted),
                    onTap: () {
                      unawaited(_pickReminderTime(settings));
                    },
                  ),
                ],
              ],
            ),

            const SizedBox(height: 26),
            _SettingsSection(
              title: 'Your data',
              children: <Widget>[
                _SettingRow(
                  title: 'Export a backup',
                  subtitle: settings.lastBackupAt == null
                      ? 'A single JSON file you own'
                      : 'Last exported '
                            '${formatFullDate(settings.lastBackupAt!.toLocal())}',
                  trailing: Icon(Icons.arrow_outward, color: palette.muted),
                  onTap: _busy ? null : () => unawaited(_export()),
                ),
                Hairline(),
                _SettingRow(
                  title: 'Import a backup',
                  subtitle: 'Merge or replace from a Stillliving file',
                  trailing: Icon(
                    Icons.file_download_outlined,
                    color: palette.muted,
                  ),
                  onTap: _busy ? null : () => unawaited(_import()),
                ),
                Hairline(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: StatBlock(
                          value: '${data.reflections.length}',
                          label: 'Reflections',
                        ),
                      ),
                      Expanded(
                        child: StatBlock(
                          value: '${data.countedDayCount}',
                          label: 'Days marked',
                        ),
                      ),
                      Expanded(
                        child: StatBlock(
                          value: '${data.milestones.length}',
                          label: 'Milestones',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),
            _SettingsSection(
              title: 'About',
              children: <Widget>[
                _SettingRow(
                  title: 'Stillliving',
                  subtitle: 'Still here. Still counting.',
                  trailing: Text(
                    version,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: palette.muted),
                  ),
                ),
                Hairline(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 15, 18, 16),
                  child: Text(
                    'No accounts, no analytics, no cloud. Typefaces: Fraunces '
                    'and Instrument Sans, both under the SIL Open Font License. '
                    'This is a frame for reflection, not medical or financial '
                    'advice.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: palette.muted, height: 1.6),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),
            Center(
              child: TextButton(
                onPressed: _busy ? null : () => unawaited(_reset()),
                style: TextButton.styleFrom(foregroundColor: palette.danger),
                child: const Text('Reset everything'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  String _reminderNote(ReminderService reminders) {
    if (reminders.supportsScheduledNotifications && !reminders.isReady) {
      return 'Notifications are unavailable on this system. Stillliving will '
          'keep an in-app nudge instead.';
    }
    if (!reminders.supportsScheduledNotifications) {
      return 'On the web, Stillliving can only nudge you while a tab is open.';
    }
    if (kIsWeb) {
      return 'Scheduled notifications are not available here.';
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.windows:
        return 'Queued 30 days ahead. Open the app now and then to refill.';
      case TargetPlatform.linux:
        return 'Delivered while Stillliving is running.';
      case TargetPlatform.android:
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return 'Once a day, at the time you choose.';
      case TargetPlatform.fuchsia:
        return 'Once a day, at the time you choose.';
    }
  }

  Future<void> _pickBirthdate(Settings settings) async {
    final DateTime now = DateTime.now();
    final DateTime current =
        settings.birthdate ?? DateTime.utc(now.year - 30, now.month, now.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(current.year, current.month, current.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Select your birthdate',
    );
    if (picked == null || !mounted) {
      return;
    }
    final DateTime nextBirthdate = dateOnly(picked);
    final int minimum = LifeMath.minimumHorizonYears(
      birthdate: nextBirthdate,
      today: todayDate(),
    );
    if (settings.horizonYears < minimum) {
      setState(() {
        _horizonDraft = null;
      });
      showStillSnack(
        context,
        'You have already reached this horizon. Raise it to at least '
        '$minimum years first.',
      );
      return;
    }
    await _update(settings.copyWith(birthdate: nextBirthdate));
  }

  Future<void> _saveHorizon(int value) async {
    final Settings settings = ref.read(settingsProvider);
    final DateTime? birthdate = settings.birthdate;
    final int minimum = birthdate == null
        ? Settings.minHorizonYears
        : LifeMath.minimumHorizonYears(
            birthdate: birthdate,
            today: todayDate(),
          );
    final int next = value < minimum ? minimum : value;
    if (next == settings.horizonYears) {
      setState(() {
        _horizonDraft = null;
      });
      return;
    }
    final bool ok = await _update(
      settings.copyWith(horizonYears: next),
      resetHorizonDraft: true,
    );
    if (!ok && mounted) {
      setState(() {
        _horizonDraft = null;
      });
    }
  }

  Future<void> _toggleReminder(bool value) async {
    final Settings settings = ref.read(settingsProvider);
    final ReminderService reminders = ref.read(reminderServiceProvider);
    if (value && !settings.reminderEnabled) {
      final bool granted = await reminders.requestPermission();
      if (!granted) {
        if (!mounted) {
          return;
        }
        showStillSnack(
          context,
          'Notifications are blocked. Allow them in your system settings '
          'and try again.',
        );
        return;
      }
    }
    final bool ok = await _update(settings.copyWith(reminderEnabled: value));
    if (!ok) {
      return;
    }
  }

  Future<void> _pickReminderTime(Settings settings) async {
    final int minutes = settings.reminderMinutes;
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      helpText: 'When should Stillliving nudge you?',
    );
    if (picked == null || !mounted) {
      return;
    }
    final int next = picked.hour * 60 + picked.minute;
    if (next == minutes) {
      return;
    }
    final bool ok = await _update(settings.copyWith(reminderMinutes: next));
    if (!ok) {
      return;
    }
  }

  Future<void> _export() async {
    setState(() {
      _busy = true;
    });
    try {
      final Uri? uri = await ref.read(appDataProvider.notifier).exportBackup();
      if (!mounted) {
        return;
      }
      if (uri != null) {
        showStillSnack(context, 'Backup ready: ${uri.pathSegments.last}');
      }
    } on BackupFormatException catch (error) {
      if (mounted) {
        showStillSnack(context, error.message);
      }
    } on Object {
      if (mounted) {
        showStillSnack(context, 'That backup could not be written.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _import() async {
    setState(() {
      _busy = true;
    });
    BackupPayload? payload;
    try {
      payload = await ref.read(appDataProvider.notifier).pickBackup();
    } on BackupFormatException catch (error) {
      if (mounted) {
        showStillSnack(context, error.message);
      }
    } on Object {
      if (mounted) {
        showStillSnack(context, 'That file could not be read.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
    if (payload == null || !mounted) {
      return;
    }
    final _ImportChoice? choice = await _askImportChoice(payload);
    if (choice == null || !mounted) {
      return;
    }
    setState(() {
      _busy = true;
    });
    try {
      await ref
          .read(appDataProvider.notifier)
          .applyImport(
            payload.snapshot,
            replace: choice == _ImportChoice.replace,
          );
      if (mounted) {
        showStillSnack(
          context,
          choice == _ImportChoice.replace
              ? 'Backup restored.'
              : 'Backup merged with your current data.',
        );
      }
    } on Object {
      if (mounted) {
        showStillSnack(context, 'The backup could not be applied.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<_ImportChoice?> _askImportChoice(BackupPayload payload) {
    final StillPalette palette = context.still;
    return showDialog<_ImportChoice>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Import this backup?'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Exported ${formatFullDate(payload.exportedAt.toLocal())} '
                  'from Stillliving ${payload.appVersion}.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: palette.muted),
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: StatBlock(
                        value: '${payload.reflectionCount}',
                        label: 'Reflections',
                      ),
                    ),
                    Expanded(
                      child: StatBlock(
                        value: '${payload.countedCount}',
                        label: 'Days marked',
                      ),
                    ),
                    Expanded(
                      child: StatBlock(
                        value: '${payload.milestoneCount}',
                        label: 'Milestones',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Merge keeps your current settings and adds newer entries. '
                  'Replace overwrites everything, including your birthdate and '
                  'horizon.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: palette.muted),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_ImportChoice.merge),
              child: const Text('Merge'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_ImportChoice.replace),
              child: const Text('Replace all'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _reset() async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Reset everything?',
      message:
          'This removes your birthdate, horizon, reflections and milestones '
          'from this device. Export a backup first if you might want them '
          'back. This cannot be undone.',
      confirmLabel: 'Reset',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final bool again = await showConfirmDialog(
      context,
      title: 'One last check',
      message:
          'Stillliving will return to its first screen with no data. Continue?',
      confirmLabel: 'Reset everything',
      destructive: true,
    );
    if (!again || !mounted) {
      return;
    }
    setState(() {
      _busy = true;
    });
    try {
      await ref.read(appDataProvider.notifier).resetEverything();
    } on Object {
      if (mounted) {
        setState(() {
          _busy = false;
        });
        showStillSnack(context, 'Could not reset. Please try again.');
      }
    }
  }

  Future<bool> _update(Settings next, {bool resetHorizonDraft = false}) async {
    final bool wasBusy = _busy;
    setState(() {
      _busy = true;
    });
    try {
      await ref.read(appDataProvider.notifier).updateSettings(next);
      if (mounted && resetHorizonDraft) {
        setState(() {
          _horizonDraft = null;
        });
      }
      return true;
    } on Object {
      if (mounted) {
        showStillSnack(context, 'That setting could not be saved.');
      }
      return false;
    } finally {
      if (mounted) {
        setState(() {
          _busy = wasBusy;
        });
      }
    }
  }
}

enum _ImportChoice { merge, replace }

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 10),
          child: SectionLabel(title),
        ),
        PaperCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final Widget content = Padding(
      padding: const EdgeInsets.fromLTRB(18, 15, 14, 15),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: palette.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 12),
            trailing!,
          ],
        ],
      ),
    );
    if (onTap == null) {
      return content;
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: content,
    );
  }
}
