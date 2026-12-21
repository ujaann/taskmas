import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:taskmas/domain/entity/task.dart';
import 'package:taskmas/domain/task_mapper.dart';
import 'package:taskmas/domain/task_repository.dart';

part 'task_list_event.dart';
part 'task_list_state.dart';

class TaskListBloc extends Bloc<TaskListEvent, TaskListState> {
  TaskListBloc(this._taskRepo) : super(TaskListInitial()) {
    on<InitTasks>(_onInitTasks);
    on<FetchTasks>(_onFetchTasks);
    on<ToggleTask>(_onToggleTask);
    on<DeleteTask>(_onDeleteTask);
  }
  final TaskRepository _taskRepo;

  Future<void> _onInitTasks(
    InitTasks event,
    Emitter<TaskListState> emit,
  ) async {
    emit(TaskListLoading());
    final data = await _taskRepo.getUpcomingTasks(null);
    emit(TaskListData(tasks: data.map(TaskMapper.modelToEntity).toList()));
  }

  Future<void> _onFetchTasks(
    FetchTasks event,
    Emitter<TaskListState> emit,
  ) async {
    final currentState = state;

    final fetchTask = event.upcomingOrOverdue
        ? _taskRepo.getUpcomingTasks
        : _taskRepo.getOverDueTasks;

    emit(TaskListLoading());
    if (currentState case TaskListData()) {
      final lastStateUpcoming = currentState.upcomingOrOverdue;
      final lastTask = (lastStateUpcoming == event.upcomingOrOverdue)
          ? currentState.tasks.lastOrNull
          : null;
      if (lastTask != null && !currentState.hasMore) {
        emit(
          TaskListData(
            upcomingOrOverdue: event.upcomingOrOverdue,
            tasks: currentState.tasks,
            paginationError: "All data fetched",
          ),
        );
        return;
      }
      final data = await fetchTask(lastTask?.dueDate, lastId: lastTask?.id);
      emit(
        TaskListData(
          upcomingOrOverdue: event.upcomingOrOverdue,
          tasks: data.map(TaskMapper.modelToEntity).toList(),
        ),
      );
    } else {
      emit(TaskListError("Could not fetch data"));
    }
  }

  Future<void> _onToggleTask(
    ToggleTask event,
    Emitter<TaskListState> emit,
  ) async {
    final currentState = state;
    emit(TaskListLoading());
    try {
      final rowsChanged = await _taskRepo.setDone(event.id, done: event.value);
      if (currentState case TaskListData()) {
        final tasks = currentState.tasks;
        final index = tasks.indexWhere((task) => task.id == event.id);
        if (rowsChanged == 1 && index > -1) {
          tasks[index] = tasks[index].copyWith(status: event.value);
          emit(currentState.copyWith(tasks: tasks));
        }
      }
    } catch (e, st) {
      emit(TaskListError(e.toString()));
    }
  }

  Future<void> _onDeleteTask(
    DeleteTask event,
    Emitter<TaskListState> emit,
  ) async {
     final currentState = state;
    emit(TaskListLoading());
    try {
      final rowsChanged = await _taskRepo.deleteTask(event.id);
      if (currentState case TaskListData()) {
        final tasks = currentState.tasks;
        if (rowsChanged == 1 ) {
          tasks.removeWhere((task) => task.id == event.id);
          
          emit(currentState.copyWith(tasks: tasks));
        }
      }
    } catch (e, st) {
      emit(TaskListError(e.toString()));
    }
  }
}
