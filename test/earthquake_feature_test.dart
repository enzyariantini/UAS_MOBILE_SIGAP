import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:uas_mobile_sigap/core/theme/app_theme.dart';
import 'package:uas_mobile_sigap/features/earthquake/models/earthquake_model.dart';
import 'package:uas_mobile_sigap/features/earthquake/providers/earthquake_provider.dart';
import 'package:uas_mobile_sigap/features/earthquake/repositories/earthquake_repository.dart';
import 'package:uas_mobile_sigap/features/earthquake/screens/earthquake_detail_screen.dart';
import 'package:uas_mobile_sigap/features/earthquake/screens/earthquake_list_screen.dart';
import 'package:uas_mobile_sigap/features/home/screens/home_screen.dart';
import 'package:uas_mobile_sigap/features/sos/providers/emergency_provider.dart';
import 'package:uas_mobile_sigap/features/sos/repositories/emergency_repository.dart';

class _FailingEarthquakeRepository extends EarthquakeRepository {
  bool shouldFail = true;

  @override
  List<EarthquakeModel> getEarthquakes() {
    if (shouldFail) return const [];
    return super.getEarthquakes();
  }

  @override
  Future<List<EarthquakeModel>> fetchEarthquakes() async {
    if (shouldFail) {
      throw const EarthquakeRepositoryException(
        'Koneksi ke server gagal (simulasi).',
      );
    }
    return super.fetchEarthquakes();
  }
}

void main() {
  test('EarthquakeModel.fromMap safely handles null and optional fields', () {
    final model = EarthquakeModel.fromMap({
      'id': null,
      'location': '',
      'region': null,
      'magnitude': '4,8',
      'depth': null,
      'dateTime': '18/12/2026, 09:05',
      'description': null,
      'impact': null,
      'source': null,
      'tsunamiPotential': null,
    });

    expect(model.id, '');
    expect(model.displayLocation, 'Lokasi belum tersedia');
    expect(model.displayRegion, 'Wilayah belum tersedia');
    expect(model.formattedMagnitude, 'M 4.8');
    expect(model.formattedDepth, 'Belum tersedia');
    expect(model.formattedDateTime, '18 Des 2026, 09:05');
    expect(model.displayTsunamiPotential, 'Belum ada informasi potensi tsunami');
  });

  test('EarthquakeRepository sorts newest earthquake first', () {
    final repository = EarthquakeRepository();
    repository.addEarthquake(
      const EarthquakeModel(
        id: '3',
        location: 'Wilayah Baru',
        region: 'Data simulasi',
        magnitude: 5.0,
        depth: 12,
        dateTime: '19 Desember 2026, 08:00 WITA',
        description: 'Data terbaru.',
        impact: 'Simulasi.',
        source: 'Data Simulasi',
      ),
    );

    final list = repository.getEarthquakes();
    expect(list.first.id, '3');
    expect(list[1].id, '1');
    expect(list.last.id, '2');
  });

  testWidgets('EarthquakeListScreen shows error state and recovers on retry', (
    WidgetTester tester,
  ) async {
    final repo = _FailingEarthquakeRepository();
    final provider = EarthquakeProvider(repo);

    await tester.pumpWidget(
      ChangeNotifierProvider<EarthquakeProvider>.value(
        value: provider,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const EarthquakeListScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Gagal Memuat Data'), findsOneWidget);
    expect(find.text('Koneksi ke server gagal (simulasi).'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);

    repo.shouldFail = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Wilayah A'), findsOneWidget);
    expect(find.text('Wilayah B'), findsOneWidget);
  });

  testWidgets('Navigation to detail and back preserves HomeScreen and SOS', (
    WidgetTester tester,
  ) async {
    final emergencyProvider = EmergencyProvider(EmergencyRepository());
    final earthquakeProvider = EarthquakeProvider(EarthquakeRepository());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<EarthquakeProvider>.value(
            value: earthquakeProvider,
          ),
          ChangeNotifierProvider<EmergencyProvider>.value(
            value: emergencyProvider,
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      ),
    );

    await tester.tap(find.text('INFORMASI GEMPA'));
    await tester.pumpAndSettle();

    expect(find.byType(EarthquakeListScreen), findsOneWidget);

    await tester.tap(find.text('Wilayah A'));
    await tester.pumpAndSettle();

    expect(find.byType(EarthquakeDetailScreen), findsOneWidget);
    expect(find.text('Magnitudo 4.2'), findsOneWidget);
    expect(find.text('10 km'), findsWidgets);
    expect(find.text('Tidak berpotensi tsunami (simulasi)'), findsWidgets);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(EarthquakeListScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(emergencyProvider.contacts.length, 5);
  });
}
