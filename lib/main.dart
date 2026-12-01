import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/app/app.dart';
import 'package:taskflow/providers/task_provider.dart';

void main() {
  runApp(MultiProvider(providers: [ChangeNotifierProvider(create: (context)=> TaskProvider())],
  child: const TaskFlowApp()));
}

