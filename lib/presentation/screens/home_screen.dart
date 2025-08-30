import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';
import '../widgets/common/animated_page_transition.dart';
import '../widgets/todo_list.dart';
import '../widgets/filter_chips.dart';
import '../widgets/stats_card.dart';
import 'add_todo_screen.dart';

/// Responsive home screen with adaptive layout
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          if (state is TodoLoading) {
            return _buildLoadingState(context);
          }

          if (state is TodoError) {
            return _buildErrorState(context, state.message);
          }

          if (state is TodoLoaded) {
            return _buildLoadedState(context, state);
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: _buildFloatingActionButton(context),
    );
  }

  /// Build responsive app bar
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(
        'Todo App',
        style: TextStyle(
          fontSize: ResponsiveHelper.isMobile(context) ? 20 : 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      elevation: 0,
      backgroundColor: AppColors.primaryColor,
      foregroundColor: AppColors.white,
    );
  }

  /// Build responsive floating action button
  Widget _buildFloatingActionButton(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return FloatingActionButton.extended(
      onPressed: () => _navigateToAddTodo(context),
      backgroundColor: AppColors.primaryColor,
      foregroundColor: AppColors.white,
      icon: Icon(
        Icons.add,
        size: isMobile ? 20 : 24,
      ),
      label: Text(
        'Add Todo',
        style: TextStyle(
          fontSize: isMobile ? 14 : 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Build loading state with responsive design
  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppColors.primaryColor,
            strokeWidth: ResponsiveHelper.isMobile(context) ? 3 : 4,
          ),
          SizedBox(height: ResponsiveHelper.isMobile(context) ? 16 : 24),
          Text(
            'Loading your todos...',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.grey600,
              fontSize: ResponsiveHelper.isMobile(context) ? 16 : 18,
            ),
          ),
        ],
      ),
    );
  }

  /// Build error state with responsive design
  Widget _buildErrorState(BuildContext context, String message) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return Center(
      child: Padding(
        padding: ResponsiveHelper.getResponsivePadding(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: isMobile ? 64 : 80,
              color: AppColors.error,
            ),
            SizedBox(height: isMobile ? 16 : 24),
            Text(
              'Oops! Something went wrong',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: isMobile ? 20 : 24,
                fontWeight: FontWeight.bold,
                color: AppColors.grey800,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isMobile ? 8 : 12),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: isMobile ? 14 : 16,
                color: AppColors.grey600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: isMobile ? 16 : 24),
            ElevatedButton(
              onPressed: () => context.read<TodoBloc>().add(LoadTodos()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 24 : 32,
                  vertical: isMobile ? 12 : 16,
                ),
              ),
              child: Text(
                'Retry',
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build loaded state with responsive layout
  Widget _buildLoadedState(BuildContext context, TodoLoaded state) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return Center(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: ResponsiveHelper.getMaxContentWidth(context),
        ),
        child: Column(
          children: [
            // Stats Card with animation
            AnimatedListItem(
              index: 0,
              child: StatsCard(
                totalTodos: state.todos.length,
                activeTodos: state.activeCount,
                completedTodos: state.completedCount,
              ),
            ),

            // Filter Chips with animation
            AnimatedListItem(
              index: 1,
              child: FilterChips(currentFilter: state.filter),
            ),

            // Todo List with animated transition
            Expanded(
              child: AnimatedFilterTransition(
                filterKey: state.filter.toString(),
                currentFilter: state.filter.toString(),
                child: state.filteredTodos.isEmpty
                    ? _buildEmptyState(context, state.filter)
                    : TodoList(todos: state.filteredTodos),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build responsive empty state
  Widget _buildEmptyState(BuildContext context, TodoFilter filter) {
    final isMobile = ResponsiveHelper.isMobile(context);
    String message;
    IconData icon;

    switch (filter) {
      case TodoFilter.active:
        message = 'No active todos!\nTime to add some tasks.';
        icon = Icons.check_circle_outline;
        break;
      case TodoFilter.completed:
        message = 'No completed todos yet.\nGet started on your tasks!';
        icon = Icons.pending_actions;
        break;
      case TodoFilter.all:
      default:
        message = 'No todos yet!\nTap the + button to add your first todo.';
        icon = Icons.note_add;
        break;
    }

    return Center(
      child: Padding(
        padding: ResponsiveHelper.getResponsivePadding(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(isMobile ? 20 : 24),
              decoration: BoxDecoration(
                color: AppColors.grey100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: isMobile ? 60 : 80,
                color: AppColors.grey400,
              ),
            ),
            SizedBox(height: isMobile ? 20 : 28),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.grey600,
                fontSize: isMobile ? 16 : 18,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Navigate to add todo screen with custom animation
  void _navigateToAddTodo(BuildContext context) {
    Navigator.of(context).push(
      AnimatedPageTransition(
        child: const AddTodoScreen(),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      ),
    );
  }
}
