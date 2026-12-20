import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:taskmas/domain/entity/priority.dart';
import 'package:taskmas/domain/entity/task.dart';
import 'package:taskmas/domain/task_mapper.dart';
import 'package:taskmas/domain/task_repository.dart';

part 'task_form_state.dart';

class TaskFormCubit extends Cubit<TaskFormState> {
  TaskFormCubit(this._taskRepo, {TaskFormState? initialState})
    : super(initialState ?? TaskFormAdd());
  final TaskRepository _taskRepo;

  Future<void> deleteTask() async {
    var currentState = state;
    emit(TaskFormLoading());

    if (currentState case TaskFormEdit()) {
      var task = currentState.task;
      final deletedRows = await _taskRepo.deleteTask(task.id);
      if (deletedRows == 1) {
        emit(TaskFormSuccess("${task.title} deleted"));
      } else {
        emit(TaskFormError("Could not find ${task.id}"));
      }
    } else {
      emit(TaskFormError("Invalid action"));
    }
  }

  Future<void> updateTask(Task updatedTask) async {
    var currentState = state;
    emit(TaskFormLoading());

    if (currentState case TaskFormEdit()) {
      final deletedRows = await _taskRepo.updateTask(
        TaskMapper.entityToModel(updatedTask),
      );
      if (deletedRows == 1) {
        emit(TaskFormSuccess("${updatedTask.title} updated"));
      } else {
        emit(TaskFormError("Could not find ${updatedTask.id}"));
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
    var currentState = state;
    emit(TaskFormLoading());
    final task = Task(
      id: -1,
      title: title,
      dueDate: dueDate,
      priority: priority,
      status: false,
    );
    if (currentState case TaskFormAdd()) {
      final taskId = await _taskRepo.createTask(TaskMapper.entityToModel(task));
      if (taskId <= 0) {
        emit(TaskFormError("Could not find create task"));
      } else {
        emit(TaskFormSuccess("${task.title} created"));
      }
    } else {
      emit(TaskFormError("Invalid action"));
    }
  }
}
