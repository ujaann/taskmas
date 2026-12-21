import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskmas/data/task_table_model.dart';
import 'package:taskmas/domain/entity/priority.dart';
import 'package:taskmas/domain/entity/task.dart';
import 'package:taskmas/domain/task_repository.dart';
import 'package:taskmas/presentation/bloc/task_list_bloc.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late MockTaskRepository repository;

  final model = TaskTableModel(
    id: 1,
    title: 'Write tests',
    description: 'Cover task list behavior',
    dueDate: DateTime(2027, 1, 1).millisecondsSinceEpoch,
    priority: TaskPriority.high.index,
    done: 0,
  );
  final task = Task(
    id: model.id,
    title: model.title,
    description: model.description,
    dueDate: DateTime.fromMillisecondsSinceEpoch(model.dueDate),
    priority: TaskPriority.high,
    status: false,
  );

  setUp(() {
    repository = MockTaskRepository();
  });

  blocTest<TaskListBloc, TaskListState>(
    'starts in the initial state',
    build: () => TaskListBloc(repository),
    expect: () => [],
    verify: (bloc) => expect(bloc.state, isA<TaskListInitial>()),
  );

  blocTest<TaskListBloc, TaskListState>(
    'loads upcoming tasks',
    setUp: () {
      when(
        () => repository.getUpcomingTasks(any(), limit: any(named: 'limit')),
      ).thenAnswer((_) async => [model]);
    },
    build: () => TaskListBloc(repository),
    act: (bloc) => bloc.add(InitTasks()),
    expect: () => [
      isA<TaskListLoading>(),
      isA<TaskListData>().having(
        (state) => state.tasks.map((item) => item.title).toList(),
        'task titles',
        ['Write tests'],
      ),
    ],
  );

  blocTest<TaskListBloc, TaskListState>(
    'emits an error when loading fails',
    setUp: () {
      when(
        () => repository.getUpcomingTasks(any(), limit: any(named: 'limit')),
      ).thenThrow(Exception('storage unavailable'));
    },
    build: () => TaskListBloc(repository),
    act: (bloc) => bloc.add(InitTasks()),
    expect: () => [
      isA<TaskListLoading>(),
      isA<TaskListError>().having(
        (state) => state.errorMessage,
        'error message',
        contains('Failed to load tasks'),
      ),
    ],
  );

  blocTest<TaskListBloc, TaskListState>(
    'marks a task completed after storage succeeds',
    setUp: () {
      when(
        () => repository.setDone(task.id, done: true),
      ).thenAnswer((_) async => 1);
    },
    build: () => TaskListBloc(repository),
    seed: () => TaskListData(tasks: [task], hasMore: false),
    act: (bloc) => bloc.add(ToggleTask(task.id, true)),
    expect: () => [
      isA<TaskListLoading>(),
      isA<TaskListData>().having(
        (state) => state.tasks.single.status,
        'completion status',
        true,
      ),
    ],
  );

  blocTest<TaskListBloc, TaskListState>(
    'removes a task after storage deletes it',
    setUp: () {
      when(() => repository.deleteTask(task.id)).thenAnswer((_) async => 1);
    },
    build: () => TaskListBloc(repository),
    seed: () => TaskListData(tasks: [task], hasMore: false),
    act: (bloc) => bloc.add(DeleteTask(task.id)),
    expect: () => [
      isA<TaskListLoading>(),
      isA<TaskListData>().having(
        (state) => state.tasks,
        'remaining tasks',
        isEmpty,
      ),
    ],
  );
}
