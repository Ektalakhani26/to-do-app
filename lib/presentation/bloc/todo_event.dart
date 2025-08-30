import 'package:equatable/equatable.dart';
import '../../data/models/todo.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class LoadTodos extends TodoEvent {}

class AddTodo extends TodoEvent {
  final String title;

  const AddTodo(this.title);

  @override
  List<Object?> get props => [title];
}

class ToggleTodo extends TodoEvent {
  final Todo todo;

  const ToggleTodo(this.todo);

  @override
  List<Object?> get props => [todo];
}

class DeleteTodo extends TodoEvent {
  final String id;

  const DeleteTodo(this.id);

  @override
  List<Object?> get props => [id];
}

class FilterTodos extends TodoEvent {
  final TodoFilter filter;

  const FilterTodos(this.filter);

  @override
  List<Object?> get props => [filter];
}

enum TodoFilter { all, active, completed }
