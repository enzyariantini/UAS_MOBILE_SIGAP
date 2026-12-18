import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:uas_mobile_sigap/core/theme/app_theme.dart';
import 'package:uas_mobile_sigap/features/admin/screens/admin_dashboard_screen.dart';
import 'package:uas_mobile_sigap/features/admin/screens/admin_earthquake_screen.dart';
import 'package:uas_mobile_sigap/features/admin/screens/admin_login_screen.dart';
import 'package:uas_mobile_sigap/features/auth/screens/login_screen.dart';
import 'package:uas_mobile_sigap/features/earthquake/providers/earthquake_provider.dart';
import 'package:uas_mobile_sigap/features/earthquake/repositories/earthquake_repository.dart';
import 'package:uas_mobile_sigap/features/earthquake/screens/earthquake_list_screen.dart';
import 'package:uas_mobile_sigap/features/home/screens/home_screen.dart';
import 'package:uas_mobile_sigap/main.dart';

void main() {
  void setLargeTestScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget buildTestApp(EarthquakeProvider provider, Widget home) {
    return ChangeNotifierProvider<EarthquakeProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: home,
      ),
    );
  }

  Future<void> hideKeyboard(WidgetTester tester) async {
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(
    WidgetTester tester,
    Finder finder,
  ) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> login(
    WidgetTester tester, {
    required String email,
    required String password,
  }) async {
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      email,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      password,
    );

    await hideKeyboard(tester);

    await tapVisible(tester, find.text('MASUK'));
  }

  testWidgets(
    'Admin Add button creates new earthquake and shows on list',
    (WidgetTester tester) async {
      final repository = EarthquakeRepository();
      final provider = EarthquakeProvider(repository);

      await tester.pumpWidget(
        buildTestApp(provider, const AdminEarthquakeScreen()),
      );

      expect(find.text('+ Tambah Informasi Gempa'), findsOneWidget);
      expect(find.text('EDIT'), findsNWidgets(2));
      expect(find.text('HAPUS'), findsNWidgets(2));

      await tapVisible(
        tester,
        find.text('+ Tambah Informasi Gempa'),
      );

      expect(find.text('Tambah Informasi Gempa'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Lokasi Gempa'),
        'Wilayah C',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Wilayah'),
        'Sulawesi (Simulasi)',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Magnitudo'),
        '5.1',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kedalaman (km)'),
        '12',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tanggal dan Waktu'),
        '18 Desember 2026, 19:00 WITA',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Deskripsi'),
        'Gempa simulasi baru untuk pengujian.',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Dampak'),
        'Belum ada dampak (simulasi).',
      );

      await hideKeyboard(tester);

      await tapVisible(
        tester,
        find.text('Simpan Data'),
      );

      expect(find.text('Kelola Informasi Gempa'), findsOneWidget);
      expect(find.text('Wilayah C'), findsOneWidget);
      expect(find.text('EDIT'), findsNWidgets(3));
      expect(find.text('HAPUS'), findsNWidgets(3));
    },
  );

  testWidgets(
    'Admin Edit updates existing earthquake and preserves ID',
    (WidgetTester tester) async {
      final repository = EarthquakeRepository();
      final provider = EarthquakeProvider(repository);

      await tester.pumpWidget(
        buildTestApp(provider, const AdminEarthquakeScreen()),
      );

      expect(find.text('Wilayah A'), findsOneWidget);

      final originalId = provider.earthquakes.first.id;

      await tapVisible(tester, find.text('EDIT').first);

      expect(find.text('Edit Informasi Gempa'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Lokasi Gempa'),
        'Wilayah A Diperbarui',
      );

      await hideKeyboard(tester);

      await tapVisible(
        tester,
        find.text('Simpan Perubahan'),
      );

      expect(find.text('Kelola Informasi Gempa'), findsOneWidget);
      expect(find.text('Wilayah A Diperbarui'), findsOneWidget);
      expect(find.text('Wilayah A'), findsNothing);

      expect(
        provider.getEarthquakeById(originalId)?.location,
        'Wilayah A Diperbarui',
      );
    },
  );

  testWidgets(
    'Admin Delete cancels on BATAL and deletes on YA, HAPUS',
    (WidgetTester tester) async {
      final repository = EarthquakeRepository();
      final provider = EarthquakeProvider(repository);

      await tester.pumpWidget(
        buildTestApp(provider, const AdminEarthquakeScreen()),
      );

      expect(provider.earthquakes.length, 2);

      await tapVisible(tester, find.text('HAPUS').first);

      expect(find.text('Hapus Informasi Gempa'), findsOneWidget);
      expect(find.text('BATAL'), findsOneWidget);
      expect(find.text('YA, HAPUS'), findsOneWidget);

      await tester.tap(find.text('BATAL'));
      await tester.pumpAndSettle();

      expect(provider.earthquakes.length, 2);
      expect(find.text('Wilayah A'), findsOneWidget);

      await tapVisible(tester, find.text('HAPUS').first);
      await tester.tap(find.text('YA, HAPUS'));
      await tester.pumpAndSettle();

      expect(provider.earthquakes.length, 1);
      expect(find.text('Wilayah A'), findsNothing);
      expect(find.text('Wilayah B'), findsOneWidget);
    },
  );

  testWidgets(
    'LoginScreen separates Admin and User dashboards and prevents cross-role access',
    (WidgetTester tester) async {
      setLargeTestScreen(tester);

      await tester.pumpWidget(const SIGAPApp());

      // Login Admin dengan password salah.
      await login(
        tester,
        email: 'admin@sigap.id',
        password: 'salah123',
      );

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      expect(find.byType(AdminDashboardScreen), findsNothing);

      // Login Admin dengan password benar.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'admin123',
      );

      await hideKeyboard(tester);
      await tapVisible(tester, find.text('MASUK'));

      expect(find.byType(AdminDashboardScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      expect(find.text('Halo, Pengguna!'), findsNothing);
      expect(find.text('Dashboard Admin'), findsOneWidget);
      expect(find.text('Halo, Admin SIGAP!'), findsOneWidget);
      expect(find.text('+ Tambah Informasi Gempa'), findsOneWidget);
      expect(find.text('EDIT'), findsNWidgets(2));
      expect(find.text('HAPUS'), findsNWidgets(2));

      // Buka profil Admin.
      await tapVisible(tester, find.text('Profil Admin'));

      expect(find.text('Admin SIGAP'), findsOneWidget);

      // Logout melalui tombol pada AppBar.
      await tester.tap(find.byTooltip('Keluar Admin'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);

      // Login sebagai pengguna biasa.
      await login(
        tester,
        email: 'user@sigap.id',
        password: 'password123',
      );

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(AdminDashboardScreen), findsNothing);
      expect(find.text('Halo, Pengguna!'), findsOneWidget);
      expect(find.text('+ Tambah Informasi Gempa'), findsNothing);
      expect(find.text('EDIT'), findsNothing);
      expect(find.text('HAPUS'), findsNothing);

      // Logout pengguna.
      await tapVisible(tester, find.text('Profil'));
      await tapVisible(tester, find.text('KELUAR'));

      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets(
    'End-to-end AdminLoginScreen blocks non-admin and syncs CRUD with EarthquakeListScreen',
    (WidgetTester tester) async {
      setLargeTestScreen(tester);

      await tester.pumpWidget(const SIGAPApp());

      // Buka halaman login Admin.
      await tapVisible(
        tester,
        find.text('Masuk sebagai Admin'),
      );

      expect(find.byType(AdminLoginScreen), findsOneWidget);

      // Pengguna biasa tidak boleh masuk melalui login Admin.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Admin'),
        'user@sigap.id',
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password Admin'),
        'password123',
      );

      await hideKeyboard(tester);

      await tapVisible(
        tester,
        find.text('MASUK ADMIN'),
      );

      expect(find.byType(AdminLoginScreen), findsOneWidget);
      expect(find.byType(AdminDashboardScreen), findsNothing);

      // Login dengan akun Admin.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Admin'),
        'admin@sigap.id',
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password Admin'),
        'admin123',
      );

      await hideKeyboard(tester);

      await tapVisible(
        tester,
        find.text('MASUK ADMIN'),
      );

      expect(find.byType(AdminDashboardScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);

      // Edit data gempa pertama.
      await tapVisible(tester, find.text('EDIT').first);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Lokasi Gempa'),
        'Wilayah A Terkini',
      );

      await hideKeyboard(tester);

      await tapVisible(
        tester,
        find.text('Simpan Perubahan'),
      );

      // Tunggu SnackBar selesai.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Hapus data gempa kedua.
      await tapVisible(tester, find.text('HAPUS').last);

      await tester.tap(find.text('YA, HAPUS'));
      await tester.pumpAndSettle();

      // Logout Admin melalui AppBar.
      await tester.tap(find.byTooltip('Keluar Admin'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);

      // Login sebagai pengguna biasa.
      await login(
        tester,
        email: 'user@sigap.id',
        password: 'password123',
      );

      // Buka informasi gempa pada dashboard pengguna.
      await tapVisible(
        tester,
        find.text('INFORMASI GEMPA'),
      );

      expect(find.byType(EarthquakeListScreen), findsOneWidget);
      expect(find.text('Wilayah A Terkini'), findsOneWidget);
      expect(find.text('Wilayah B'), findsNothing);
    },
  );
}