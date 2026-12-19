import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

Future<Database> openAppDatabase() async {
  var path = join(await getDatabasesPath(), 'app.db');
  return openDatabase(
    path,
    version: 1,
    onCreate: (db, version) async {
      // await db.execute('PRAGMA foreign_keys=TRUE;');
      // await db.execute(
      //   'CREATE TABLE Priority (id INTEGER PRIMARY KEY NOT NULL, '
      //   'name TEXT NOT NULL UNIQUE CHECK(LENGTH(name)<=7));',
      // );
      await db.execute(
        'CREATE TABLE Tasks (id  INTEGER PRIMARY KEY NOT NULL, title TEXT NOT NULL, '
        'description TEXT DEFAULT NULL, '
        'due_date INTEGER NOT NULL, '
        'priority INTEGER NOT NULL CHECK(priority IN (0,1,2))'
        'done BOOLEAN NOT NULL DEFAULT TRUE);',
      );
      //
    },
  );
}
