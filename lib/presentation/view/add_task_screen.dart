import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taskmas/core/theme/app_constants.dart';
import 'package:taskmas/domain/entity/priority.dart';
import 'package:taskmas/domain/task_repository.dart';
import 'package:taskmas/presentation/cubit/task_form_cubit.dart';

class AddTaskScreen extends StatelessWidget {
  const AddTaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => TaskFormCubit(ctx.read<TaskRepository>()),
      child: const _AddTaskView(),
    );
  }
}

class _AddTaskView extends StatefulWidget {
  const _AddTaskView();

  @override
  State<_AddTaskView> createState() => _AddTaskViewState();
}

class _AddTaskViewState extends State<_AddTaskView> {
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
        bottom: (bottomInset > 0 ? bottomInset : bottomSafeArea)+4,
        left: 12,
        right: 12,
      ),
      

      child: Column(
        spacing: AppConstants.defaultSpacing,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Add Task", style: AppConstants.titleStyle),
          TextField(decoration: const InputDecoration(labelText: "Title")),
          TextField(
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
                firstDate: now,
                lastDate: DateTime(now.year + 5, now.month, now.day),
              );
              if (selection != null) {
                selectedDate = selection;
              }
            },
            child: Text(AppConstants.defaultDateFormat.format(selectedDate)),
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: AppConstants.defaultSpacing,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              FilledButton(onPressed: () {}, child: const Text("Save")),
            ],
          ),
        ],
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
