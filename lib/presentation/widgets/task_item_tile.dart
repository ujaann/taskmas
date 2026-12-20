import 'package:flutter/material.dart';
import 'package:taskmas/core/theme/app_constants.dart';

class TaskItemTile extends StatelessWidget {
  const TaskItemTile(
    this.id, {
    super.key,
    required this.title,
    required this.dueDate,
    required this.priority,
    this.onTap,
  });
  final int id;
  final String title;
  final DateTime dueDate;
  final String priority;
  final void Function(int id)? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: AppConstants.borderRadius,
        border: Border.fromBorderSide(BorderSide(width: 0.8)),
      ),
      margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: GestureDetector(
        onTap: ()=>onTap?.call(id),
        child: Row(
          children: [
            Checkbox(value: false, onChanged: (value) {}),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppConstants.titleStyle),
                Text(AppConstants.defaultDateFormat.format(dueDate)),
              ],
            ),
            const Spacer(),
            Container(
              decoration: const BoxDecoration(
                borderRadius: AppConstants.borderRadius,
                color: Colors.green,
              ),
              child: Text(priority, style: AppConstants.subtitleStyle),
            ),
            IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.delete_outline,
                size: AppConstants.defaultIconSize,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
