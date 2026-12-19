class TaskTableModel {
  final int id;
  final String title;
  final String? description;
  final int dueDate;
  final int priority;
  final bool done;

  TaskTableModel({
    required this.id,
    required this.title,
    this.description,
    required this.dueDate,
    required this.priority,
    required this.done,
  });
}
