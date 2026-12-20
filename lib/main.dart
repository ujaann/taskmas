import 'package:flutter/material.dart';
import 'package:taskmas/app.dart';
import 'package:taskmas/core/database/database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await openAppDatabase();
  runApp(App(dbConnection: db));
}
