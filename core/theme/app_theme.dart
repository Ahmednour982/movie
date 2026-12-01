import 'package:flutter/material.dart';
import 'package:movies/core/constants/app_colors.dart';

class AppTheme {
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.backgroundBlack,
    primaryColor: AppColors.primaryGold,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primaryGold,
      secondary: AppColors.primaryGold,
      surface: AppColors.cardBlack,
      background: AppColors.backgroundBlack,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.backgroundBlack,
      elevation: 0,
    ),
  );
}