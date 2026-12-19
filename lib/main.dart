import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';

import 'features/reports/providers/report_provider.dart';
import 'features/reports/repositories/report_repository.dart';

import 'features/earthquake/providers/earthquake_notification_provider.dart';
import 'features/earthquake/providers/earthquake_provider.dart';
import 'features/earthquake/repositories/earthquake_repository.dart';
import 'features/earthquake/services/earthquake_background_worker.dart';
import 'features/earthquake/services/earthquake_notification_service.dart';

import 'features/guide/providers/earthquake_guide_provider.dart';
import 'features/guide/repositories/earthquake_guide_repository.dart';

import 'features/evacuation/providers/evacuation_provider.dart';
import 'features/evacuation/repositories/evacuation_repository.dart';

import 'features/sos/providers/emergency_provider.dart';
import 'features/sos/repositories/emergency_repository.dart';

void main() {
  runApp(const SIGAPApp());
}

class SIGAPApp extends StatelessWidget {
  const SIGAPApp({super.key});

  @override
  Widget build(BuildContext context) {
    final earthquakeRepository = EarthquakeRepository();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ReportProvider(ReportRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => EarthquakeProvider(earthquakeRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => EarthquakeNotificationProvider(
            EarthquakeNotificationService(repository: earthquakeRepository),
            scheduler: WorkmanagerEarthquakeScheduler(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => EarthquakeGuideProvider(
            EarthquakeGuideRepository(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => EvacuationProvider(
            EvacuationRepository(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => EmergencyProvider(
            EmergencyRepository(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SIGAP',
        theme: AppTheme.lightTheme,
        home: const LoginScreen(),
      ),
    );
  }
}
