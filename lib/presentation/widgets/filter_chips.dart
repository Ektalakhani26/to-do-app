import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import 'common/animated_page_transition.dart';

/// Responsive filter chips widget with smooth animations
class FilterChips extends StatelessWidget {
  final TodoFilter currentFilter;

  const FilterChips({
    super.key,
    required this.currentFilter,
  });

  @override
  Widget build(BuildContext context) {
    // Responsive padding based on screen size
    final horizontalPadding = ResponsiveHelper.isMobile(context) ? 16.0 : 24.0;
    final verticalPadding = ResponsiveHelper.isMobile(context) ? 8.0 : 12.0;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: ResponsiveHelper.isMobile(context)
          ? _buildMobileLayout(context)
          : _buildTabletDesktopLayout(context),
    );
  }

  /// Build mobile layout with stacked chips
  Widget _buildMobileLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildFilterChip(
            context,
            label: 'All',
            filter: TodoFilter.all,
            icon: Icons.list,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildFilterChip(
            context,
            label: 'Active',
            filter: TodoFilter.active,
            icon: Icons.pending_actions,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildFilterChip(
            context,
            label: 'Done',
            filter: TodoFilter.completed,
            icon: Icons.check_circle,
          ),
        ),
      ],
    );
  }

  /// Build tablet/desktop layout with centered chips
  Widget _buildTabletDesktopLayout(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildFilterChip(
          context,
          label: 'All Tasks',
          filter: TodoFilter.all,
          icon: Icons.list,
        ),
        const SizedBox(width: 16),
        _buildFilterChip(
          context,
          label: 'Active',
          filter: TodoFilter.active,
          icon: Icons.pending_actions,
        ),
        const SizedBox(width: 16),
        _buildFilterChip(
          context,
          label: 'Completed',
          filter: TodoFilter.completed,
          icon: Icons.check_circle,
        ),
      ],
    );
  }

  /// Build individual filter chip with animations and responsive design
  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required TodoFilter filter,
    required IconData icon,
  }) {
    final isSelected = currentFilter == filter;
    final isMobile = ResponsiveHelper.isMobile(context);

    return GestureDetector(
      onTap: () {
        // Trigger filter change with haptic feedback
        context.read<TodoBloc>().add(FilterTodos(filter));
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 12 : 16,
          vertical: isMobile ? 8 : 10,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor : AppColors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isSelected ? AppColors.primaryColor : AppColors.grey600,
            width: isSelected ? 1.5 : 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.primaryColor.withOpacity(0.3)
                  : AppColors.grey400.withOpacity(0.4),
              blurRadius: isSelected ? 8 : 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: isMobile ? 16 : 18,
                color: isSelected ? AppColors.white : AppColors.grey800,
              ),
              if (!isMobile || label.length <= 6) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? AppColors.white : AppColors.grey800,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w600,
                      fontSize: isMobile ? 12 : 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
        ),
      ),
    );
  }
}
