import '../date/dates.dart';

/// The kind of moment a milestone represents. Labels are intentionally plain.
enum MilestoneKind {
  moment('Moment'),
  chapter('Chapter'),
  person('Person'),
  place('Place'),
  work('Work'),
  home('Home');

  const MilestoneKind(this.label);

  final String label;

  static MilestoneKind fromName(Object? name) {
    if (name is String) {
      for (final MilestoneKind kind in MilestoneKind.values) {
        if (kind.name == name) {
          return kind;
        }
      }
    }
    return MilestoneKind.moment;
  }
}

class Milestone {
  const Milestone({
    required this.id,
    required this.title,
    required this.date,
    this.kind = MilestoneKind.moment,
    this.note = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final DateTime date;
  final MilestoneKind kind;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get dateKeyValue => dateKey(date);

  Milestone copyWith({
    String? title,
    DateTime? date,
    MilestoneKind? kind,
    String? note,
    DateTime? updatedAt,
  }) {
    return Milestone(
      id: id,
      title: title ?? this.title,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      note: note ?? this.note,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'date': dateKey(date),
    'kind': kind.name,
    'note': note,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory Milestone.fromJson(Map<String, Object?> json) {
    final Object? id = json['id'];
    final Object? title = json['title'];
    final Object? rawDate = json['date'];
    final Object? note = json['note'];
    final Object? createdAt = json['createdAt'];
    final Object? updatedAt = json['updatedAt'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('Milestone id is missing.');
    }
    if (title is! String || title.trim().isEmpty) {
      throw FormatException('Milestone $id has no title.');
    }
    if (rawDate is! String) {
      throw FormatException('Milestone $id has no date.');
    }
    if (note != null && note is! String) {
      throw FormatException('Milestone $id has an invalid note.');
    }
    final DateTime date = parseDateKey(rawDate);
    final DateTime? created = createdAt is String
        ? DateTime.tryParse(createdAt)
        : null;
    final DateTime? updated = updatedAt is String
        ? DateTime.tryParse(updatedAt)
        : null;
    if (created == null || updated == null) {
      throw FormatException('Milestone $id has invalid timestamps.');
    }
    return Milestone(
      id: id,
      title: title.trim(),
      date: dateOnly(date),
      kind: MilestoneKind.fromName(json['kind']),
      note: note as String? ?? '',
      createdAt: created.toUtc(),
      updatedAt: updated.toUtc(),
    );
  }
}
