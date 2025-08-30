import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';

import 'package:todo_app/data/models/todo.dart';
import 'package:todo_app/data/repositories/todo_repository.dart';
import 'package:todo_app/presentation/bloc/todo_bloc.dart';
import 'package:todo_app/presentation/bloc/todo_event.dart';
import 'package:todo_app/presentation/bloc/todo_state.dart';
import 'package:todo_app/presentation/screens/home_screen.dart';
import 'package:todo_app/presentation/widgets/todo_item.dart';

class MockTodoRepository extends Mock implements TodoRepository {}

void main() {
  group('Widget Tests', () {
    late TodoRepository mockRepository;

    setUp(() {
      mockRepository = MockTodoRepository();
    });

    testWidgets('HomeScreen displays empty state when no todos', (tester) async {
      when(() => mockRepository.getAllTodos()).thenAnswer((_) async => []);

      await tester.pumpWidget(
        MaterialApp(
          home: RepositoryProvider.value(
            value: mockRepository,
            child: BlocProvider(
              create: (context) => TodoBloc(repository: mockRepository)
                ..add(LoadTodos()),
              child: const HomeScreen(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('No todos yet!'), findsOneWidget);
      expect(find.text('Tap the + button to add your first todo.'), findsOneWidget);
    });

    testWidgets('HomeScreen displays todos when loaded', (tester) async {
      final testTodos = [
        Todo(
          id: '1',
          title: 'Test Todo 1',
          createdAt: DateTime.now(),
        ),
        Todo(
          id: '2',
          title: 'Test Todo 2',
          isDone: true,
          createdAt: DateTime.now(),
        ),
      ];

      when(() => mockRepository.getAllTodos()).thenAnswer((_) async => testTodos);

      await tester.pumpWidget(
        MaterialApp(
          home: RepositoryProvider.value(
            value: mockRepository,
            child: BlocProvider(
              create: (context) => TodoBloc(repository: mockRepository)
                ..add(LoadTodos()),
              child: const HomeScreen(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Test Todo 1'), findsOneWidget);
      expect(find.text('Test Todo 2'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
    });

    testWidgets('TodoItem displays todo information correctly', (tester) async {
      final todo = Todo(
        id: '1',
        title: 'Test Todo',
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodoItem(
              todo: todo,
              onToggle: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('Test Todo'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('TodoItem shows completed state correctly', (tester) async {
      final todo = Todo(
        id: '1',
        title: 'Completed Todo',
        isDone: true,
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TodoItem(
              todo: todo,
              onToggle: () {},
              onDelete: () {},
            ),
          ),
        ),
      );

      expect(find.text('Completed Todo'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('FloatingActionButton is present on HomeScreen', (tester) async {
      when(() => mockRepository.getAllTodos()).thenAnswer((_) async => []);

      await tester.pumpWidget(
        MaterialApp(
          home: RepositoryProvider.value(
            value: mockRepository,
            child: BlocProvider(
              create: (context) => TodoBloc(repository: mockRepository),
              child: const HomeScreen(),
            ),
          ),
        ),
      );

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text('Add Todo'), findsOneWidget);
    });
  });
}
