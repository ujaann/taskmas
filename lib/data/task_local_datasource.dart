import 'package:sqflite/sqflite.dart';
import 'package:taskmas/core/database/task_table.dart';
import 'package:taskmas/data/task_table_model.dart';
import 'package:taskmas/domain/task_repository.dart';

class TaskLocalDatasource implements TaskRepository {
  final Database _db;

  TaskLocalDatasource(this._db);

  @override
  Future<int> createTask(TaskTableModel task) {
    var map = task.toMap();
    map.remove(TaskTable.id);
    return _db.insert(TaskTable.table, map);
  }

  @override
  Future<int> deleteTask(int taskId) {
    //returns updated rows
    return _db.delete(
      TaskTable.table,
      where: "${TaskTable.id} = ?",
      whereArgs: [taskId],
    );
  }

  @override
  Future<TaskTableModel?> getTask(int taskId) async {
    final rows = await _db.query(
      TaskTable.table,
      where: '${TaskTable.id}= ?',
      whereArgs: [taskId],
      limit: 1,
    );
    return rows.isEmpty ? null : TaskTableModel.fromMap(rows.first);
  }

  @override
  Future<Iterable<TaskTableModel>> getOverDueTasks(
    DateTime? now, {
    int limit = 50,
    int? lastId,
  }) {
    now ??= DateTime.timestamp();
    now = DateTime.utc(now.year, now.month, now.day);
    final dueDate = now.millisecondsSinceEpoch;

    if (lastId == null) {
      return _queryTasks(
        _db,
        limit: limit,
        where: '${TaskTable.dueDate} < ? ',
        whereArgs: [dueDate],
        orderBy: '${TaskTable.dueDate} DESC, ${TaskTable.id} ASC',
      );
    }

    return _queryTasks(
      _db,
      limit: limit,
      where:
          '${TaskTable.dueDate} < ? '
          'OR (${TaskTable.dueDate}=? AND ${TaskTable.id}>?)',
      whereArgs: [dueDate, dueDate, lastId],
      orderBy: "${TaskTable.dueDate} DESC, ${TaskTable.id} ASC",
    );
  }

  @override
  Future<Iterable<TaskTableModel>> getUpcomingTasks(
    DateTime? now, {
    int limit = 50,
    int? lastId,
  }) {
    now ??= DateTime.timestamp();
    now = DateTime.utc(now.year, now.month, now.day);
    final dueDate = now.millisecondsSinceEpoch;

    if (lastId == null) {
      return _queryTasks(
        _db,
        where: '${TaskTable.dueDate} >= ? ',
        whereArgs: [dueDate],
        orderBy: '${TaskTable.dueDate} ASC, ${TaskTable.id} ASC',
        limit: limit,
      );
    }

    return _queryTasks(
      _db,
      limit: limit,
      where:
          '${TaskTable.dueDate} > ? '
          'OR (${TaskTable.dueDate}=? AND ${TaskTable.id}>?)',
      whereArgs: [dueDate, dueDate, lastId],
      orderBy: "${TaskTable.dueDate} ASC, ${TaskTable.id} ASC",
    );
  }

  @override
  Future<int> setDone(int taskId, {required bool done}) {
    //returns updated rows
    return _db.update(
      TaskTable.table,
      {TaskTable.done: done ? 1 : 0},
      where: "${TaskTable.id} = ?",
      whereArgs: [taskId],
    );
  }

  @override
  Future<int> updateTask(TaskTableModel task) {
    //returns updated rows
    var map = task.toMap();
    map.remove(TaskTable.id);
    map.remove(TaskTable.done);
    return _db.update(
      TaskTable.table,
      map,
      where: "${TaskTable.id} = ?",
      whereArgs: [task.id],
    );
  }
}
// ---------- helpers ----------

Future<List<TaskTableModel>> _queryTasks(
  Database db, {
  String? where,
  List<Object?>? whereArgs,
  String? orderBy,
  int? limit,
  int? offset,
}) async {
  final rows = await db.query(
    TaskTable.table,
    where: where,
    whereArgs: whereArgs,
    orderBy: orderBy,
    limit: limit,
    offset: offset,
  );
  return rows.map(TaskTableModel.fromMap).toList();
}
