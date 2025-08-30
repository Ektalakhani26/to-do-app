import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../../data/models/todo.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import 'common/animated_page_transition.dart';
import 'todo_item.dart';

/// Responsive todo list widget with staggered animations
class TodoList extends StatelessWidget {
  final List<Todo> todos;

  const TodoList({
    super.key,
    required this.todos,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final horizontalPadding = ResponsiveHelper.getResponsiveHorizontalPadding(context);

    return ListView.builder(
      padding: EdgeInsets.only(
        left: horizontalPadding.left,
        right: horizontalPadding.right,
        top: isMobile ? 8 : 12,
        bottom: isMobile ? 80 : 100, // Space for FAB
      ),
      itemCount: todos.length,
      itemBuilder: (context, index) {
        final todo = todos[index];
        return AnimatedListItem(
          index: index,
          delay: const Duration(milliseconds: 50),
          child: Container(
            margin: EdgeInsets.only(bottom: isMobile ? 8 : 12),
            child: Dismissible(
              key: Key(todo.id),
              direction: DismissDirection.endToStart,
              background: _buildDismissBackground(context, isMobile),
              confirmDismiss: (direction) async {
                return await _showDeleteConfirmation(context, todo);
              },
              onDismissed: (direction) {
                _handleTodoDismissed(context, todo);
              },
              child: TodoItem(
                todo: todo,
                onToggle: () {
                  context.read<TodoBloc>().add(ToggleTodo(todo));
                },
                onDelete: () {
                  _showDeleteDialog(context, todo);
                },
              ),
            ),
          ),
        );
      },
    );
  }

  /// Build responsive dismiss background
  Widget _buildDismissBackground(BuildContext context, bool isMobile) {
    return Container(
      alignment: Alignment.centerRight,
      padding: EdgeInsets.only(right: isMobile ? 16 : 24),
      margin: EdgeInsets.symmetric(vertical: isMobile ? 2 : 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.error.withOpacity(0.8),
            AppColors.error,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.error.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.delete_sweep,
            color: AppColors.white,
            size: isMobile ? 24 : 28,
          ),
          SizedBox(height: isMobile ? 4 : 6),
          Text(
            'Delete',
            style: TextStyle(
              color: AppColors.white,
              fontSize: isMobile ? 12 : 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Handle todo dismissal with enhanced feedback
  void _handleTodoDismissed(BuildContext context, Todo todo) {
    context.read<TodoBloc>().add(DeleteTodo(todo.id));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.delete, color: AppColors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${todo.title} deleted',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: ResponsiveHelper.getResponsiveHorizontalPadding(context),
        action: SnackBarAction(
          label: 'Undo',
          textColor: AppColors.white,
          backgroundColor: AppColors.white.withOpacity(0.2),
          onPressed: () {
            // Add the todo back with same properties
            context.read<TodoBloc>().add(AddTodo(todo.title));
          },
        ),
      ),
    );
  }

  /// Show responsive delete confirmation dialog
  Future<bool?> _showDeleteConfirmation(BuildContext context, Todo todo) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: AppColors.warning,
              size: isMobile ? 24 : 28,
            ),
            SizedBox(width: isMobile ? 8 : 12),
            Text(
              'Delete Todo',
              style: TextStyle(
                fontSize: isMobile ? 18 : 20,
                fontWeight: FontWeight.bold,
                color: AppColors.grey800,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${todo.title}"? This action cannot be undone.',
          style: TextStyle(
            fontSize: isMobile ? 14 : 16,
            color: AppColors.grey600,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.grey600,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 20,
                vertical: isMobile ? 8 : 12,
              ),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(fontSize: isMobile ? 14 : 16),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.white,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 20,
                vertical: isMobile ? 8 : 12,
              ),
            ),
            child: Text(
              'Delete',
              style: TextStyle(
                fontSize: isMobile ? 14 : 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Show responsive delete dialog for tap action
  void _showDeleteDialog(BuildContext context, Todo todo) {
    _showDeleteConfirmation(context, todo).then((confirmed) {
      if (confirmed == true) {
        _handleTodoDismissed(context, todo);
      }
    });
  }
}
