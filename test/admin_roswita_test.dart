import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:uas_mobile_sigap/core/theme/app_theme.dart';
import 'package:uas_mobile_sigap/features/admin/screens/admin_dashboard_screen.dart';
import 'package:uas_mobile_sigap/features/admin/screens/admin_profile_screen.dart';
import 'package:uas_mobile_sigap/features/admin/screens/admin_report_verification_screen.dart';
import 'package:uas_mobile_sigap/features/auth/screens/login_screen.dart';
import 'package:uas_mobile_sigap/features/earthquake/providers/earthquake_provider.dart';
import 'package:uas_mobile_sigap/features/earthquake/repositories/earthquake_repository.dart';
import 'package:uas_mobile_sigap/features/evacuation/models/evacuation_location_model.dart';
import 'package:uas_mobile_sigap/features/evacuation/providers/evacuation_provider.dart';
import 'package:uas_mobile_sigap/features/evacuation/repositories/evacuation_repository.dart';
import 'package:uas_mobile_sigap/features/evacuation/screens/admin_evacuation_form_screen.dart';
import 'package:uas_mobile_sigap/features/evacuation/screens/admin_evacuation_screen.dart';
import 'package:uas_mobile_sigap/features/evacuation/screens/evacuation_detail_screen.dart';
import 'package:uas_mobile_sigap/features/evacuation/screens/evacuation_list_screen.dart';
import 'package:uas_mobile_sigap/features/reports/models/report_model.dart';
import 'package:uas_mobile_sigap/features/reports/providers/report_provider.dart';
import 'package:uas_mobile_sigap/features/reports/repositories/report_repository.dart';

void main() {
  void setPhoneScreen(WidgetTester tester, {Size size = const Size(390, 844)}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget wrapWithProviders({
    required Widget child,
    EarthquakeProvider? earthquakeProvider,
    ReportProvider? reportProvider,
    EvacuationProvider? evacuationProvider,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<EarthquakeProvider>.value(
          value:
              earthquakeProvider ?? EarthquakeProvider(EarthquakeRepository()),
        ),
        ChangeNotifierProvider<ReportProvider>.value(
          value: reportProvider ?? ReportProvider(ReportRepository()),
        ),
        ChangeNotifierProvider<EvacuationProvider>.value(
          value:
              evacuationProvider ?? EvacuationProvider(EvacuationRepository()),
        ),
      ],
      child: MaterialApp(theme: AppTheme.lightTheme, home: child),
    );
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> hideKeyboard(WidgetTester tester) async {
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
  }

  group('Admin Dashboard & Navigation', () {
    testWidgets(
      'Shows live summary stats, badge, quick navigation chips, and switches all tabs cleanly',
      (WidgetTester tester) async {
        setPhoneScreen(tester, size: const Size(412, 915));

        final earthquakeProvider = EarthquakeProvider(EarthquakeRepository());
        final reportProvider = ReportProvider(ReportRepository())
          ..addReport(
            ReportModel(
              id: 'rep-1',
              reporterName: 'Budi',
              location: 'Singaraja',
              dateTime: '19 Desember 2026, 10:00 WITA',
              condition: 'Getaran terasa kuat',
              description: 'Lampu gantung bergoyang.',
            ),
          );
        final evacuationProvider = EvacuationProvider(EvacuationRepository())
          ..addLocation(
            const EvacuationLocationModel(
              id: 'evac-1',
              name: 'Lapangan Uji',
              address: 'Jl. Uji No. 1',
              description: 'Area terbuka aman untuk simulasi.',
              facilities: 'Tenda, P3K',
              capacity: 250,
              latitude: -8.1123,
              longitude: 115.0882,
            ),
          );

        await tester.pumpWidget(
          wrapWithProviders(
            child: const AdminDashboardScreen(),
            earthquakeProvider: earthquakeProvider,
            reportProvider: reportProvider,
            evacuationProvider: evacuationProvider,
          ),
        );

        expect(find.text('Dashboard Admin'), findsOneWidget);
        expect(find.text('Data Gempa'), findsOneWidget);
        expect(find.text('Menunggu'), findsOneWidget);
        expect(find.text('Evakuasi'), findsOneWidget);
        expect(find.text('2'), findsOneWidget); // 2 data gempa simulasi
        expect(find.text('/1'), findsOneWidget); // 1 total laporan
        expect(find.byType(Badge), findsOneWidget);

        // Navigasi via quick chip ke Verifikasi Laporan
        await tapVisible(tester, find.text('Verifikasi Laporan'));
        expect(find.text('Verifikasi Laporan'), findsWidgets);
        expect(find.text('Budi'), findsOneWidget);

        // Navigasi via bottom nav ke Kelola Evakuasi
        await tapVisible(tester, find.text('Kelola Evakuasi').last);
        expect(find.text('Lapangan Uji'), findsOneWidget);

        // Navigasi via bottom nav ke Profil Admin
        await tapVisible(tester, find.text('Profil Admin').last);
        expect(find.text('Admin SIGAP'), findsOneWidget);
        expect(find.text('1 laporan (1 menunggu verifikasi)'), findsOneWidget);
        expect(find.text('1 lokasi terdaftar'), findsOneWidget);

        // Tombol back sistem di tab selain tab 0 kembali ke tab 0
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('Dashboard Admin'), findsOneWidget);
        expect(find.text('Halo, Admin SIGAP!'), findsOneWidget);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('Renders without overflow on small phone screen (360x640)', (
      WidgetTester tester,
    ) async {
      setPhoneScreen(tester, size: const Size(360, 640));

      await tester.pumpWidget(
        wrapWithProviders(child: const AdminDashboardScreen()),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Handles missing ReportProvider and EvacuationProvider gracefully',
      (WidgetTester tester) async {
        setPhoneScreen(tester, size: const Size(412, 915));

        final earthquakeProvider = EarthquakeProvider(EarthquakeRepository());
        await tester.pumpWidget(
          ChangeNotifierProvider<EarthquakeProvider>.value(
            value: earthquakeProvider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const AdminDashboardScreen(),
            ),
          ),
        );

        expect(find.text('Dashboard Admin'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Admin Profile & Logout', () {
    testWidgets(
      'Displays passed adminEmail and role, supports cancel & confirm logout without back stack',
      (WidgetTester tester) async {
        // LoginScreen memiliki overflow 1.1px pada lebar <= 412 dengan font test Roboto,
        // sehingga pengujian navigasi pasca-logout memakai lebar 480.
        setPhoneScreen(tester, size: const Size(480, 915));

        await tester.pumpWidget(
          wrapWithProviders(
            child: const AdminProfileScreen(
              adminEmail: 'admin.test@sigap.id',
              showAppBar: true,
            ),
          ),
        );

        expect(find.text('Admin SIGAP'), findsOneWidget);
        expect(find.text('admin.test@sigap.id'), findsWidgets);
        expect(find.text('Administrator SIGAP'), findsOneWidget);

        // Tekan tombol KELUAR ADMIN -> dialog konfirmasi muncul -> BATAL
        await tapVisible(tester, find.text('KELUAR ADMIN'));
        expect(find.text('Konfirmasi Keluar'), findsOneWidget);
        await tester.tap(find.text('BATAL'));
        await tester.pumpAndSettle();

        // Tetap berada di Profil Admin
        expect(find.byType(AdminProfileScreen), findsOneWidget);

        // Tekan ikon logout AppBar -> YA, KELUAR -> kembali ke LoginScreen tanpa stack
        await tester.tap(find.byTooltip('Keluar Admin'));
        await tester.pumpAndSettle();
        expect(find.text('Konfirmasi Keluar'), findsOneWidget);
        await tester.tap(find.text('YA, KELUAR'));
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
        expect(find.byType(AdminProfileScreen), findsNothing);

        final navigatorState = tester.state<NavigatorState>(
          find.byType(Navigator),
        );
        expect(navigatorState.canPop(), isFalse);
      },
    );
  });

  group('Manajemen Lokasi Evakuasi (Testing Fitur Enzy)', () {
    testWidgets(
      'Empty state, add validation, add success, open detail + back, edit, and delete cancel/confirm',
      (WidgetTester tester) async {
        setPhoneScreen(tester, size: const Size(412, 915));

        final evacuationProvider = EvacuationProvider(EvacuationRepository());

        await tester.pumpWidget(
          wrapWithProviders(
            child: const AdminEvacuationScreen(),
            evacuationProvider: evacuationProvider,
          ),
        );

        // A. Empty state
        expect(find.text('Belum Ada Lokasi Evakuasi'), findsOneWidget);
        expect(find.text('Daftar Lokasi (0)'), findsOneWidget);

        // C. Buka form tambah & uji validasi kosong
        await tapVisible(tester, find.text('TAMBAH LOKASI EVAKUASI'));
        expect(find.byType(AdminEvacuationFormScreen), findsOneWidget);
        expect(find.text('Tambah Lokasi Evakuasi'), findsOneWidget);

        await tapVisible(tester, find.text('SIMPAN LOKASI'));
        expect(find.text('Bagian ini wajib diisi'), findsWidgets);
        expect(find.text('Kapasitas wajib diisi'), findsOneWidget);
        expect(
          find.text('Latitude harus antara -90 sampai 90'),
          findsOneWidget,
        );
        expect(
          find.text('Longitude harus antara -180 sampai 180'),
          findsOneWidget,
        );

        // Uji validasi nilai kapasitas & koordinat tidak valid
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Kapasitas Pengungsi'),
          '0',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Latitude'),
          '120',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Longitude'),
          '-200',
        );
        await hideKeyboard(tester);
        await tapVisible(tester, find.text('SIMPAN LOKASI'));
        expect(
          find.text('Masukkan kapasitas berupa angka lebih dari 0'),
          findsOneWidget,
        );
        expect(
          find.text('Latitude harus antara -90 sampai 90'),
          findsOneWidget,
        );
        expect(
          find.text('Longitude harus antara -180 sampai 180'),
          findsOneWidget,
        );

        // Isi data valid
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Nama Lokasi Evakuasi'),
          'Lapangan Taman Kota',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Alamat Lengkap'),
          'Jl. Taman Kota No. 5',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Deskripsi Lokasi'),
          'Ruang terbuka hijau untuk titik kumpul darurat.',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Fasilitas'),
          'Toilet, Air Bersih, P3K',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Kapasitas Pengungsi'),
          '500',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Latitude'),
          '-8.1155',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Longitude'),
          '115.0901',
        );
        await hideKeyboard(tester);
        await tapVisible(tester, find.text('SIMPAN LOKASI'));

        // Kembali ke daftar & data tampil
        expect(find.byType(AdminEvacuationScreen), findsOneWidget);
        expect(find.text('Daftar Lokasi (1)'), findsOneWidget);
        expect(find.text('Lapangan Taman Kota'), findsOneWidget);
        final originalId = evacuationProvider.locations.first.id;

        // B. Buka detail lokasi & kembali
        await tapVisible(tester, find.text('Lapangan Taman Kota'));
        expect(find.byType(EvacuationDetailScreen), findsOneWidget);
        expect(find.text('Detail Lokasi Evakuasi'), findsOneWidget);
        expect(find.text('Jl. Taman Kota No. 5'), findsOneWidget);
        expect(find.text('500 orang'), findsOneWidget);
        expect(find.text('Toilet, Air Bersih, P3K'), findsOneWidget);
        expect(find.text('-8.1155'), findsOneWidget);
        expect(find.text('115.0901'), findsOneWidget);

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byType(AdminEvacuationScreen), findsOneWidget);

        // D. Edit lokasi (form memuat data lama, ID tetap sama)
        await tapVisible(tester, find.text('EDIT'));
        expect(find.text('Edit Lokasi Evakuasi'), findsOneWidget);
        expect(find.text('Lapangan Taman Kota'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Nama Lokasi Evakuasi'),
          'Lapangan Taman Kota Diperbarui',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Kapasitas Pengungsi'),
          '650',
        );
        await hideKeyboard(tester);
        // Tunggu SnackBar tambah lokasi selesai agar tombol simpan tidak tertutup.
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await tapVisible(tester, find.text('SIMPAN PERUBAHAN'));

        expect(find.text('Lapangan Taman Kota Diperbarui'), findsOneWidget);
        expect(find.text('Kapasitas: 650 orang'), findsOneWidget);
        expect(evacuationProvider.locations.first.id, originalId);

        // E. Hapus lokasi: batal lalu konfirmasi
        await tapVisible(tester, find.text('HAPUS'));
        expect(find.text('Hapus Lokasi Evakuasi'), findsOneWidget);
        await tester.tap(find.text('BATAL'));
        await tester.pumpAndSettle();
        expect(evacuationProvider.locations.length, 1);

        await tapVisible(tester, find.text('HAPUS'));
        await tester.tap(find.text('YA, HAPUS'));
        await tester.pumpAndSettle();
        expect(evacuationProvider.locations, isEmpty);
        expect(find.text('Belum Ada Lokasi Evakuasi'), findsOneWidget);
      },
    );

    testWidgets(
      'User EvacuationListScreen syncs with EvacuationProvider and opens detail',
      (WidgetTester tester) async {
        setPhoneScreen(tester, size: const Size(412, 915));

        final evacuationProvider = EvacuationProvider(EvacuationRepository())
          ..addLocation(
            const EvacuationLocationModel(
              id: 'evac-u1',
              name: 'GOR Buleleng Uji',
              address: 'Jl. GOR No. 10',
              description: 'Area indoor luas untuk simulasi.',
              facilities: 'WC, Dapur Umum',
              capacity: 300,
              latitude: -8.12,
              longitude: 115.09,
            ),
          );

        await tester.pumpWidget(
          wrapWithProviders(
            child: const EvacuationListScreen(),
            evacuationProvider: evacuationProvider,
          ),
        );

        expect(find.text('GOR Buleleng Uji'), findsOneWidget);
        await tapVisible(tester, find.text('GOR Buleleng Uji'));
        expect(find.byType(EvacuationDetailScreen), findsOneWidget);
        expect(find.text('300 orang'), findsOneWidget);
      },
    );
  });

  group('Verifikasi Laporan Gempa (Testing Fitur Enzy)', () {
    testWidgets(
      'Empty state, list, filter, detail dialog, and status updates persist in ReportProvider',
      (WidgetTester tester) async {
        setPhoneScreen(tester, size: const Size(412, 915));

        final reportProvider = ReportProvider(ReportRepository());

        await tester.pumpWidget(
          wrapWithProviders(
            child: const Scaffold(body: AdminReportVerificationScreen()),
            reportProvider: reportProvider,
          ),
        );

        // Empty state awal
        expect(find.text('Belum ada laporan'), findsOneWidget);
        expect(find.text('0 Laporan'), findsOneWidget);

        // Tambah data laporan uji ke provider
        reportProvider.addReport(
          ReportModel(
            id: 'r1',
            reporterName: 'Andi Pratama',
            location: 'Kecamatan Buleleng',
            dateTime: '19 Desember 2026, 09:30 WITA',
            condition: 'Retakan ringan pada dinding',
            description: 'Terjadi setelah guncangan singkat.',
          ),
        );
        reportProvider.addReport(
          ReportModel(
            id: 'r2',
            reporterName: 'Siti Aminah',
            location: 'Kecamatan Sukasada',
            dateTime: '19 Desember 2026, 09:45 WITA',
            condition: 'Getaran terasa sedang',
            description: 'Tidak ada kerusakan berarti.',
            status: 'Selesai',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('2 Laporan'), findsOneWidget);
        expect(find.text('Andi Pratama'), findsOneWidget);
        expect(find.text('Siti Aminah'), findsOneWidget);

        // Filter ke "Ditolak" -> empty state khusus filter
        final filterList = find.byType(ListView).first;
        await tester.scrollUntilVisible(
          find.widgetWithText(ChoiceChip, 'Ditolak'),
          150,
          scrollable: find
              .descendant(of: filterList, matching: find.byType(Scrollable))
              .first,
        );
        await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Ditolak'));
        expect(
          find.text('Tidak ada laporan dengan status Ditolak.'),
          findsOneWidget,
        );

        // Filter ke "Menunggu Verifikasi" -> hanya Andi Pratama
        await tester.scrollUntilVisible(
          find.widgetWithText(ChoiceChip, 'Menunggu Verifikasi'),
          -150,
          scrollable: find
              .descendant(of: filterList, matching: find.byType(Scrollable))
              .first,
        );
        await tapVisible(
          tester,
          find.widgetWithText(ChoiceChip, 'Menunggu Verifikasi'),
        );
        expect(find.text('Andi Pratama'), findsOneWidget);
        expect(find.text('Siti Aminah'), findsNothing);

        // Buka detail laporan & ubah status ke "Diproses"
        await tapVisible(tester, find.text('Andi Pratama'));
        expect(find.text('Detail Laporan'), findsOneWidget);
        expect(find.text('Terjadi setelah guncangan singkat.'), findsOneWidget);
        expect(find.text('PROSES'), findsOneWidget);
        expect(find.text('SELESAI'), findsOneWidget);
        expect(find.text('TOLAK'), findsOneWidget);

        await tester.tap(find.text('PROSES'));
        await tester.pumpAndSettle();

        expect(
          reportProvider.reports
              .firstWhere((report) => report.id == 'r1')
              .status,
          'Diproses',
        );
        expect(
          find.text('Status laporan berhasil diubah menjadi Diproses'),
          findsOneWidget,
        );
        // Karena filter masih "Menunggu Verifikasi", laporan r1 berpindah keluar filter
        expect(
          find.text('Tidak ada laporan dengan status Menunggu Verifikasi.'),
          findsOneWidget,
        );

        // Filter ke "Diproses" -> buka kembali & ubah ke "Selesai"
        await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Diproses'));
        expect(find.text('Andi Pratama'), findsOneWidget);
        await tapVisible(tester, find.text('Andi Pratama'));
        expect(find.text('PROSES'), findsNothing);
        await tester.tap(find.text('SELESAI'));
        await tester.pumpAndSettle();
        expect(
          reportProvider.reports
              .firstWhere((report) => report.id == 'r1')
              .status,
          'Selesai',
        );

        // Filter ke "Selesai" -> ubah r2 ke "Ditolak"
        await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Selesai'));
        await tapVisible(tester, find.text('Siti Aminah'));
        await tester.tap(find.text('TOLAK'));
        await tester.pumpAndSettle();
        expect(
          reportProvider.reports
              .firstWhere((report) => report.id == 'r2')
              .status,
          'Ditolak',
        );

        // Tutup dialog detail dengan tombol TUTUP
        await tester.scrollUntilVisible(
          find.widgetWithText(ChoiceChip, 'Semua'),
          -150,
          scrollable: find
              .descendant(of: filterList, matching: find.byType(Scrollable))
              .first,
        );
        await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Semua'));
        await tapVisible(tester, find.text('Andi Pratama'));
        await tester.tap(find.text('TUTUP'));
        await tester.pumpAndSettle();
        expect(find.text('Detail Laporan'), findsNothing);

        // Uji update ID yang tidak ada pada provider
        expect(
          reportProvider.updateReportStatus(
            id: 'tidak-ada',
            status: 'Diproses',
          ),
          isFalse,
        );
      },
    );
  });
}
