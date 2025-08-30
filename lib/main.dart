import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';
import 'data/models/todo.dart';
import 'data/repositories/todo_repository.dart';
import 'presentation/bloc/todo_bloc.dart';
import 'presentation/bloc/todo_event.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive database for local persistence
  await Hive.initFlutter();
  Hive.registerAdapter(TodoAdapter());

  runApp(const TodoApp());
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      // Provide repository instance for dependency injection
      create: (context) => TodoRepository(),
      child: BlocProvider(
        // Initialize TodoBloc with repository and load initial data
        create: (context) => TodoBloc(
          repository: context.read<TodoRepository>(),
        )..add(LoadTodos()),
        child: MaterialApp(
          title: 'Todo App',
          // Use custom app theme with brand colors
          theme: AppTheme.lightTheme,
          // darkTheme: AppTheme.darkTheme,
          home: const HomeScreen(),
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
