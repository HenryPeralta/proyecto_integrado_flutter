import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFFF3EFEA);
  static const textPrimary = Color(0xFF4A3B32);
  static const textSecondary = Color(0xFF9A8C84);
  static const shadowDark = Color(0xFFD3C9C0);
  static const shadowLight = Color(0xFFFFFFFF);
  static const orange = Color(0xFFFF4E00);
  static const amber = Color(0xFFEC9F05);
}

class AppShadows {
  static const raised = [
    BoxShadow(
      color: AppColors.shadowDark,
      offset: Offset(6, 6),
      blurRadius: 14,
    ),
    BoxShadow(
      color: AppColors.shadowLight,
      offset: Offset(-6, -6),
      blurRadius: 14,
    ),
  ];

  static const soft = [
    BoxShadow(color: AppColors.shadowDark, offset: Offset(3, 3), blurRadius: 8),
    BoxShadow(
      color: AppColors.shadowLight,
      offset: Offset(-3, -3),
      blurRadius: 8,
    ),
  ];
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.orange,
      surface: AppColors.background,
    ),
    textTheme: ThemeData.light().textTheme.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    ),
  );
}
