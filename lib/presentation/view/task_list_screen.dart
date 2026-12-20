import 'package:flutter/material.dart';
import 'package:taskmas/core/helpers/helper.dart';
import 'package:taskmas/core/theme/app_constants.dart';
import 'package:taskmas/domain/entity/priority.dart';
import 'package:taskmas/presentation/view/add_task_screen.dart';
import 'package:taskmas/presentation/widgets/task_item_tile.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tasks")),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showTaskBottomSheet(context,child: const AddTaskScreen());
        },
        child: Icon(Icons.add),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Wrap(
              spacing: AppConstants.defaultSpacing,
              children: [
                ChoiceChip(label: Text("Priority"), selected: true),
                ChoiceChip(label: Text("Status"), selected: true),
              ],
            ),
          ),
          SliverList.builder(
            itemCount: 4,
            itemBuilder: (context, index) {
              return TaskItemTile(
                index,
                title: "title 1",
                dueDate: DateTime.now(),
                priority: TaskPriority.high.name.toUpperCase(),
                onTap: (id) => showTaskBottomSheet(context),
              );
            },
          ),
        ],
      ),
    );
  }

  
}
