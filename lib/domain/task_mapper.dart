import 'package:taskmas/data/task_table_model.dart';
import 'package:taskmas/domain/entity/priority.dart';
import 'package:taskmas/domain/entity/task.dart';

abstract final class TaskMapper {
  static TaskTableModel entityToModel(Task taskEntity) => TaskTableModel(
    id: taskEntity.id,
    title: taskEntity.title,
    description: taskEntity.description,
    dueDate: taskEntity.dueDate.millisecondsSinceEpoch,
    priority: taskEntity.priority.index,
    done: taskEntity.status ? 1 : 0,
  );
  static Task modelToEntity(TaskTableModel taskModel) => Task(
    id: taskModel.id,
    title: taskModel.title,
    description: taskModel.description,
    dueDate: DateTime.fromMillisecondsSinceEpoch(taskModel.dueDate),
    priority: TaskPriority.values[taskModel.priority],
    status: taskModel.done == 1,
  );
}
