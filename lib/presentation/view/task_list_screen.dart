import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskmas/core/helpers/helper.dart';
import 'package:taskmas/core/theme/app_constants.dart';
import 'package:taskmas/domain/entity/priority.dart';
import 'package:taskmas/domain/entity/task.dart';
import 'package:taskmas/domain/task_repository.dart';
import 'package:taskmas/presentation/bloc/task_list_bloc.dart';
import 'package:taskmas/presentation/cubit/task_form_cubit.dart';
import 'package:taskmas/presentation/view/add_task_screen.dart';
import 'package:taskmas/presentation/view/edit_task_screen.dart';
import 'package:taskmas/presentation/widgets/task_item_tile.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(context) {
    return BlocProvider(
      create: (ctx) => TaskListBloc(ctx.read<TaskRepository>()),
      child: const TaskListView(),
    );
  }
}

class TaskListView extends StatelessWidget {
  const TaskListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tasks")),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showTaskBottomSheet(
            context,
            child: BlocProvider(
              create: (ctx) => TaskFormCubit(ctx.read<TaskRepository>()),
              child: const AddTaskScreen(),
            ),
          );
        },
        child: Icon(Icons.add),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Wrap(
              spacing: AppConstants.defaultSpacing,
              children: [
                ChoiceChip(label: Text("Upcoming"), selected: true),
                ChoiceChip(label: Text("Overdue"), selected: false),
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
                onTap: (id) => BlocProvider(
                  create: (ctx) => TaskFormCubit(
                    ctx.read<TaskRepository>(),
                    initialState: TaskFormEdit(
                      Task(
                        id: id,
                        title: "title $id",
                        dueDate: DateTime.now(),
                        priority: TaskPriority.high,
                        status: true,
                      ),
                    ),
                  ),
                  child: EditTaskScreen(id: id),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
