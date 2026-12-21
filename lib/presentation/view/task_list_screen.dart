import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskmas/core/helpers/helper.dart';
import 'package:taskmas/core/theme/app_constants.dart';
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

class _TaskListView extends StatefulWidget {
  const _TaskListView();

  @override
  State<_TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends State<_TaskListView> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    final isNearBottom = position.pixels >= position.maxScrollExtent - 300;
    if (!isNearBottom) return;

    final bloc = context.read<TaskListBloc>();
    final state = bloc.state;

    if (state is! TaskListData) return;

    if (state.isLoadingMore) return;

    if (!state.hasMore) return;

    if (state.paginationError != null) return; // don't auto-retry errors

    bloc.add(FetchTasks(state.upcomingOrOverdue));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tasks")),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final shouldRefresh = await showTaskBottomSheet(
            context,
            child: const AddTaskScreen(),
          );
          if (shouldRefresh == true && context.mounted) {
            context.read<TaskListBloc>().add(InitTasks());
          }
        },
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: AppConstants.extraPadding,
        child: CustomScrollView(
          controller: _scrollController,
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
                            status: task.status,
                            title: task.title,
                            dueDate: task.dueDate,
                            priority: task.priority,
                            onDeleteTap: (id) async {
                              var read = context.read<TaskListBloc>();
                              final delete = await showConfirmationDialog(
                                context,
                                title: const Text(
                                  "Do you want to delete this task?",
                                ),
                              );
                              if (delete == true) {
                                read.add(DeleteTask(id));
                              }
                            },
                            onToggle: (id, value) => context
                                .read<TaskListBloc>()
                                .add(ToggleTask(id, value)),

                            onTap: (id) async {
                              final shouldRefresh = await showTaskBottomSheet(
                                context,
                                child: EditTaskScreen(id: id),
                              );
                              if (shouldRefresh == true && context.mounted) {
                                context.read<TaskListBloc>().add(InitTasks());
                              }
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
                                  onPressed: () => context
                                      .read<TaskListBloc>()
                                      .add(FetchTasks(state.upcomingOrOverdue)),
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
                            child: Center(
                              child: Column(
                                children: [Text("All tasks loaded")],
                              ),
                            ),
                          ),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 90)),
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
