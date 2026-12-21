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
      create: (ctx) =>
          TaskListBloc(ctx.read<TaskRepository>())..add(InitTasks()),
      child: const _TaskListView(),
    );
  }
}

class _TaskListView extends StatelessWidget {
  const _TaskListView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tasks")),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showTaskBottomSheet(context, child: const AddTaskScreen());
        },
        child: Icon(Icons.add),
      ),
      body: Padding(
        padding: AppConstants.extraPadding,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: BlocSelector<TaskListBloc, TaskListState, bool>(
                selector: (state) {
                  return state.upcomingOrOverdue;
                },
                builder: (context, upcomingOrOverdue) {
                  return Wrap(
                    spacing: AppConstants.defaultSpacing,
                    children: [
                      ChoiceChip(
                        label: const Text("Upcoming"),
                        selected: upcomingOrOverdue,
                        onSelected: (selected) {
                          if (!upcomingOrOverdue) {
                            context.read<TaskListBloc>().add(FetchTasks(true));
                          }
                        },
                      ),
                      ChoiceChip(
                        label: const Text("Overdue"),
                        selected: !upcomingOrOverdue,
                        onSelected: (selected) {
                          context.read<TaskListBloc>().add(FetchTasks(false));
                        },
                      ),
                    ],
                  );
                },
              ),
            ),

            BlocBuilder<TaskListBloc, TaskListState>(
              builder: (context, state) {
                return switch (state) {
                  TaskListInitial() ||
                  TaskListLoading() => const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  ),

                  TaskListError() => SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.errorMessage),
                          TextButton(
                            onPressed: () {
                              // Dispatch initial fetch event
                            },
                            child: const Text("Retry"),
                          ),
                        ],
                      ),
                    ),
                  ),

                  TaskListData() when state.tasks.isEmpty =>
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text("No tasks found")),
                    ),

                  TaskListData() => SliverMainAxisGroup(
                    slivers: [
                      SliverList.builder(
                        itemCount: state.tasks.length,
                        itemBuilder: (context, index) {
                          final task = state.tasks[index];

                          return TaskItemTile(
                            task.id,
                            title: task.title,
                            dueDate: task.dueDate,
                            priority: task.priority.name.toUpperCase(),
                            onTap: (id) {
                              showTaskBottomSheet(
                                context,
                                child: BlocProvider(
                                  create: (ctx) => TaskFormCubit(
                                    ctx.read<TaskRepository>(),
                                    initialState: TaskFormEdit(
                                      Task(
                                        id: task.id,
                                        title: task.title,
                                        dueDate: task.dueDate,
                                        priority: task.priority,
                                        status: task.status,
                                      ),
                                    ),
                                  ),
                                  child: EditTaskScreen(id: id),
                                ),
                              );
                            },
                          );
                        },
                      ),

                      if (state.isLoadingMore)
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        )
                      else if (state.paginationError != null)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(state.paginationError!),
                                TextButton(
                                  onPressed: () {
                                    // Dispatch load more event
                                  },
                                  child: const Text("Retry"),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (!state.hasMore)
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: Text("All tasks loaded")),
                          ),
                        ),
                    ],
                  ),
                };
              },
            ),
          ],
        ),
      ),
    );
  }
}
