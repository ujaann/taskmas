part of 'task_list_bloc.dart';

sealed class TaskListState extends Equatable {
  const TaskListState({this.upcomingOrOverdue = true});
  final bool upcomingOrOverdue;

  @override
  List<Object> get props => [upcomingOrOverdue];
}

final class TaskListInitial extends TaskListState {}

final class TaskListLoading extends TaskListState {}

final class TaskListData extends TaskListState {
  final List<Task> tasks;
  final bool isLoadingMore;
  final bool hasMore;
  final String? paginationError;

  const TaskListData({
    required this.tasks,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.paginationError,
    super.upcomingOrOverdue,
  });

  @override
  List<Object> get props => [tasks, isLoadingMore];
}

final class TaskListError extends TaskListState {
  final String errorMessage;

  const TaskListError(this.errorMessage);
  @override
  List<Object> get props => [errorMessage];
}
