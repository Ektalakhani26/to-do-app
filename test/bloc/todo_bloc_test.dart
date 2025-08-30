import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:todo_app/data/models/todo.dart';
import 'package:todo_app/data/repositories/todo_repository.dart';
import 'package:todo_app/presentation/bloc/todo_bloc.dart';
import 'package:todo_app/presentation/bloc/todo_event.dart';
import 'package:todo_app/presentation/bloc/todo_state.dart';

class MockTodoRepository extends Mock implements TodoRepository {}

void main() {
  group('TodoBloc', () {
    late TodoRepository mockRepository;
    late TodoBloc todoBloc;

    setUp(() {
      mockRepository = MockTodoRepository();
      todoBloc = TodoBloc(repository: mockRepository);
    });

    tearDown(() {
      todoBloc.close();
    });

    test('initial state is TodoInitial', () {
      expect(todoBloc.state, TodoInitial());
    });

    group('LoadTodos', () {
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

      blocTest<TodoBloc, TodoState>(
        'emits [TodoLoading, TodoLoaded] when LoadTodos is successful',
        build: () {
          when(() => mockRepository.getAllTodos())
              .thenAnswer((_) async => testTodos);
          return todoBloc;
        },
        act: (bloc) => bloc.add(LoadTodos()),
        expect: () => [
          TodoLoading(),
          TodoLoaded(todos: testTodos),
        ],
      );

      blocTest<TodoBloc, TodoState>(
        'emits [TodoLoading, TodoError] when LoadTodos fails',
        build: () {
          when(() => mockRepository.getAllTodos())
              .thenThrow(Exception('Failed to load'));
          return todoBloc;
        },
        act: (bloc) => bloc.add(LoadTodos()),
        expect: () => [
          TodoLoading(),
          isA<TodoError>(),
        ],
      );
    });

    group('AddTodo', () {
      final testTodos = [
        Todo(
          id: '1',
          title: 'Existing Todo',
          createdAt: DateTime.now(),
        ),
      ];

      blocTest<TodoBloc, TodoState>(
        'adds todo and emits updated TodoLoaded state',
        build: () {
          when(() => mockRepository.addTodo(any())).thenAnswer((_) async {});
          when(() => mockRepository.getAllTodos())
              .thenAnswer((_) async => testTodos);
          return todoBloc;
        },
        seed: () => TodoLoaded(todos: testTodos),
        act: (bloc) => bloc.add(const AddTodo('New Todo')),
        expect: () => [
          TodoLoaded(todos: testTodos),
        ],
        verify: (_) {
          verify(() => mockRepository.addTodo(any())).called(1);
          verify(() => mockRepository.getAllTodos()).called(1);
        },
      );
    });

    group('ToggleTodo', () {
      final testTodo = Todo(
        id: '1',
        title: 'Test Todo',
        createdAt: DateTime.now(),
      );

      blocTest<TodoBloc, TodoState>(
        'toggles todo completion status',
        build: () {
          when(() => mockRepository.updateTodo(any())).thenAnswer((_) async {});
          when(() => mockRepository.getAllTodos())
              .thenAnswer((_) async => [testTodo]);
          return todoBloc;
        },
        seed: () => TodoLoaded(todos: [testTodo]),
        act: (bloc) => bloc.add(ToggleTodo(testTodo)),
        expect: () => [
          TodoLoaded(todos: [testTodo]),
        ],
        verify: (_) {
          verify(() => mockRepository.updateTodo(any())).called(1);
          verify(() => mockRepository.getAllTodos()).called(1);
        },
      );
    });

    group('DeleteTodo', () {
      final testTodo = Todo(
        id: '1',
        title: 'Test Todo',
        createdAt: DateTime.now(),
      );

      blocTest<TodoBloc, TodoState>(
        'deletes todo and emits updated state',
        build: () {
          when(() => mockRepository.deleteTodo(any())).thenAnswer((_) async {});
          when(() => mockRepository.getAllTodos()).thenAnswer((_) async => []);
          return todoBloc;
        },
        seed: () => TodoLoaded(todos: [testTodo]),
        act: (bloc) => bloc.add(DeleteTodo(testTodo.id)),
        expect: () => [
          const TodoLoaded(todos: []),
        ],
        verify: (_) {
          verify(() => mockRepository.deleteTodo(testTodo.id)).called(1);
          verify(() => mockRepository.getAllTodos()).called(1);
        },
      );
    });

    group('FilterTodos', () {
      final testTodos = [
        Todo(
          id: '1',
          title: 'Active Todo',
          createdAt: DateTime.now(),
        ),
        Todo(
          id: '2',
          title: 'Completed Todo',
          isDone: true,
          createdAt: DateTime.now(),
        ),
      ];

      blocTest<TodoBloc, TodoState>(
        'filters todos by active status',
        build: () => todoBloc,
        seed: () => TodoLoaded(todos: testTodos),
        act: (bloc) => bloc.add(const FilterTodos(TodoFilter.active)),
        expect: () => [
          TodoLoaded(todos: testTodos, filter: TodoFilter.active),
        ],
      );

      blocTest<TodoBloc, TodoState>(
        'filters todos by completed status',
        build: () => todoBloc,
        seed: () => TodoLoaded(todos: testTodos),
        act: (bloc) => bloc.add(const FilterTodos(TodoFilter.completed)),
        expect: () => [
          TodoLoaded(todos: testTodos, filter: TodoFilter.completed),
        ],
      );
    });
  });
}
