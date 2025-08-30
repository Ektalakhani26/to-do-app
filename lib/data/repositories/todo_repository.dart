import 'package:hive/hive.dart';
import '../models/todo.dart';

class TodoRepository {
  static const String _boxName = 'todos';
  Box<Todo>? _box;

  Future<Box<Todo>> get box async {
    _box ??= await Hive.openBox<Todo>(_boxName);
    return _box!;
  }

  Future<List<Todo>> getAllTodos() async {
    final todoBox = await box;
    return todoBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> addTodo(Todo todo) async {
    final todoBox = await box;
    await todoBox.put(todo.id, todo);
  }

  Future<void> updateTodo(Todo todo) async {
    final todoBox = await box;
    await todoBox.put(todo.id, todo);
  }

  Future<void> deleteTodo(String id) async {
    final todoBox = await box;
    await todoBox.delete(id);
  }

  Future<void> deleteAllTodos() async {
    final todoBox = await box;
    await todoBox.clear();
  }

  Future<List<Todo>> getFilteredTodos({bool? isCompleted}) async {
    final todos = await getAllTodos();
    if (isCompleted == null) return todos;
    return todos.where((todo) => todo.isDone == isCompleted).toList();
  }
}
