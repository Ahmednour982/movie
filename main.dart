import 'package:flutter/material.dart';
import 'package:movies/core/constants/app_colors.dart';
import 'package:movies/features/splash/presentation/screens/splash_screen.dart';

void main() {
  runApp(const MoviesApp());
}

class MoviesApp extends StatelessWidget {
  const MoviesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Route Movies',
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.backgroundBlack,
        primaryColor: AppColors.primaryGold,
        colorScheme: ColorScheme.dark(
          primary: AppColors.primaryGold,
          secondary: AppColors.primaryGold,
          surface: AppColors.cardBlack,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}