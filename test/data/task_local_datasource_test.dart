import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:taskmas/core/database/task_table.dart';
import 'package:taskmas/data/task_local_datasource.dart';
import 'package:taskmas/data/task_table_model.dart';
import 'package:taskmas/domain/entity/priority.dart';

class MockDatabase extends Mock implements Database {}

void main() {
  late MockDatabase database;
  late TaskLocalDatasource datasource;

  final task = TaskTableModel(
    id: 3,
    title: 'Write tests',
    description: 'Cover local storage',
    dueDate: DateTime(2027, 1, 1).millisecondsSinceEpoch,
    priority: TaskPriority.high.index,
    done: 0,
  );

  setUp(() {
    database = MockDatabase();
    datasource = TaskLocalDatasource(database);
  });

  test('fetches upcoming tasks from local storage', () async {
    when(
      () => database.query(
        TaskTable.table,
        where: any(named: 'where'),
        whereArgs: any(named: 'whereArgs'),
        orderBy: any(named: 'orderBy'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenAnswer((_) async => [task.toMap()]);
    final now = DateTime(2027, 1, 1);

    final result = await datasource.getUpcomingTasks(now, limit: 12);

    expect(result, [task]);
    verify(
      () => database.query(
        TaskTable.table,
        where: '${TaskTable.dueDate} >= ?',
        whereArgs: [now.millisecondsSinceEpoch],
        orderBy: '${TaskTable.dueDate} ASC, ${TaskTable.id} ASC',
        limit: 13,
        offset: null,
      ),
    ).called(1);
  });

  test('inserts a task without its database-generated id', () async {
    when(
      () => database.insert(TaskTable.table, any()),
    ).thenAnswer((_) async => task.id);

    final result = await datasource.createTask(task);

    expect(result, task.id);
    final inserted = Map<String, Object?>.from(
      verify(
            () => database.insert(TaskTable.table, captureAny()),
          ).captured.single
          as Map,
    );
    expect(inserted, isNot(contains(TaskTable.id)));
    expect(inserted[TaskTable.title], task.title);
  });

  test('updates task fields without overwriting completion status', () async {
    when(
      () => database.update(
        TaskTable.table,
        any(),
        where: any(named: 'where'),
        whereArgs: any(named: 'whereArgs'),
      ),
    ).thenAnswer((_) async => 1);

    final result = await datasource.updateTask(task);

    expect(result, 1);
    final updated = Map<String, Object?>.from(
      verify(
            () => database.update(
              TaskTable.table,
              captureAny(),
              where: '${TaskTable.id} = ?',
              whereArgs: [task.id],
            ),
          ).captured.single
          as Map,
    );
    expect(updated, isNot(contains(TaskTable.id)));
    expect(updated, isNot(contains(TaskTable.done)));
    expect(updated[TaskTable.title], task.title);
  });

  test('deletes a task by id', () async {
    when(
      () => database.delete(
        TaskTable.table,
        where: any(named: 'where'),
        whereArgs: any(named: 'whereArgs'),
      ),
    ).thenAnswer((_) async => 1);

    final result = await datasource.deleteTask(task.id);

    expect(result, 1);
    verify(
      () => database.delete(
        TaskTable.table,
        where: '${TaskTable.id} = ?',
        whereArgs: [task.id],
      ),
    ).called(1);
  });

  test('propagates storage exceptions while fetching tasks', () async {
    final failure = Exception('disk unavailable');
    when(
      () => database.query(
        TaskTable.table,
        where: any(named: 'where'),
        whereArgs: any(named: 'whereArgs'),
        orderBy: any(named: 'orderBy'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
      ),
    ).thenThrow(failure);

    await expectLater(
      datasource.getUpcomingTasks(DateTime(2027, 1, 1)),
      throwsA(same(failure)),
    );
  });
}
