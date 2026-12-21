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

  static const _pageSize = 12;

  Future<void> _onInitTasks(
    InitTasks event,
    Emitter<TaskListState> emit,
  ) async {
    emit(TaskListLoading());
    try {
      final data = await _taskRepo.getUpcomingTasks(null, limit: _pageSize);
      final fetched = data.map(TaskMapper.modelToEntity).toList();
      final hasMore = fetched.length > _pageSize;
      final page = hasMore ? fetched.sublist(0, _pageSize) : fetched;
      emit(TaskListData(tasks: page, hasMore: hasMore));
    } catch (e) {
      emit(TaskListError("Failed to load tasks: $e"));
    }
  }

  Future<void> _onFetchTasks(
    FetchTasks event,
    Emitter<TaskListState> emit,
  ) async {
    final currentState = state;

    if (currentState is! TaskListData) {
      emit(TaskListError("Could not fetch data"));
      return;
    }

    final sameList = currentState.upcomingOrOverdue == event.upcomingOrOverdue;
    final lastTask = sameList ? currentState.tasks.lastOrNull : null;
    final isContinuation = sameList && lastTask != null;

    // Already exhausted: do nothing. No error, no re-emit.
    if (lastTask != null && !currentState.hasMore) {
      return;
    }

    // Keep the list visible while loading the next page.
    if (isContinuation) {
      emit(currentState.copyWith(isLoadingMore: true, paginationError: null));
    } else {
      emit(TaskListLoading());
    }

    final fetchTask = event.upcomingOrOverdue
        ? _taskRepo.getUpcomingTasks
        : _taskRepo.getOverDueTasks;

    try {
      final data = await fetchTask(
        lastTask?.dueDate,
        lastId: lastTask?.id,
        limit: _pageSize,
      );
      final fetched = data.map(TaskMapper.modelToEntity).toList();
      final hasMore = fetched.length > _pageSize;
      final page = hasMore ? fetched.sublist(0, _pageSize) : fetched;
      final previous = sameList ? currentState.tasks : <Task>[];

      emit(
        TaskListData(
          upcomingOrOverdue: event.upcomingOrOverdue,
          tasks: [...previous, ...page],
          hasMore: hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      if (isContinuation) {
        // Preserve the list and surface the error in the footer.
        emit(
          currentState.copyWith(
            isLoadingMore: false,
            paginationError: "Failed to fetch tasks: $e",
          ),
        );
      } else {
        emit(TaskListError("Failed to fetch tasks: $e"));
      }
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
    } catch (e) {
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
        if (rowsChanged == 1) {
          tasks.removeWhere((task) => task.id == event.id);

          emit(currentState.copyWith(tasks: tasks));
        }
      }
    } catch (e) {
      emit(TaskListError(e.toString()));
    }
  }
}
