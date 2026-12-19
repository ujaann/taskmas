import 'package:taskmas/domain/entity/priority.dart';

class Task {
  final int id;
  final String title;
  final String? description;
  final DateTime dueDate;
  final TaskPriority priority;
  final bool status;

  const Task({
    required this.id,
    required this.title,
    this.description,
    required this.dueDate,
    required this.priority,
    required this.status,
  });
}
