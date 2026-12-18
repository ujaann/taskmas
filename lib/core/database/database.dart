import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

Future<Database> openAppDatabase() async {
  var path = join(await getDatabasesPath(), 'app.db');
  return openDatabase(
    path,
    version: 1,
    onCreate: (db, version) async {
      await db.execute(
        'CREATE TABLE Tasks (id INTEGER PRIMARY KEY, title TEXT NOT NULL, description TEXT NOT NULL, '
        'done BOOLEAN NOT NULL)',
      );
      // 
    },
  );
}
