import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive_helper.dart';

/// Responsive stats card widget with animated progress indicators
class StatsCard extends StatefulWidget {
  final int totalTodos;
  final int activeTodos;
  final int completedTodos;

  const StatsCard({
    super.key,
    required this.totalTodos,
    required this.activeTodos,
    required this.completedTodos,
  });

  @override
  State<StatsCard> createState() => _StatsCardState();
}

class _StatsCardState extends State<StatsCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    // Animation controller for progress bar animation
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    // Start animation when widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  @override
  void didUpdateWidget(StatsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Restart animation when stats change
    if (oldWidget.totalTodos != widget.totalTodos ||
        oldWidget.completedTodos != widget.completedTodos) {
      _animationController.reset();
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calculate completion rate for progress indicator
    final completionRate = widget.totalTodos > 0
        ? (widget.completedTodos / widget.totalTodos)
        : 0.0;

    // Responsive margins and padding
    final margin = ResponsiveHelper.getResponsivePadding(context);
    final padding = ResponsiveHelper.isMobile(context)
        ? const EdgeInsets.all(20)
        : const EdgeInsets.all(24);

    return Container(
      margin: margin,
      constraints: BoxConstraints(
        maxWidth: ResponsiveHelper.getMaxContentWidth(context),
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryColor.withOpacity(0.1),
              AppColors.primaryColor2.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primaryColor.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header with title and percentage
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Your Progress',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                      fontSize: ResponsiveHelper.isMobile(context) ? 20 : 24,
                    ),
                  ),
                ),
                AnimatedBuilder(
                  animation: _progressAnimation,
                  builder: (context, child) {
                    final animatedRate = completionRate * _progressAnimation.value;
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveHelper.isMobile(context) ? 12 : 16,
                        vertical: ResponsiveHelper.isMobile(context) ? 6 : 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primaryColor.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '${(animatedRate * 100).toInt()}%',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryColor,
                          fontSize: ResponsiveHelper.isMobile(context) ? 14 : 16,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),

            SizedBox(height: ResponsiveHelper.isMobile(context) ? 16 : 20),

            // Animated Progress Bar with proper track
            Container(
              height: ResponsiveHelper.isMobile(context) ? 8 : 10,
              decoration: BoxDecoration(
                color: AppColors.grey200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: AnimatedBuilder(
                animation: _progressAnimation,
                builder: (context, child) {
                  final animatedProgress = completionRate * _progressAnimation.value;
                  return Stack(
                    children: [
                      // Inactive track (full width background)
                      Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.grey200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      // Active progress (animated from left)
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: animatedProgress,
                        child: Container(
                          height: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [AppColors.primaryColor, AppColors.primaryColor2],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            SizedBox(height: ResponsiveHelper.isMobile(context) ? 16 : 20),

            // Responsive Stats Row
            ResponsiveHelper.isMobile(context)
                ? _buildMobileStatsLayout(context)
                : _buildDesktopStatsLayout(context),
          ],
        ),
      ),
    );
  }

  /// Build mobile stats layout (vertical or compact)
  Widget _buildMobileStatsLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildStatItem(
            context,
            icon: Icons.list_alt,
            label: 'Total',
            value: widget.totalTodos.toString(),
            color: AppColors.primaryColor,
          ),
        ),
        Container(
          width: 1,
          height: 40,
          color: AppColors.grey300,
        ),
        Expanded(
          child: _buildStatItem(
            context,
            icon: Icons.pending_actions,
            label: 'Active',
            value: widget.activeTodos.toString(),
            color: AppColors.blue225BFF,
          ),
        ),
        Container(
          width: 1,
          height: 40,
          color: AppColors.grey300,
        ),
        Expanded(
          child: _buildStatItem(
            context,
            icon: Icons.check_circle,
            label: 'Done',
            value: widget.completedTodos.toString(),
            color: AppColors.success,
          ),
        ),
      ],
    );
  }

  /// Build desktop stats layout (more spacious)
  Widget _buildDesktopStatsLayout(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatItem(
          context,
          icon: Icons.list_alt,
          label: 'Total Tasks',
          value: widget.totalTodos.toString(),
          color: AppColors.primaryColor,
        ),
        Container(
          width: 2,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.grey300,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        _buildStatItem(
          context,
          icon: Icons.pending_actions,
          label: 'Active',
          value: widget.activeTodos.toString(),
          color: AppColors.blue225BFF,
        ),
        Container(
          width: 2,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.grey300,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        _buildStatItem(
          context,
          icon: Icons.check_circle,
          label: 'Completed',
          value: widget.completedTodos.toString(),
          color: AppColors.success,
        ),
      ],
    );
  }

  /// Build individual stat item with responsive design
  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return AnimatedBuilder(
      animation: _progressAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * _progressAnimation.value),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(isMobile ? 8 : 12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: color.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: isMobile ? 20 : 24,
                ),
              ),
              SizedBox(height: isMobile ? 6 : 8),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: isMobile ? 18 : 22,
                ),
              ),
              SizedBox(height: isMobile ? 2 : 4),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.grey600,
                  fontSize: isMobile ? 11 : 12,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}
