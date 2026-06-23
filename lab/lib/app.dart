import 'package:eatup/presentation/screens/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'core/constants/app_colors.dart';

class EatUPApp extends StatelessWidget {
  const EatUPApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EatUP — Gestão de Restaurante',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.orange,
          background: AppColors.bg,
        ),
        scaffoldBackgroundColor: AppColors.bg,
        dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1, space: 1),
      ),
      home: const DashboardScreen(),
    );
  }
}
