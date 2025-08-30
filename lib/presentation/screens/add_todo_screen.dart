import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive_helper.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../widgets/common/app_button.dart';

/// Responsive add todo screen with enhanced animations
class AddTodoScreen extends StatefulWidget {
  const AddTodoScreen({super.key});

  @override
  State<AddTodoScreen> createState() => _AddTodoScreenState();
}

class _AddTodoScreenState extends State<AddTodoScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  late AnimationController _animationController;
  late AnimationController _heroController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _heroScaleAnimation;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Main animation controller for screen entrance
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Hero animation controller for icon
    _heroController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
    ));

    _heroScaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _heroController,
      curve: Curves.elasticOut,
    ));

    // Start animations
    _animationController.forward();
    _heroController.forward();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _animationController.dispose();
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return Scaffold(
      appBar: _buildAppBar(context, isMobile),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Center(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: ResponsiveHelper.getMaxContentWidth(context),
              ),
              child: SingleChildScrollView(
                padding: ResponsiveHelper.getResponsivePadding(context),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: isMobile ? 32 : 48),

                      // Animated Hero Icon
                      _buildHeroIcon(context, isMobile),

                      SizedBox(height: isMobile ? 24 : 32),

                      // Title Text
                      Text(
                        'What needs to be done?',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: isMobile ? 22 : 26,
                          color: AppColors.grey800,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: isMobile ? 24 : 32),

                      // Responsive Title Input
                      _buildTitleInput(context, isMobile),

                      SizedBox(height: isMobile ? 24 : 32),

                      // Responsive Action Buttons
                      _buildActionButtons(context, isMobile),

                      SizedBox(height: isMobile ? 32 : 48),

                      // Tips Section
                      _buildTipsSection(context, isMobile),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build responsive app bar
  PreferredSizeWidget _buildAppBar(BuildContext context, bool isMobile) {
    return AppBar(
      title: Text(
        'Add New Todo',
        style: TextStyle(
          fontSize: isMobile ? 18 : 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      elevation: 0,
      backgroundColor: AppColors.primaryColor,
      foregroundColor: AppColors.white,
      leading: IconButton(
        onPressed: () => Navigator.of(context).pop(),
        icon: Icon(
          Icons.arrow_back_ios,
          size: isMobile ? 20 : 24,
        ),
      ),
    );
  }

  /// Build animated hero icon
  Widget _buildHeroIcon(BuildContext context, bool isMobile) {
    final size = isMobile ? 80.0 : 100.0;

    return Center(
      child: ScaleTransition(
        scale: _heroScaleAnimation,
        child: Hero(
          tag: 'add_todo_icon',
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryColor, AppColors.primaryColor2],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              Icons.add_task,
              size: isMobile ? 40 : 50,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }

  /// Build responsive title input field
  Widget _buildTitleInput(BuildContext context, bool isMobile) {
    return TextFormField(
      controller: _titleController,
      autofocus: true,
      maxLength: 100,
      style: TextStyle(
        fontSize: isMobile ? 16 : 18,
      ),
      decoration: InputDecoration(
        labelText: 'Todo Title',
        hintText: 'Enter your todo here...',
        prefixIcon: Icon(
          Icons.edit,
          color: AppColors.primaryColor,
          size: isMobile ? 20 : 24,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.grey300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
        ),
        filled: true,
        fillColor: AppColors.grey50,
        contentPadding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 20,
          vertical: isMobile ? 16 : 20,
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter a todo title';
        }
        if (value.trim().length < 3) {
          return 'Title must be at least 3 characters long';
        }
        return null;
      },
      onFieldSubmitted: (_) => _saveTodo(),
    );
  }

  /// Build responsive action buttons
  Widget _buildActionButtons(BuildContext context, bool isMobile) {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            text: 'Cancel',
            onPressed: () => Navigator.of(context).pop(),
            isOutlined: true,
            backgroundColor: AppColors.primaryColor,
            textColor: AppColors.primaryColor,
          ),
        ),
        SizedBox(width: isMobile ? 12 : 16),
        Expanded(
          child: AppButton(
            text: 'Add Todo',
            onPressed: _saveTodo,
            isLoading: _isLoading,
            icon: Icons.add_task,
            backgroundColor: AppColors.primaryColor,
            textColor: AppColors.white,
          ),
        ),
      ],
    );
  }

  /// Build tips section with responsive design
  Widget _buildTipsSection(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: AppColors.blue225BFF.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.blue225BFF.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lightbulb_outline,
            color: AppColors.blue225BFF,
            size: isMobile ? 20 : 24,
          ),
          SizedBox(width: isMobile ? 12 : 16),
          Expanded(
            child: Text(
              'Tip: Keep your todos specific and actionable for better productivity!',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: isMobile ? 12 : 14,
                color: AppColors.grey700,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Save todo with loading state and validation
  void _saveTodo() async {
    if (_formKey.currentState!.validate() && !_isLoading) {
      setState(() {
        _isLoading = true;
      });

      final title = _titleController.text.trim();
      context.read<TodoBloc>().add(AddTodo(title));

      // Simulate network delay for better UX
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        // Show success feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.white),
                const SizedBox(width: 12),
                const Text('Todo added successfully!'),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            margin: ResponsiveHelper.getResponsiveHorizontalPadding(context),
          ),
        );

        Navigator.of(context).pop();
      }
    }
  }
}
