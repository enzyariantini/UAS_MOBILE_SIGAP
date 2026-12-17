
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';

void main() {
  runApp(const SIGAPApp());
}

class SIGAPApp extends StatelessWidget {
  const SIGAPApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SIGAP',
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}
