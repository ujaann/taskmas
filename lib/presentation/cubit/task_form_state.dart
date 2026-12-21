part of 'task_form_cubit.dart';

sealed class TaskFormState extends Equatable {
  const TaskFormState({this.task});
  final Task? task;

  @override
  List<Object> get props => [];
}

final class TaskFormEdit extends TaskFormState {
  final Task _taskEntity;
  @override
  Task get task => _taskEntity;
  const TaskFormEdit(this._taskEntity) : super(task: _taskEntity);
  @override
  List<Object> get props => [task.id];
}

final class TaskFormLoading extends TaskFormState {}

final class TaskFormSuccess extends TaskFormState {
  final String message;
  const TaskFormSuccess(this.message,{super.task});
  @override
  List<Object> get props => [message];
}

final class TaskFormAdd extends TaskFormState {}

final class TaskFormError extends TaskFormState {
  final String message;
  const TaskFormError(this.message);
  @override
  List<Object> get props => [message];
}
