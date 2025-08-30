import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/todo.dart';
import '../../data/repositories/todo_repository.dart';
import 'todo_event.dart';
import 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final TodoRepository repository;

  TodoBloc({required this.repository}) : super(TodoInitial()) {
    on<LoadTodos>(_onLoadTodos);
    on<AddTodo>(_onAddTodo);
    on<ToggleTodo>(_onToggleTodo);
    on<DeleteTodo>(_onDeleteTodo);
    on<FilterTodos>(_onFilterTodos);
  }

  Future<void> _onLoadTodos(LoadTodos event, Emitter<TodoState> emit) async {
    emit(TodoLoading());
    try {
      final todos = await repository.getAllTodos();
      emit(TodoLoaded(todos: todos));
    } catch (e) {
      emit(TodoError('Failed to load todos: ${e.toString()}'));
    }
  }

  Future<void> _onAddTodo(AddTodo event, Emitter<TodoState> emit) async {
    if (state is TodoLoaded) {
      try {
        final todo = Todo(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: event.title,
          createdAt: DateTime.now(),
        );
        
        await repository.addTodo(todo);
        final todos = await repository.getAllTodos();
        emit((state as TodoLoaded).copyWith(todos: todos));
      } catch (e) {
        emit(TodoError('Failed to add todo: ${e.toString()}'));
      }
    }
  }

  Future<void> _onToggleTodo(ToggleTodo event, Emitter<TodoState> emit) async {
    if (state is TodoLoaded) {
      try {
        final updatedTodo = event.todo.copyWith(isDone: !event.todo.isDone);
        await repository.updateTodo(updatedTodo);
        final todos = await repository.getAllTodos();
        emit((state as TodoLoaded).copyWith(todos: todos));
      } catch (e) {
        emit(TodoError('Failed to update todo: ${e.toString()}'));
      }
    }
  }

  Future<void> _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) async {
    if (state is TodoLoaded) {
      try {
        await repository.deleteTodo(event.id);
        final todos = await repository.getAllTodos();
        emit((state as TodoLoaded).copyWith(todos: todos));
      } catch (e) {
        emit(TodoError('Failed to delete todo: ${e.toString()}'));
      }
    }
  }

  Future<void> _onFilterTodos(FilterTodos event, Emitter<TodoState> emit) async {
    if (state is TodoLoaded) {
      emit((state as TodoLoaded).copyWith(filter: event.filter));
    }
  }
}
