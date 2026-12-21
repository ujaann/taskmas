import 'package:equatable/equatable.dart';
import 'package:taskmas/core/database/task_table.dart';


class TaskTableModel extends Equatable {
  final int id;
  final String title;
  final String? description;
  final int dueDate;
  final int priority;
  final int done;
  

  const TaskTableModel({
    required this.id,
    required this.title,
    this.description,
    required this.dueDate,
    required this.priority,
    required this.done,
  });

  Map<String, dynamic> toMap() => {
    TaskTable.id: id,
    TaskTable.title: title,
    TaskTable.description: description,
    TaskTable.dueDate: dueDate,
    TaskTable.priority: priority,
    TaskTable.done: done,
  };

  factory TaskTableModel.fromMap(Map<String, dynamic> map) => TaskTableModel(
    id: map[TaskTable.id],
    title: map[TaskTable.title],
    description: map[TaskTable.description],
    dueDate: map[TaskTable.dueDate],
    priority: map[TaskTable.priority],
    done: map[TaskTable.done],
  );

  @override
  List<Object?> get props => [id, title, done];
}
