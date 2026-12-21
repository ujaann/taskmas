import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskmas/data/task_table_model.dart';
import 'package:taskmas/domain/entity/priority.dart';
import 'package:taskmas/domain/entity/task.dart';
import 'package:taskmas/domain/task_repository.dart';
import 'package:taskmas/presentation/cubit/task_form_cubit.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late MockTaskRepository repository;

  final task = Task(
    id: 7,
    title: 'Existing task',
    description: 'Description',
    dueDate: DateTime(2027, 2, 1),
    priority: TaskPriority.medium,
    status: false,
  );

  setUpAll(() {
    registerFallbackValue(
      TaskTableModel(
        id: 0,
        title: '',
        dueDate: 0,
        priority: TaskPriority.low.index,
        done: 0,
      ),
    );
  });

  setUp(() {
    repository = MockTaskRepository();
  });

  blocTest<TaskFormCubit, TaskFormState>(
    'starts in the add state',
    build: () => TaskFormCubit(repository),
    expect: () => [],
    verify: (cubit) => expect(cubit.state, isA<TaskFormAdd>()),
  );

  blocTest<TaskFormCubit, TaskFormState>(
    'creates a task and emits success',
    setUp: () {
      when(() => repository.createTask(any())).thenAnswer((_) async => 10);
    },
    build: () => TaskFormCubit(repository),
    act: (cubit) => cubit.createTask(
      title: 'New task',
      description: '',
      dueDate: DateTime(2027, 3, 1),
      priority: TaskPriority.high,
    ),
    expect: () => [
      isA<TaskFormLoading>(),
      isA<TaskFormSuccess>().having(
        (state) => state.message,
        'success message',
        'New task created',
      ),
    ],
    verify: (_) {
      final captured =
          verify(() => repository.createTask(captureAny())).captured.single
              as TaskTableModel;
      expect(captured.title, 'New task');
      expect(captured.description, isNull);
      expect(captured.priority, TaskPriority.high.index);
      expect(captured.done, 0);
    },
  );

  blocTest<TaskFormCubit, TaskFormState>(
    'updates an existing task',
    setUp: () {
      when(() => repository.updateTask(any())).thenAnswer((_) async => 1);
    },
    build: () => TaskFormCubit(repository, initialState: TaskFormEdit(task)),
    act: (cubit) => cubit.updateTask(
      task.id,
      title: 'Updated task',
      description: 'Updated description',
      dueDate: DateTime(2027, 4, 1),
      priority: TaskPriority.high,
    ),
    expect: () => [
      isA<TaskFormLoading>(),
      isA<TaskFormSuccess>().having(
        (state) => state.message,
        'success message',
        'Updated task updated',
      ),
    ],
    verify: (_) {
      final captured =
          verify(() => repository.updateTask(captureAny())).captured.single
              as TaskTableModel;
      expect(captured.id, task.id);
      expect(captured.title, 'Updated task');
    },
  );

  blocTest<TaskFormCubit, TaskFormState>(
    'deletes an existing task',
    setUp: () {
      when(() => repository.deleteTask(task.id)).thenAnswer((_) async => 1);
    },
    build: () => TaskFormCubit(repository, initialState: TaskFormEdit(task)),
    act: (cubit) => cubit.deleteTask(task.id),
    expect: () => [
      isA<TaskFormLoading>(),
      isA<TaskFormSuccess>().having(
        (state) => state.message,
        'success message',
        'Existing task deleted',
      ),
    ],
  );

  blocTest<TaskFormCubit, TaskFormState>(
    'emits an error when creating a task fails',
    setUp: () {
      when(
        () => repository.createTask(any()),
      ).thenThrow(Exception('storage unavailable'));
    },
    build: () => TaskFormCubit(repository),
    act: (cubit) => cubit.createTask(
      title: 'New task',
      description: '',
      dueDate: DateTime(2027, 3, 1),
      priority: TaskPriority.low,
    ),
    expect: () => [
      isA<TaskFormLoading>(),
      isA<TaskFormError>().having(
        (state) => state.message,
        'error message',
        contains('Failed to create task'),
      ),
    ],
  );
}
