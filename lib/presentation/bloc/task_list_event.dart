part of 'task_list_bloc.dart';

sealed class TaskListEvent extends Equatable {
  const TaskListEvent();

  @override
  List<Object> get props => [];
}

final class InitTasks extends TaskListEvent {}

final class FetchTasks extends TaskListEvent {
  final bool upcomingOrOverdue;

  const FetchTasks(this.upcomingOrOverdue);
  @override
  List<Object> get props => [upcomingOrOverdue];
}

final class ToggleTask extends TaskListEvent {
  final int id;
  final bool value;
  const ToggleTask(this.id,this.value);
  @override
  List<Object> get props => [id,value];
}

final class DeleteTask extends TaskListEvent {
  final int id;
  const DeleteTask(this.id);
  @override
  List<Object> get props => [id];
}
