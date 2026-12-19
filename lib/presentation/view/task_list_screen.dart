import 'package:flutter/material.dart';
import 'package:taskmas/domain/entity/priority.dart';
import 'package:taskmas/presentation/widgets/task_item_tile.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tasks")),
      body: CustomScrollView(
        slivers: [
          SliverList.builder(
            itemCount: 4,
            itemBuilder: (context, index) {
              return TaskItemTile(
                index,
                title: "title 1",
                dueDate: DateTime.now(),
                priority: TaskPriority.high.name.toUpperCase(),
              );
            },
          ),
        ],
      ),
    );
  }
}
