import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:taskmas/core/database/task_table.dart';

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
        'CREATE TABLE ${TaskTable.table} (${TaskTable.id}  INTEGER PRIMARY KEY NOT NULL, ${TaskTable.title} TEXT NOT NULL, '
        '${TaskTable.description} TEXT DEFAULT NULL, '
        '${TaskTable.dueDate} INTEGER NOT NULL, '
        '${TaskTable.priority} INTEGER NOT NULL CHECK(priority IN (0,1,2)), '
        '${TaskTable.done} BOOLEAN NOT NULL DEFAULT TRUE);',
      );
      //
    },
  );
}
