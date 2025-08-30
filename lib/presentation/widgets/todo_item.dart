import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../../data/models/todo.dart';
import 'common/app_card.dart';

/// Responsive todo item widget with smooth animations
class TodoItem extends StatefulWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const TodoItem({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  State<TodoItem> createState() => _TodoItemState();
}

class _TodoItemState extends State<TodoItem>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _completionController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _completionAnimation;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    // Scale animation for tap feedback
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    // Completion animation for status changes
    _completionController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));

    _completionAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _completionController,
      curve: Curves.easeInOut,
    ));

    _colorAnimation = ColorTween(
      begin: AppColors.white,
      end: AppColors.grey50,
    ).animate(_completionController);

    // Set initial animation state based on todo completion
    if (widget.todo.isDone) {
      _completionController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(TodoItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Animate when completion status changes
    if (oldWidget.todo.isDone != widget.todo.isDone) {
      if (widget.todo.isDone) {
        _completionController.forward();
      } else {
        _completionController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _completionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return AnimatedBuilder(
      animation: Listenable.merge([_scaleController, _completionController]),
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: AppCard(
            onTap: _handleTap,
            backgroundColor: _colorAnimation.value,
            elevation: widget.todo.isDone ? 1 : 2,
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            child: _buildTodoContent(context, isMobile),
          ),
        );
      },
    );
  }

  /// Build the main content of the todo item
  Widget _buildTodoContent(BuildContext context, bool isMobile) {
    return Row(
      children: [
        // Animated Checkbox
        _buildAnimatedCheckbox(isMobile),

        SizedBox(width: isMobile ? 12 : 16),

        // Todo Content
        Expanded(
          child: _buildTodoText(isMobile),
        ),

        // Status Badge and Actions
        _buildStatusAndActions(context, isMobile),
      ],
    );
  }

  /// Build animated checkbox with responsive sizing
  Widget _buildAnimatedCheckbox(bool isMobile) {
    final size = isMobile ? 22.0 : 26.0;

    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: widget.todo.isDone ? AppColors.primaryColor : AppColors.grey400,
            width: 2,
          ),
          color: widget.todo.isDone ? AppColors.primaryColor : Colors.transparent,
        ),
        child: widget.todo.isDone
            ? Icon(
                Icons.check,
                size: isMobile ? 14 : 16,
                color: AppColors.white,
              )
            : null,
      ),
    );
  }

  /// Build todo text content with animations
  Widget _buildTodoText(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 300),
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(
            decoration: widget.todo.isDone
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: widget.todo.isDone ? AppColors.grey500 : AppColors.grey800,
            fontWeight: widget.todo.isDone ? FontWeight.normal : FontWeight.w500,
            fontSize: isMobile ? 16 : 18,
          ),
          child: Text(
            widget.todo.title,
            maxLines: isMobile ? 2 : 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        SizedBox(height: isMobile ? 4 : 6),

        Text(
          _formatDate(widget.todo.createdAt),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.grey500,
            fontSize: isMobile ? 11 : 12,
          ),
        ),
      ],
    );
  }

  /// Build status badge and action buttons
  Widget _buildStatusAndActions(BuildContext context, bool isMobile) {
    return Column(
      children: [
        // Status Badge
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 8 : 10,
            vertical: isMobile ? 4 : 6,
          ),
          decoration: BoxDecoration(
            color: widget.todo.isDone
                ? AppColors.success.withOpacity(0.1)
                : AppColors.blue225BFF.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.todo.isDone
                  ? AppColors.success.withOpacity(0.3)
                  : AppColors.blue225BFF.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Text(
            widget.todo.isDone ? 'Done' : 'Pending',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: widget.todo.isDone ? AppColors.success : AppColors.blue225BFF,
              fontWeight: FontWeight.w600,
              fontSize: isMobile ? 10 : 11,
            ),
          ),
        ),

        SizedBox(height: isMobile ? 6 : 8),

        // Delete Button
        GestureDetector(
          onTap: widget.onDelete,
          child: Container(
            padding: EdgeInsets.all(isMobile ? 6 : 8),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.error.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Icon(
              Icons.delete_outline,
              color: AppColors.error,
              size: isMobile ? 16 : 18,
            ),
          ),
        ),
      ],
    );
  }

  /// Handle tap with animation feedback
  void _handleTap() {
    _scaleController.forward().then((_) {
      _scaleController.reverse();
      widget.onToggle();
    });
  }

  /// Format date with relative time display
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
