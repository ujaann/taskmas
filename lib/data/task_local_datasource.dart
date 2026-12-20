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
  Future<Iterable<TaskTableModel>> getOverDueTasks(
    DateTime? now, {
    int limit = 50,
    int offset = 0,
    TaskSortField sort = TaskSortField.dueDate,
  }) {
    // TODO: implement getOverDueTasks
    throw UnimplementedError();
  }

  @override
  Future<TaskTableModel?> getTask(int taskId) {
    // TODO: implement getTask
    throw UnimplementedError();
  }

  @override
  Future<Iterable<TaskTableModel>> getUpcomingTasks({
    int limit = 50,
    int offset = 0,
    TaskSortField sort = TaskSortField.dueDate,
  }) {
    // TODO: implement getUpcomingTasks
    throw UnimplementedError();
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
    return _db.update(
      TaskTable.table,
      map,
      where: "${TaskTable.id} = ?",
      whereArgs: [task.id],
    );
  }
}
