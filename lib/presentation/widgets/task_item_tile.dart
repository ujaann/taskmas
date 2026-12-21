import 'package:flutter/material.dart';
import 'package:taskmas/core/theme/app_constants.dart';
import 'package:taskmas/domain/entity/priority.dart';

class TaskItemTile extends StatelessWidget {
  const TaskItemTile(
    this.id, {
    super.key,
    required this.title,
    required this.dueDate,
    required this.priority,
    required this.status,
    this.onTap,
    this.onDeleteTap,
    this.onToggle,
  });
  final int id;
  final String title;
  final bool status;
  final DateTime dueDate;
  final TaskPriority priority;
  final void Function(int id, bool value)? onToggle;
  final void Function(int id)? onTap;
  final void Function(int id)? onDeleteTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: AppConstants.borderRadius,
        border: Border.fromBorderSide(BorderSide(width: 0.8)),
      ),
      margin: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      padding: AppConstants.defaultPadding,
      child: Row(
        children: [
          Checkbox(
            value: status,
            onChanged: (value) => onToggle?.call(id, value ?? status),
          ),
          GestureDetector(
            onTap: () => onTap?.call(id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppConstants.titleStyle),
                Text(AppConstants.defaultDateFormat.format(dueDate)),
              ],
            ),
          ),
          const Spacer(),
          Container(
            decoration: BoxDecoration(
              borderRadius: AppConstants.borderRadius,
              color: switch (priority) {
                TaskPriority.high => Colors.redAccent,
                TaskPriority.medium => Colors.yellowAccent,
                TaskPriority.low => Colors.greenAccent,
              },
            ),
            padding: EdgeInsets.symmetric(vertical: 2, horizontal: 8),
            child: Text(priority.stringName),
          ),
          IconButton(
            onPressed: () => onDeleteTap?.call(id),
            color: Colors.redAccent,
            icon: const Icon(
              Icons.delete_outline,
              size: AppConstants.defaultIconSize,
            ),
          ),
        ],
      ),
    );
  }
}
