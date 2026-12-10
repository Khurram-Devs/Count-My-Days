import 'dart:convert';

import '../core/date/dates.dart';
import '../core/models/app_snapshot.dart';
import '../core/models/milestone.dart';
import '../core/models/reflection.dart';
import '../core/models/settings.dart';

/// Raised when a backup file cannot be trusted.
class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}

class BackupPayload {
  const BackupPayload({
    required this.snapshot,
    required this.appVersion,
    required this.exportedAt,
    required this.schemaVersion,
  });

  final AppSnapshot snapshot;
  final String appVersion;
  final DateTime exportedAt;
  final int schemaVersion;

  int get reflectionCount => snapshot.reflections.length;

  int get countedCount => snapshot.countedDayCount;

  int get milestoneCount => snapshot.milestones.length;

  DateTime? get firstEntry {
    DateTime? earliest;
    for (final Reflection reflection in snapshot.reflections.values) {
      final DateTime date = parseDateKey(reflection.date);
      if (earliest == null || date.isBefore(earliest)) {
        earliest = date;
      }
    }
    for (final Milestone milestone in snapshot.milestones) {
      if (earliest == null || milestone.date.isBefore(earliest)) {
        earliest = milestone.date;
      }
    }
    return earliest;
  }

  DateTime? get lastEntry {
    DateTime? latest;
    for (final Reflection reflection in snapshot.reflections.values) {
      final DateTime date = parseDateKey(reflection.date);
      if (latest == null || date.isAfter(latest)) {
        latest = date;
      }
    }
    for (final Milestone milestone in snapshot.milestones) {
      if (latest == null || milestone.date.isAfter(latest)) {
        latest = milestone.date;
      }
    }
    return latest;
  }
}

/// Encodes and validates Stillliving's versioned JSON backup format.
abstract final class BackupCodec {
  static const String appId = 'stillliving';
  static const int schemaVersion = 1;
  static const int maxBytes = 10 * 1024 * 1024;
  static const int maxReflections = 200000;
  static const int maxMilestones = 20000;

  static String encode({
    required AppSnapshot snapshot,
    required String appVersion,
    DateTime? exportedAt,
  }) {
    final DateTime stamp = (exportedAt ?? DateTime.now()).toUtc();
    final List<Reflection> reflections = snapshot.reflections.values.toList()
      ..sort((Reflection a, Reflection b) => a.date.compareTo(b.date));
    final Map<String, Object?> document = <String, Object?>{
      'app': appId,
      'schemaVersion': schemaVersion,
      'exportedAt': stamp.toIso8601String(),
      'appVersion': appVersion,
      'settings': snapshot.settings.toJson(),
      'reflections': reflections
          .map((Reflection value) => value.toJson())
          .toList(growable: false),
      'milestones': snapshot.milestones
          .map((Milestone value) => value.toJson())
          .toList(growable: false),
    };
    return const JsonEncoder.withIndent('  ').convert(document);
  }

  /// Parses and strictly validates a backup. Throws [BackupFormatException]
  /// with a human-readable reason on any malformed field.
  static BackupPayload parse(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw const BackupFormatException('This file is not valid JSON.');
    }
    try {
      return _parseDocument(decoded);
    } on FormatException catch (error) {
      throw BackupFormatException(error.message);
    }
  }

  static BackupPayload _parseDocument(Object? decoded) {
    final Map<String, Object?> document = _asMap(decoded, 'backup');
    if (document['app'] != appId) {
      throw const FormatException('This is not a Stillliving backup.');
    }
    final Object? version = document['schemaVersion'];
    if (version != schemaVersion) {
      throw const FormatException(
        'This backup uses a newer format than this version of Stillliving.',
      );
    }
    final Object? rawExported = document['exportedAt'];
    final DateTime? exported = rawExported is String
        ? DateTime.tryParse(rawExported)
        : null;
    if (exported == null) {
      throw const FormatException('The backup has no export timestamp.');
    }
    final Object? appVersion = document['appVersion'];
    final Settings settings = Settings.fromJson(
      _asMap(document['settings'], 'settings'),
    );

    final List<Object?> reflectionItems = _asList(
      document['reflections'],
      'reflections',
    );
    if (reflectionItems.length > maxReflections) {
      throw const FormatException('This backup has too many reflections.');
    }
    final Map<String, Reflection> reflections = <String, Reflection>{};
    for (final Object? item in reflectionItems) {
      final Reflection reflection = Reflection.fromJson(
        _asMap(item, 'reflection'),
      );
      final String canonical = dateKey(parseDateKey(reflection.date));
      if (canonical != reflection.date) {
        throw FormatException(
          'Reflection date ${reflection.date} is not a valid date key.',
        );
      }
      if (reflection.note.length > 4000) {
        throw FormatException(
          'A reflection note is too long (${reflection.date}).',
        );
      }
      reflections[reflection.date] = reflection;
    }

    final List<Object?> milestoneItems = _asList(
      document['milestones'],
      'milestones',
    );
    if (milestoneItems.length > maxMilestones) {
      throw const FormatException('This backup has too many milestones.');
    }
    final List<Milestone> milestones = <Milestone>[];
    final Set<String> milestoneIds = <String>{};
    for (final Object? item in milestoneItems) {
      final Milestone milestone = Milestone.fromJson(_asMap(item, 'milestone'));
      if (!milestoneIds.add(milestone.id)) {
        throw FormatException('Duplicate milestone id ${milestone.id}.');
      }
      if (milestone.title.length > 120) {
        throw FormatException(
          'A milestone title is too long (${milestone.id}).',
        );
      }
      if (milestone.note.length > 4000) {
        throw FormatException(
          'A milestone note is too long (${milestone.id}).',
        );
      }
      milestones.add(milestone);
    }

    return BackupPayload(
      snapshot: AppSnapshot(
        settings: settings,
        reflections: reflections,
        milestones: milestones,
      ),
      appVersion: appVersion is String ? appVersion : 'unknown',
      exportedAt: exported.toUtc(),
      schemaVersion: schemaVersion,
    );
  }

  /// Merge imported records into [current] using latest-wins semantics.
  /// Current profile settings are kept; replacing is a separate choice.
  static AppSnapshot merge({
    required AppSnapshot current,
    required AppSnapshot imported,
  }) {
    final Map<String, Reflection> reflections = Map<String, Reflection>.of(
      current.reflections,
    );
    imported.reflections.forEach((String key, Reflection value) {
      final Reflection? existing = reflections[key];
      if (existing == null || !value.updatedAt.isBefore(existing.updatedAt)) {
        reflections[key] = value;
      }
    });

    final Map<String, Milestone> milestones = <String, Milestone>{
      for (final Milestone value in current.milestones) value.id: value,
    };
    for (final Milestone value in imported.milestones) {
      final Milestone? existing = milestones[value.id];
      if (existing == null || !value.updatedAt.isBefore(existing.updatedAt)) {
        milestones[value.id] = value;
      }
    }

    return AppSnapshot(
      settings: current.settings,
      reflections: reflections,
      milestones: milestones.values.toList(growable: false),
    );
  }

  static Map<String, Object?> _asMap(Object? value, String field) {
    if (value is! Map<Object?, Object?>) {
      throw FormatException('The $field section is missing or malformed.');
    }
    final Map<String, Object?> result = <String, Object?>{};
    for (final MapEntry<Object?, Object?> entry in value.entries) {
      final Object? key = entry.key;
      if (key is! String) {
        throw FormatException('The $field section has a non-text key.');
      }
      result[key] = entry.value;
    }
    return result;
  }

  static List<Object?> _asList(Object? value, String field) {
    if (value is! List<Object?>) {
      throw FormatException('The $field section is missing or malformed.');
    }
    return value;
  }
}
