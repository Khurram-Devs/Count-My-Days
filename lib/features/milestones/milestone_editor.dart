import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/date/dates.dart';
import '../../core/format/formats.dart';
import '../../core/models/milestone.dart';
import '../../core/theme/still_palette.dart';
import '../../core/widgets/dialogs.dart';
import '../../state/providers.dart';

Future<void> showMilestoneEditor(
  BuildContext context, {
  Milestone? existing,
}) async {
  await showDialog<void>(
    context: context,
    builder: (BuildContext context) =>
        MilestoneEditorDialog(existing: existing),
  );
}

class MilestoneEditorDialog extends ConsumerStatefulWidget {
  const MilestoneEditorDialog({super.key, this.existing});

  final Milestone? existing;

  @override
  ConsumerState<MilestoneEditorDialog> createState() =>
      _MilestoneEditorDialogState();
}

class _MilestoneEditorDialogState extends ConsumerState<MilestoneEditorDialog> {
  late final TextEditingController _title;
  late final TextEditingController _note;
  late DateTime _date;
  late MilestoneKind _kind;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final Milestone? existing = widget.existing;
    _title = TextEditingController(text: existing?.title ?? '');
    _note = TextEditingController(text: existing?.note ?? '');
    _date = existing?.date ?? ref.read(todayProvider);
    _kind = existing?.kind ?? MilestoneKind.moment;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final bool editing = widget.existing != null;
    return AlertDialog(
      title: Text(editing ? 'Edit milestone' : 'Add a milestone'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _title,
                autofocus: true,
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: 'Title',
                  hintText: 'A moment worth keeping',
                  counterText: '',
                  errorText: _error,
                ),
                onChanged: (_) {
                  if (_error != null) {
                    setState(() {
                      _error = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(10),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    suffixIcon: Icon(Icons.calendar_today_outlined, size: 17),
                  ),
                  child: Text(formatFullDate(_date)),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<MilestoneKind>(
                initialValue: _kind,
                decoration: const InputDecoration(labelText: 'Kind'),
                items: <DropdownMenuItem<MilestoneKind>>[
                  for (final MilestoneKind kind in MilestoneKind.values)
                    DropdownMenuItem<MilestoneKind>(
                      value: kind,
                      child: Text(kind.label),
                    ),
                ],
                onChanged: (MilestoneKind? value) {
                  if (value != null) {
                    setState(() {
                      _kind = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _note,
                minLines: 2,
                maxLines: 4,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  counterText: '',
                ),
              ),
            ],
          ),
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: <Widget>[
        if (editing)
          TextButton(
            onPressed: _saving ? null : _delete,
            style: TextButton.styleFrom(foregroundColor: palette.danger),
            child: const Text('Delete'),
          )
        else
          const SizedBox.shrink(),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextButton(
              onPressed: _saving ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 4),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(editing ? 'Save' : 'Add'),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final DateTime today = ref.read(todayProvider);
    final DateTime initial = DateTime(_date.year, _date.month, _date.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(DateTime(today.year, today.month, today.day))
          ? DateTime(today.year, today.month, today.day)
          : initial,
      firstDate: DateTime(1900),
      lastDate: DateTime(today.year + 150, 12, 31),
      helpText: 'When did it happen?',
    );
    if (picked != null) {
      setState(() {
        _date = dateOnly(picked);
      });
    }
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    if (title.isEmpty) {
      setState(() {
        _error = 'Give this moment a name.';
      });
      return;
    }
    setState(() {
      _saving = true;
    });
    final DateTime now = DateTime.now().toUtc();
    final Milestone milestone = Milestone(
      id:
          widget.existing?.id ??
          'm-${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}',
      title: title,
      date: _date,
      kind: _kind,
      note: _note.text.trim(),
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );
    try {
      await ref.read(appDataProvider.notifier).saveMilestone(milestone);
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
      showStillSnack(context, 'That milestone could not be saved.');
    }
  }

  Future<void> _delete() async {
    final Milestone? existing = widget.existing;
    if (existing == null) {
      return;
    }
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Delete this milestone?',
      message:
          '“${existing.title}” will be removed from your timeline. This cannot be undone.',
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
      await ref.read(appDataProvider.notifier).deleteMilestone(existing.id);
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
      showStillSnack(context, 'That milestone could not be deleted.');
    }
  }
}
