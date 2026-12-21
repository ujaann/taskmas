import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart';
import 'package:taskmas/data/task_local_datasource.dart';
import 'package:taskmas/domain/task_repository.dart';
import 'package:taskmas/presentation/view/task_list_screen.dart';

class App extends StatelessWidget {
  const App({super.key, required this.dbConnection});
  final Database dbConnection;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<TaskRepository>(
      create: (context) => TaskLocalDatasource(dbConnection),
      child: MaterialApp(
        home: const TaskListScreen(),
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal.shade50,
            brightness: Brightness.light,
          ),
          inputDecorationTheme: InputDecorationThemeData(
            border: OutlineInputBorder(),
          ),
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal.shade700,
            brightness: Brightness.dark,
          ),
          inputDecorationTheme: InputDecorationThemeData(
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }
}
