
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/reports/providers/report_provider.dart';
import 'features/reports/repositories/report_repository.dart';

void main() {
  runApp(const SIGAPApp());
}

class SIGAPApp extends StatelessWidget {
  const SIGAPApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ReportProvider(ReportRepository()),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SIGAP',
        theme: AppTheme.lightTheme,
        home: const LoginScreen(),
      ),
    );
  }
}
