import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskmas/core/helpers/helper.dart';
import 'package:taskmas/core/theme/app_constants.dart';
import 'package:taskmas/domain/entity/priority.dart';
import 'package:taskmas/domain/task_repository.dart';
import 'package:taskmas/presentation/cubit/task_form_cubit.dart';

class EditTaskScreen extends StatelessWidget {
  const EditTaskScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => TaskFormCubit(ctx.read<TaskRepository>())..getTask(id),
      child: _EditTaskView(id: id),
    );
  }
}

class _EditTaskView extends StatefulWidget {
  const _EditTaskView({required this.id});
  final int id;

  @override
  State<_EditTaskView> createState() => _EditTaskViewState();
}

class _EditTaskViewState extends State<_EditTaskView> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  TaskPriority priority = TaskPriority.medium;
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(
      context,
    ).bottom; // Keyboard height
    final bottomSafeArea = MediaQuery.viewPaddingOf(
      context,
    ).bottom; // Gesture bar height

    return Padding(
      // Uses keyboard height when open, or gesture bar height when closed
      padding: EdgeInsets.only(
        bottom: bottomInset > 0 ? bottomInset : bottomSafeArea,
        left: 12,
        right: 12,
      ),

      child: BlocConsumer<TaskFormCubit, TaskFormState>(
        listener: (context, state) {
          if (state case TaskFormEdit()) {
            final task = state.task;
            titleController.text = task.title;
            descriptionController.text = task.description ?? "";
            setState(() {
              priority = task.priority;
              selectedDate = task.dueDate;
            });
          } else if (state case TaskFormSuccess()) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
            Navigator.pop(context, true);
          }
        },
        builder: (context, state) {
          if (state case TaskFormLoading()) {
            return const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (state case TaskFormError()) {
            return SizedBox(
              height: 200,
              child: Center(child: Text(state.message)),
            );
          }
          return Column(
            spacing: AppConstants.defaultSpacing,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Edit Task", style: AppConstants.titleStyle),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Title"),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: "Description (optional)",
                ),
              ),
              Wrap(
                spacing: AppConstants.defaultSpacing,
                children: TaskPriority.values
                    .map(
                      (pri) => ChoiceChip(
                        label: Text(
                          "${pri.name.substring(0, 1).toUpperCase()}${pri.name.substring(1)}",
                        ),
                        selected: pri == priority,
                        onSelected: (value) {
                          setState(() => priority = pri);
                        },
                      ),
                    )
                    .toList(),
              ),
              OutlinedButton(
                onPressed: () async {
                  var now = DateTime.now();
                  final selection = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: now,
                    lastDate: DateTime(now.year + 5, now.month, now.day),
                  );
                  if (selection != null) {
                    setState(() => selectedDate = selection);
                  }
                },
                child: Text(
                  AppConstants.defaultDateFormat.format(selectedDate),
                ),
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: AppConstants.defaultSpacing,
                children: [
                  TextButton(
                    onPressed: () async {
                      var read = context.read<TaskFormCubit>();
                      final delete = await showConfirmationDialog(
                        context,
                        title: const Text("Do you want to delete this task?"),
                      );
                      if (delete == true) {
                        await read.deleteTask(widget.id);
                      }
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                    ),
                    child: const Text("Delete"),
                  ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text("Cancel"),
                  ),
                  FilledButton(
                    onPressed: () async {
                      await context.read<TaskFormCubit>().updateTask(
                        widget.id,
                        title: titleController.text,
                        description: descriptionController.text,
                        dueDate: selectedDate,
                        priority: priority,
                      );
                    },
                    child: const Text("Save"),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}
