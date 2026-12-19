import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

class TaskItemTile extends StatelessWidget {
  const TaskItemTile(
    this.id, {
    super.key,
    required this.title,
    required this.dueDate,
    required this.priority,
  });
  final int id;
  final String title;
  final DateTime dueDate;
  final String priority;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        border: Border.fromBorderSide(BorderSide(width: 0.8)),
      ),
      margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        children: [
          Checkbox(value: false, onChanged: (value) {}),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title),
              Text(DateFormat("d MMM y, EEE").format(dueDate)),
            ],
          ),
          const Spacer(),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              color: Colors.green,
            ),
            child: Text(priority),
          ),
          IconButton(onPressed: () {}, icon: Icon(Icons.delete_outline,size: 20,)),
        ],
      ),
    );
  }
}
