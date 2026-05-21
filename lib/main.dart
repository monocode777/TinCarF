import 'package:flutter/material.dart';
import 'presentation/screens/login_screen.dart';

void main() {
  runApp(const TinCarApp());
}

class TinCarApp extends StatelessWidget {
  const TinCarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TinCar PRO',

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFFFC107),
          secondary: Color(0xFFFF9800),
        ),

        scaffoldBackgroundColor: const Color(0xFFF5F5F5),

        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      home: const LoginScreen(),
    );
  }
}