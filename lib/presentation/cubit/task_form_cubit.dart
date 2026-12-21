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
    var currentState = state;
    emit(TaskFormLoading());
    

    if (currentState case TaskFormEdit()) {
      var task = currentState.task;
      if (task.id == id) {
        final deletedRows = await _taskRepo.deleteTask(id);
        if (deletedRows == 1) {
          Future.delayed(Duration(seconds: 2),()=>emit(TaskFormSuccess("${task.title} deleted")));
        } else {
          emit(TaskFormError("Could not find ${task.id}"));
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
    var currentState = state;
    emit(TaskFormLoading());
    

    if (currentState case TaskFormEdit()) {
      var taskTableModel = TaskTableModel(
        id: id,
        title: title,
        description: description,
        dueDate: dueDate.millisecondsSinceEpoch,
        priority: priority.index,
        done: 0,
      );
      final deletedRows = await _taskRepo.updateTask(taskTableModel);
      if (deletedRows == 1) {
        Future.delayed(Duration(seconds: 2),()=>emit(TaskFormSuccess("$title updated")));
      } else {
        emit(TaskFormError("Could not find $id"));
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
      description: description.isEmpty ? null : description,
    );
    if (currentState case TaskFormAdd()) {
      final taskId = await _taskRepo.createTask(TaskMapper.entityToModel(task));
      if (taskId <= 0) {
        emit(TaskFormError("Could not find create task"));
      } else {
        Future.delayed(Duration(seconds: 2),()=>emit(TaskFormSuccess("${task.title} created")));
      }
    } else {
      emit(TaskFormError("Invalid action"));
    }
  }

  Future<void> getTask(int id) async {
    emit(TaskFormLoading());

    final task = await _taskRepo.getTask(id);
    if (task == null) {
      emit(TaskFormError("Task not Found"));
      return;
    }
    emit(TaskFormEdit(TaskMapper.modelToEntity(task)));
  }
}
