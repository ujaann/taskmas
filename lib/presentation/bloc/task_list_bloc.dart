import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:taskmas/domain/entity/task.dart';
import 'package:taskmas/domain/task_repository.dart';

part 'task_list_event.dart';
part 'task_list_state.dart';

class TaskListBloc extends Bloc<TaskListEvent, TaskListState> {
  TaskListBloc(this._taskRepo) : super(TaskListInitial()) {
    on<FetchTasks>((event, emit) async {
       emit(TaskListLoading());
      final task = await _taskRepo.getUpcomingTasks(null);
      
      
      if(rowsChanged==1){
        emit(TaskListData(tasks: tasks));
      }else{
        emit(TaskListError("Task for give id does not exist"));
      }

    });
    on<ToggleTask>((event, emit) async {
      emit(TaskListLoading());
      final task = await _taskRepo.getTask(event.id);
      if (task == null) {
        emit(TaskListError("Task for give id does not exist"));
        return;
      }
      final rowsChanged=await _taskRepo.setDone(event.id, done: !(task.done == 1) );
      if(rowsChanged==1){
        emit(TaskListData(tasks: tasks));
      }else{
        emit(TaskListError("Task for give id does not exist"));
      }

    });
    on<DeleteTask>((event, emit) {
      // TODO: implement event handler
    });
  }
  final TaskRepository _taskRepo;
}
