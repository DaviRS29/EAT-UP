import 'package:flutter/material.dart';
import 'presentation/screens/login_screen.dart';

void main() => runApp(const GarcomApp());

class GarcomApp extends StatelessWidget {
  const GarcomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EatUP Garçom',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF97316),
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
