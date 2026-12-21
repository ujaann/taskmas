import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:taskmas/data/task_table_model.dart';
import 'package:taskmas/domain/entity/priority.dart';
import 'package:taskmas/domain/entity/task.dart';
import 'package:taskmas/domain/task_mapper.dart';
import 'package:taskmas/domain/task_repository.dart';

part 'task_form_state.dart';

class TaskFormCubit extends Cubit<TaskFormState> {
  TaskFormCubit(this._taskRepo, {TaskFormState? initialState})
    : super(initialState ?? TaskFormAdd());
  final TaskRepository _taskRepo;

  Future<void> deleteTask(int id) async {
    final currentState = state;
    emit(TaskFormLoading());

    if (currentState case TaskFormEdit()) {
      final task = currentState.task;
      if (task.id == id) {
        try {
          final deletedRows = await _taskRepo.deleteTask(id);
          if (deletedRows == 1) {
            emit(TaskFormSuccess("${task.title} deleted"));
          } else {
            emit(TaskFormError("Could not find ${task.id}"));
          }
        } catch (e) {
          emit(TaskFormError("Failed to delete task: $e"));
        }
      }
    } else {
      emit(TaskFormError("Invalid action"));
    }
  }

  Future<void> updateTask(
    int id, {
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskPriority priority,
  }) async {
    final currentState = state;
    emit(TaskFormLoading());

    if (currentState case TaskFormEdit()) {
      final taskTableModel = TaskTableModel(
        id: id,
        title: title,
        description: description,
        dueDate: dueDate.millisecondsSinceEpoch,
        priority: priority.index,
        done: 0,
      );
      try {
        final updatedRows = await _taskRepo.updateTask(taskTableModel);
        if (updatedRows == 1) {
          emit(TaskFormSuccess("$title updated"));
        } else {
          emit(TaskFormError("Could not find $id"));
        }
      } catch (e) {
        emit(TaskFormError("Failed to update task: $e"));
      }
    } else {
      emit(TaskFormError("Invalid action"));
    }
  }

  Future<void> createTask({
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskPriority priority,
  }) async {
    final currentState = state;
    emit(TaskFormLoading());

    final task = Task(
      id: -1,
      title: title,
      dueDate: dueDate,
      priority: priority,
      status: false,
      description: description.isEmpty ? null : description,
    );
    if (currentState case TaskFormAdd()) {
      try {
        final taskId = await _taskRepo.createTask(
          TaskMapper.entityToModel(task),
        );
        if (taskId <= 0) {
          emit(TaskFormError("Could not find create task"));
        } else {
          emit(TaskFormSuccess("${task.title} created"));
        }
      } catch (e) {
        emit(TaskFormError("Failed to create task: $e"));
      }
    } else {
      emit(TaskFormError("Invalid action"));
    }
  }

  Future<void> getTask(int id) async {
    emit(TaskFormLoading());

    try {
      final task = await _taskRepo.getTask(id);
      if (task == null) {
        emit(TaskFormError("Task not Found"));
        return;
      }
      emit(TaskFormEdit(TaskMapper.modelToEntity(task)));
    } catch (e) {
      emit(TaskFormError("Failed to load task: $e"));
    }
  }
}
