import 'package:taskmas/data/model/task_table_model.dart';

abstract class TaskRepository {
  Future<Iterable<TaskTableModel>> getAllTasks();
  Future<int> createTask(TaskTableModel task);
  Future<TaskTableModel> deleteTask(int taskId);
  Future<TaskTableModel> updateTask(int taskId,{
    String? title,
    String? description,
    DateTime? dueDate,
    int? priority,
    bool? done
  });
}
