import 'package:taskmas/data/task_table_model.dart';

abstract class TaskRepository {
  // Future<Iterable<TaskTableModel>> getAllTasks();

  Future<Iterable<TaskTableModel>> getUpcomingTasks(
    DateTime? now, {
    int limit = 50,
    int? lastId,
    
  });

  Future<Iterable<TaskTableModel>> getOverDueTasks(
    DateTime? now, {
    int limit = 50,
    int? lastId,
    
  });

  Future<TaskTableModel?> getTask(int taskId);
  Future<int> createTask(TaskTableModel task);
  Future<int> deleteTask(int taskId);
  Future<int> updateTask(TaskTableModel task);
  Future<int> setDone(int taskId, {required bool done});
}

