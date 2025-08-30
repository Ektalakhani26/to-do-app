import 'package:flutter/material.dart';

/// App color constants for consistent theming
class AppColors {
  // Primary brand colors
  static const Color primaryColor = Color(0xff0345A2);
  static const Color primaryColor2 = Color(0xff006CD1);
  static const Color blue225BFF = Color(0xff225BFF);
  static const Color blue1434A7 = Color(0xff1434A7);
  
  // Semantic colors
  static const Color success = Color(0xff10B981);
  static const Color warning = Color(0xffF59E0B);
  static const Color error = Color(0xffEF4444);
  
  // Neutral colors
  static const Color white = Color(0xffFFFFFF);
  static const Color black = Color(0xff000000);
  static const Color grey50 = Color(0xffF9FAFB);
  static const Color grey100 = Color(0xffF3F4F6);
  static const Color grey200 = Color(0xffE5E7EB);
  static const Color grey300 = Color(0xffD1D5DB);
  static const Color grey400 = Color(0xff9CA3AF);
  static const Color grey500 = Color(0xff6B7280);
  static const Color grey600 = Color(0xff4B5563);
  static const Color grey700 = Color(0xff374151);
  static const Color grey800 = Color(0xff1F2937);
  static const Color grey900 = Color(0xff111827);
}

/// Extension for creating gradient combinations
extension AppColorsExtension on AppColors {
  static LinearGradient get primaryGradient => const LinearGradient(
    colors: [AppColors.primaryColor, AppColors.primaryColor2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static LinearGradient get blueGradient => const LinearGradient(
    colors: [AppColors.blue225BFF, AppColors.blue1434A7],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
