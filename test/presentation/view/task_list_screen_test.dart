import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:taskmas/data/task_table_model.dart';
import 'package:taskmas/domain/entity/priority.dart';
import 'package:taskmas/domain/task_repository.dart';
import 'package:taskmas/presentation/view/task_list_screen.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late MockTaskRepository repository;

  final task = TaskTableModel(
    id: 1,
    title: 'Widget test task',
    description: null,
    dueDate: DateTime(2027, 1, 1).millisecondsSinceEpoch,
    priority: TaskPriority.medium.index,
    done: 0,
  );

  Widget createApp() {
    return RepositoryProvider<TaskRepository>.value(
      value: repository,
      child: const MaterialApp(home: TaskListScreen()),
    );
  }

  setUp(() {
    repository = MockTaskRepository();
  });

  testWidgets('renders the task list', (tester) async {
    when(
      () => repository.getUpcomingTasks(any(), limit: any(named: 'limit')),
    ).thenAnswer((_) async => [task]);

    await tester.pumpWidget(createApp());
    await tester.pumpAndSettle();

    expect(find.text('Widget test task'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
  });

  testWidgets('renders an empty state when there are no tasks', (tester) async {
    when(
      () => repository.getUpcomingTasks(any(), limit: any(named: 'limit')),
    ).thenAnswer((_) async => []);

    await tester.pumpWidget(createApp());
    await tester.pumpAndSettle();

    expect(find.text('No tasks found'), findsOneWidget);
  });

  testWidgets('tapping completion updates the task status', (tester) async {
    when(
      () => repository.getUpcomingTasks(any(), limit: any(named: 'limit')),
    ).thenAnswer((_) async => [task]);
    when(
      () => repository.setDone(task.id, done: true),
    ).thenAnswer((_) async => 1);

    await tester.pumpWidget(createApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    verify(() => repository.setDone(task.id, done: true)).called(1);
  });

  testWidgets('canceling delete confirmation keeps the task', (tester) async {
    when(
      () => repository.getUpcomingTasks(any(), limit: any(named: 'limit')),
    ).thenAnswer((_) async => [task]);

    await tester.pumpWidget(createApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Do you want to delete this task?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Widget test task'), findsOneWidget);
    verifyNever(() => repository.deleteTask(task.id));
  });

  testWidgets('confirming delete removes the task', (tester) async {
    when(
      () => repository.getUpcomingTasks(any(), limit: any(named: 'limit')),
    ).thenAnswer((_) async => [task]);
    when(() => repository.deleteTask(task.id)).thenAnswer((_) async => 1);

    await tester.pumpWidget(createApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    verify(() => repository.deleteTask(task.id)).called(1);
    expect(find.text('No tasks found'), findsOneWidget);
  });
}
