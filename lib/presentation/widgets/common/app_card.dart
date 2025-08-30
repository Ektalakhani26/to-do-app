import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive_helper.dart';

/// Common card widget with consistent styling and animations
class AppCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? backgroundColor;
  final double? elevation;
  final bool showShadow;
  final BorderRadius? borderRadius;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.elevation,
    this.showShadow = true,
    this.borderRadius,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    // Animation controller for card interactions
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _elevationAnimation = Tween<double>(
      begin: widget.elevation ?? 2.0,
      end: (widget.elevation ?? 2.0) + 2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Responsive padding and margin
    final defaultPadding = ResponsiveHelper.getResponsivePadding(context);
    final cardPadding = widget.padding ?? defaultPadding;
    final cardMargin = widget.margin ?? const EdgeInsets.symmetric(vertical: 4);

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            margin: cardMargin,
            child: Material(
              elevation: widget.showShadow ? _elevationAnimation.value : 0,
              borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
              color: widget.backgroundColor ?? Theme.of(context).cardColor,
              child: InkWell(
                onTap: widget.onTap != null ? _handleTap : null,
                onTapDown: widget.onTap != null ? (_) => _animationController.forward() : null,
                onTapUp: widget.onTap != null ? (_) => _animationController.reverse() : null,
                onTapCancel: widget.onTap != null ? () => _animationController.reverse() : null,
                borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
                child: Container(
                  padding: cardPadding,
                  decoration: BoxDecoration(
                    borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.grey200,
                      width: 0.5,
                    ),
                  ),
                  child: widget.child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Handle card tap with animation
  void _handleTap() {
    if (widget.onTap != null) {
      widget.onTap!();
    }
  }
}
