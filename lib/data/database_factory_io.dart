import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';

Future<Database> openAppDatabase() async {
  final Directory directory = await getApplicationSupportDirectory();
  await directory.create(recursive: true);
  final String path = p.join(directory.path, 'stillliving.db');
  return databaseFactoryIo.openDatabase(path, version: 1);
}
