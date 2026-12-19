
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:uas_mobile_sigap/core/theme/app_theme.dart';
import 'package:uas_mobile_sigap/features/sos/providers/emergency_provider.dart';
import 'package:uas_mobile_sigap/features/sos/repositories/emergency_repository.dart';
import 'package:uas_mobile_sigap/features/sos/screens/sos_screen.dart';

void main() {
  test('EmergencyRepository returns all planned emergency contacts', () {
    final repository = EmergencyRepository();
    final contacts = repository.getEmergencyContacts();

    expect(contacts.length, 5);
    expect(
      contacts.map((c) => c.phone),
      ['112', '110', '119', '113', '115'],
    );
    expect(contacts.first.isPrimary, isTrue);
    expect(contacts.where((c) => c.isPrimary).length, 1);
  });

  test('EmergencyProvider exposes contacts from repository', () {
    final provider = EmergencyProvider(EmergencyRepository());

    expect(provider.contacts.length, 5);
    expect(provider.contacts.first.name, 'Panggilan Darurat');
  });

  testWidgets('SosScreen renders all emergency contacts',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => EmergencyProvider(EmergencyRepository()),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const SosScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(SosScreen), findsOneWidget);
    expect(find.text('SOS Darurat'), findsOneWidget);
    expect(find.text('Butuh Bantuan Segera?'), findsOneWidget);
    expect(find.text('Kontak Bantuan'), findsOneWidget);

    expect(find.text('Panggilan Darurat'), findsOneWidget);
    expect(find.text('Kepolisian'), findsOneWidget);
    expect(find.text('Ambulans'), findsOneWidget);
    expect(find.text('Pemadam Kebakaran'), findsOneWidget);
    expect(find.text('Basarnas'), findsOneWidget);

    expect(find.text('112'), findsOneWidget);
    expect(find.text('110'), findsOneWidget);
    expect(find.text('119'), findsOneWidget);
    expect(find.text('113'), findsOneWidget);
    expect(find.text('115'), findsOneWidget);

    expect(find.text('Hubungi Sekarang'), findsNWidgets(5));
    expect(find.text('Informasi Penting'), findsOneWidget);
  });
}
