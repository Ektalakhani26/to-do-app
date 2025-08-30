import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive_helper.dart';

/// Common button widget with consistent styling and animations
class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.width,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    // Animation controller for button press feedback
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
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
    // Responsive padding based on screen size
    final padding = ResponsiveHelper.isMobile(context)
        ? const EdgeInsets.symmetric(vertical: 16, horizontal: 24)
        : const EdgeInsets.symmetric(vertical: 18, horizontal: 32);

    return ScaleTransition(
      scale: _scaleAnimation,
      child: SizedBox(
        width: widget.width,
        child: widget.isOutlined ? _buildOutlinedButton(padding) : _buildElevatedButton(padding),
      ),
    );
  }

  /// Build elevated button variant
  Widget _buildElevatedButton(EdgeInsets padding) {
    return ElevatedButton(
      onPressed: widget.isLoading ? null : _handlePress,
      style: ElevatedButton.styleFrom(
        backgroundColor: widget.backgroundColor ?? AppColors.primaryColor,
        foregroundColor: widget.textColor ?? AppColors.white,
        padding: padding,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 2,
      ),
      child: _buildButtonContent(),
    );
  }

  /// Build outlined button variant
  Widget _buildOutlinedButton(EdgeInsets padding) {
    return OutlinedButton(
      onPressed: widget.isLoading ? null : _handlePress,
      style: OutlinedButton.styleFrom(
        foregroundColor: widget.textColor ?? AppColors.primaryColor,
        padding: padding,
        side: BorderSide(
          color: widget.backgroundColor ?? AppColors.primaryColor,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  /// Build button content with loading state
  Widget _buildButtonContent() {
    if (widget.isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            widget.isOutlined ? AppColors.primaryColor : AppColors.white,
          ),
        ),
      );
    }

    if (widget.icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.icon, size: 20),
          const SizedBox(width: 8),
          Text(widget.text),
        ],
      );
    }

    return Text(widget.text);
  }

  /// Handle button press with animation
  void _handlePress() {
    if (widget.onPressed != null) {
      _animationController.forward().then((_) {
        _animationController.reverse();
        widget.onPressed!();
      });
    }
  }
}
