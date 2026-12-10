import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/date/dates.dart';
import '../../core/date/life_math.dart';
import '../../core/format/formats.dart';
import '../../core/models/mood.dart';
import '../../core/models/reflection.dart';
import '../../core/models/settings.dart';
import '../../core/theme/still_palette.dart';
import '../../core/widgets/dialogs.dart';
import '../../core/widgets/layout.dart';
import '../../state/providers.dart';
import 'mood_style.dart';

Future<void> showDayEditor(BuildContext context, DateTime date) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) => DayEditorSheet(date: date),
  );
}

class DayEditorSheet extends ConsumerStatefulWidget {
  const DayEditorSheet({super.key, required this.date});

  final DateTime date;

  @override
  ConsumerState<DayEditorSheet> createState() => _DayEditorSheetState();
}

class _DayEditorSheetState extends ConsumerState<DayEditorSheet> {
  late final TextEditingController _noteController;
  late Mood? _mood;
  late bool _counted;
  late bool _hadEntry;
  bool _saving = false;

  String get _key => dateKey(widget.date);

  @override
  void initState() {
    super.initState();
    final Reflection? existing = ref
        .read(appDataProvider)
        .reflectionOn(widget.date);
    _hadEntry = existing != null && !existing.isEmpty;
    _noteController = TextEditingController(text: existing?.note ?? '');
    _mood = existing?.mood;
    _counted = existing?.counted ?? false;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final Settings settings = ref.watch(settingsProvider);
    final DateTime? birthdate = settings.birthdate;
    final String? lifeContext = birthdate == null
        ? null
        : 'Year ${LifeMath.lifeYearForDate(birthdate, widget.date) + 1} · '
              'week ${widget.date.difference(dateOnly(birthdate)).inDays ~/ 7 + 1}';

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Align(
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
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                formatLongDate(widget.date),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall,
                              ),
                              if (lifeContext != null) ...<Widget>[
                                const SizedBox(height: 4),
                                Text(
                                  lifeContext,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: palette.muted),
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _saving
                              ? null
                              : () => Navigator.of(context).pop(),
                          tooltip: 'Close',
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _noteController,
                      minLines: 3,
                      maxLines: 5,
                      maxLength: 280,
                      textCapitalization: TextCapitalization.sentences,
                      style: Theme.of(context).textTheme.bodyLarge,
                      decoration: const InputDecoration(
                        hintText: 'What made today count?',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 18),
                    const SectionLabel('Mood'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        for (final Mood mood in Mood.values)
                          ChoiceChip(
                            selected: _mood == mood,
                            onSelected: (bool selected) {
                              setState(() {
                                _mood = selected ? mood : null;
                              });
                            },
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                MoodDot(mood: mood),
                                const SizedBox(width: 7),
                                Text(mood.label),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    PaperCard(
                      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'This day counted',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'A small mark on your calendar.',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: palette.muted),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _counted,
                            onChanged: (bool value) {
                              setState(() {
                                _counted = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: FilledButton(
                            onPressed: _saving ? null : _save,
                            child: _saving
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(_counted ? 'Save this day' : 'Save'),
                          ),
                        ),
                        if (_hadEntry) ...<Widget>[
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: _saving ? null : _delete,
                            style: TextButton.styleFrom(
                              foregroundColor: palette.danger,
                            ),
                            child: const Text('Delete'),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Saving an empty entry removes it.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: palette.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
    });
    final Reflection reflection = Reflection(
      date: _key,
      note: _noteController.text.trim(),
      mood: _mood,
      counted: _counted,
      updatedAt: DateTime.now().toUtc(),
    );
    try {
      await ref.read(appDataProvider.notifier).saveReflection(reflection);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
      });
      showStillSnack(context, 'That could not be saved. Please try again.');
    }
  }

  Future<void> _delete() async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Delete this reflection?',
      message:
          'The note, mood and mark for ${formatFullDate(widget.date)} will be removed. This cannot be undone.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    setState(() {
      _saving = true;
    });
    try {
      await ref.read(appDataProvider.notifier).deleteReflection(_key);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
      });
      showStillSnack(context, 'That could not be deleted. Please try again.');
    }
  }
}
