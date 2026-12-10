import 'package:sembast/sembast.dart';

import 'database_factory_stub.dart'
    if (dart.library.io) 'database_factory_io.dart'
    if (dart.library.js_interop) 'database_factory_web.dart'
    as impl;

/// The only place the app opens its local database. Native builds use a file
/// in the application support directory; web uses IndexedDB.
class AppDatabase {
  AppDatabase._(this.database);

  final Database database;

  static Future<AppDatabase> open() async {
    final Database db = await impl.openAppDatabase();
    return AppDatabase._(db);
  }

  Future<void> close() => database.close();
}
