import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../core/date/dates.dart';
import '../core/models/app_snapshot.dart';
import 'backup_codec.dart';

/// Thin wrapper around the platform file dialog. All validation lives in
/// [BackupCodec]; this only moves bytes.
class BackupFileService {
  const BackupFileService();

  Future<Uri?> export({
    required AppSnapshot snapshot,
    required String appVersion,
    DateTime? now,
  }) {
    final DateTime stamp = now ?? DateTime.now();
    final String json = BackupCodec.encode(
      snapshot: snapshot,
      appVersion: appVersion,
      exportedAt: stamp,
    );
    final Uint8List bytes = Uint8List.fromList(utf8.encode(json));
    return FilePicker.saveFile(
      dialogTitle: 'Save your Stillliving backup',
      fileName: 'stillliving-backup-${dateKey(stamp)}.json',
      bytes: bytes,
      mimeType: 'application/json',
    );
  }

  /// Returns null when the user cancels. Throws [BackupFormatException] for
  /// oversized or unreadable files.
  Future<BackupPayload?> import() async {
    final List<PlatformFile> files = await FilePicker.pickFiles(
      dialogTitle: 'Choose a Stillliving backup',
      type: FileType.custom,
      allowedExtensions: <String>['json'],
    );
    if (files.isEmpty) {
      return null;
    }
    final PlatformFile file = files.first;
    final int? length = await file.length();
    if (length != null && length > BackupCodec.maxBytes) {
      throw const BackupFormatException(
        'That backup is larger than 10 MB. Stillliving backups are usually a few kilobytes.',
      );
    }
    final Uint8List bytes = await file.readAsBytes();
    if (bytes.length > BackupCodec.maxBytes) {
      throw const BackupFormatException(
        'That backup is larger than 10 MB. Stillliving backups are usually a few kilobytes.',
      );
    }
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      throw const BackupFormatException('The backup is not valid UTF-8 text.');
    }
    final String normalised = text.startsWith('\uFEFF')
        ? text.substring(1)
        : text;
    return BackupCodec.parse(normalised);
  }
}
