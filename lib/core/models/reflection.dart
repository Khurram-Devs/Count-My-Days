import '../date/dates.dart';
import 'mood.dart';

/// One day's reflection. [date] is a `yyyy-MM-dd` key and also the record key.
class Reflection {
  const Reflection({
    required this.date,
    this.note = '',
    this.mood,
    this.counted = false,
    required this.updatedAt,
  });

  final String date;
  final String note;
  final Mood? mood;
  final bool counted;
  final DateTime updatedAt;

  bool get isEmpty => note.trim().isEmpty && mood == null && !counted;

  Reflection copyWith({
    String? note,
    Mood? mood,
    bool clearMood = false,
    bool? counted,
    DateTime? updatedAt,
  }) {
    return Reflection(
      date: date,
      note: note ?? this.note,
      mood: clearMood ? null : mood ?? this.mood,
      counted: counted ?? this.counted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'date': date,
    'note': note,
    'mood': mood?.value,
    'counted': counted,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  factory Reflection.fromJson(Map<String, Object?> json) {
    final Object? rawDate = json['date'];
    if (rawDate is! String) {
      throw const FormatException('Reflection date must be a string.');
    }
    parseDateKey(rawDate); // validates the calendar date
    final Object? rawNote = json['note'];
    final Object? rawMood = json['mood'];
    final Object? rawCounted = json['counted'];
    final Object? rawUpdated = json['updatedAt'];
    if (rawNote != null && rawNote is! String) {
      throw FormatException('Reflection note for $rawDate must be a string.');
    }
    if (rawMood != null && Mood.fromValue(rawMood) == null) {
      throw FormatException('Reflection mood for $rawDate is invalid.');
    }
    if (rawCounted != null && rawCounted is! bool) {
      throw FormatException('Reflection counted for $rawDate must be a bool.');
    }
    final DateTime? updated = rawUpdated is String
        ? DateTime.tryParse(rawUpdated)
        : null;
    if (updated == null) {
      throw FormatException('Reflection updatedAt for $rawDate is invalid.');
    }
    return Reflection(
      date: rawDate,
      note: rawNote as String? ?? '',
      mood: Mood.fromValue(rawMood),
      counted: rawCounted as bool? ?? false,
      updatedAt: updated.toUtc(),
    );
  }
}
