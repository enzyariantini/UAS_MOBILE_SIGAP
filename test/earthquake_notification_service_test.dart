import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uas_mobile_sigap/core/theme/app_theme.dart';
import 'package:uas_mobile_sigap/features/earthquake/models/earthquake_model.dart';
import 'package:uas_mobile_sigap/features/earthquake/providers/earthquake_notification_provider.dart';
import 'package:uas_mobile_sigap/features/earthquake/repositories/earthquake_repository.dart';
import 'package:uas_mobile_sigap/features/earthquake/screens/notification_settings_screen.dart';
import 'package:uas_mobile_sigap/features/earthquake/services/bmkg_earthquake_service.dart';
import 'package:uas_mobile_sigap/features/earthquake/services/earthquake_notification_service.dart';

class _ShownNotification {
  final int id;
  final String title;
  final String body;
  final String? payload;

  const _ShownNotification({
    required this.id,
    required this.title,
    required this.body,
    this.payload,
  });
}

class _FakeNotificationClient implements EarthquakeNotificationClient {
  bool initializeResult = true;
  bool? notificationsEnabled = true;
  bool? requestPermissionResult = true;
  bool openSettingsResult = true;
  int initializeCalls = 0;
  int permissionRequestCalls = 0;
  int openSettingsCalls = 0;
  final List<_ShownNotification> shown = <_ShownNotification>[];

  @override
  Future<bool> initialize() async {
    initializeCalls++;
    return initializeResult;
  }

  @override
  Future<bool?> areNotificationsEnabled() async => notificationsEnabled;

  @override
  Future<bool?> requestNotificationsPermission() async {
    permissionRequestCalls++;
    if (requestPermissionResult == true) {
      notificationsEnabled = true;
    }
    return requestPermissionResult;
  }

  @override
  Future<bool?> openAppNotificationSettings() async {
    openSettingsCalls++;
    return openSettingsResult;
  }

  @override
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    shown.add(
      _ShownNotification(id: id, title: title, body: body, payload: payload),
    );
  }
}

class _StubEarthquakeRepository extends EarthquakeRepository {
  List<EarthquakeModel> bmkgItems;
  Exception? errorToThrow;
  int fetchCalls = 0;

  _StubEarthquakeRepository({
    this.bmkgItems = const <EarthquakeModel>[],
  });

  @override
  Future<List<EarthquakeModel>> fetchBmkgEarthquakes() async {
    fetchCalls++;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return List.unmodifiable(bmkgItems);
  }
}

EarthquakeModel _sampleEarthquake({
  required String id,
  String location = '12 km Barat Daya Denpasar',
  double magnitude = 5.2,
  double depth = 10,
  String dateTime = '16 Feb 2026, 14:30:00 WITA',
  String impact = 'Dirasakan: III Denpasar',
}) {
  return EarthquakeModel(
    id: id,
    location: location,
    region: '8.65 LS, 115.22 BT',
    magnitude: magnitude,
    depth: depth,
    dateTime: dateTime,
    description: 'Data uji BMKG.',
    impact: impact,
    source: BmkgEarthquakeService.bmkgSourceLabel,
    occurredAt: DateTime.utc(2026, 2, 16, 6, 30),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('EarthquakeNotificationService', () {
    test('initializes plugin and loads default preferences safely', () async {
      final repo = _StubEarthquakeRepository();
      final client = _FakeNotificationClient();
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      final ready = await service.initialize();

      expect(ready, isTrue);
      expect(service.isInitialized, isTrue);
      expect(service.isEnabled, isTrue);
      expect(service.baselineInitialized, isFalse);
      expect(service.permissionStatus, NotificationPermissionStatus.granted);
      expect(client.initializeCalls, 1);

      // Idempotent initialization.
      await service.initialize();
      expect(client.initializeCalls, 1);
    });

    test('persists enabled state and seen IDs across service restarts',
        () async {
      final repo = _StubEarthquakeRepository(
        bmkgItems: [_sampleEarthquake(id: 'eq_1')],
      );
      final client = _FakeNotificationClient();

      final firstService = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );
      await firstService.initialize();
      await firstService.checkForNewEarthquakes();
      await firstService.setEnabled(false);

      // Simulasi aplikasi ditutup lalu dibuka kembali.
      final secondService = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );
      await secondService.initialize();

      expect(secondService.isEnabled, isFalse);
      expect(secondService.baselineInitialized, isTrue);
      expect(secondService.seenIds, ['eq_1']);
    });

    test('creates baseline on first run without sending notifications',
        () async {
      final repo = _StubEarthquakeRepository(
        bmkgItems: [
          _sampleEarthquake(id: 'eq_new_1'),
          _sampleEarthquake(id: 'eq_old_1'),
        ],
      );
      final client = _FakeNotificationClient();
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      final result = await service.checkForNewEarthquakes();

      expect(
        result.status,
        EarthquakeNotificationCheckStatus.baselineCreated,
      );
      expect(result.notifiedCount, 0);
      expect(client.shown, isEmpty);
      expect(service.baselineInitialized, isTrue);
      expect(service.seenIds, containsAll(['eq_new_1', 'eq_old_1']));
    });

    test('notifies once for a new earthquake and deduplicates old/repeat IDs',
        () async {
      final eqOld = _sampleEarthquake(id: 'eq_old');
      final eqNew = _sampleEarthquake(
        id: 'eq_new',
        location: 'Denpasar',
        magnitude: 5.2,
        depth: 10,
        dateTime: '16 Feb 2026, 14:30:00 WITA',
        impact: 'Dirasakan: III Denpasar',
      );
      final repo = _StubEarthquakeRepository(bmkgItems: [eqOld]);
      final client = _FakeNotificationClient();
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      // Check pertama membuat baseline tanpa notifikasi.
      await service.checkForNewEarthquakes();
      expect(client.shown, isEmpty);

      // Check kedua dengan data lama -> tidak ada notifikasi.
      final noNewResult = await service.checkForNewEarthquakes();
      expect(noNewResult.status, EarthquakeNotificationCheckStatus.noNewData);
      expect(client.shown, isEmpty);

      // Gempa baru masuk -> notifikasi terkirim 1 kali.
      repo.bmkgItems = [eqNew, eqOld];
      final notifiedResult = await service.checkForNewEarthquakes();
      expect(notifiedResult.status, EarthquakeNotificationCheckStatus.notified);
      expect(notifiedResult.notifiedCount, 1);
      expect(client.shown.length, 1);
      expect(
        client.shown.first.title,
        'Peringatan Gempa BMKG - Magnitudo 5.2',
      );
      expect(
        client.shown.first.body,
        'Gempa dirasakan di wilayah Denpasar. Kedalaman 10 km. Waktu kejadian 14:30 WITA.',
      );
      expect(client.shown.first.payload, 'eq_new');

      // Check ulang dengan ID sama -> tidak mengirim ulang.
      final duplicateResult = await service.checkForNewEarthquakes();
      expect(
        duplicateResult.status,
        EarthquakeNotificationCheckStatus.noNewData,
      );
      expect(client.shown.length, 1);
    });

    test('does not send notifications when disabled and refreshes baseline on re-enable',
        () async {
      final repo = _StubEarthquakeRepository(
        bmkgItems: [_sampleEarthquake(id: 'eq_1')],
      );
      final client = _FakeNotificationClient();
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      await service.checkForNewEarthquakes();
      await service.setEnabled(false);

      // Saat nonaktif ada gempa baru -> tidak boleh fetch/notify.
      repo.bmkgItems = [
        _sampleEarthquake(id: 'eq_2'),
        _sampleEarthquake(id: 'eq_1'),
      ];
      final callsWhileDisabled = repo.fetchCalls;
      final disabledResult = await service.checkForNewEarthquakes();
      expect(disabledResult.status, EarthquakeNotificationCheckStatus.disabled);
      expect(repo.fetchCalls, callsWhileDisabled);
      expect(client.shown, isEmpty);

      // Aktifkan kembali -> baseline diperbarui, gempa eq_2 tidak membanjiri user.
      await service.setEnabled(true);
      expect(service.isEnabled, isTrue);
      expect(service.seenIds, containsAll(['eq_1', 'eq_2']));

      final afterReenable = await service.checkForNewEarthquakes();
      expect(afterReenable.status, EarthquakeNotificationCheckStatus.noNewData);
      expect(client.shown, isEmpty);

      // Gempa baru setelah re-enable tetap diberi notifikasi.
      repo.bmkgItems = [
        _sampleEarthquake(id: 'eq_3'),
        _sampleEarthquake(id: 'eq_2'),
        _sampleEarthquake(id: 'eq_1'),
      ];
      final newAfterReenable = await service.checkForNewEarthquakes();
      expect(
        newAfterReenable.status,
        EarthquakeNotificationCheckStatus.notified,
      );
      expect(client.shown.length, 1);
      expect(client.shown.first.payload, 'eq_3');
    });

    test('handles empty BMKG response safely without modifying baseline',
        () async {
      final repo = _StubEarthquakeRepository(bmkgItems: const []);
      final client = _FakeNotificationClient();
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      final result = await service.checkForNewEarthquakes();

      expect(result.status, EarthquakeNotificationCheckStatus.emptyData);
      expect(service.baselineInitialized, isFalse);
      expect(client.shown, isEmpty);
    });

    test('handles BMKG connection failure gracefully without crashing',
        () async {
      final mockClient = MockClient(
        (_) async => http.Response('Service unavailable', 503),
      );
      final repo = EarthquakeRepository(
        bmkgService: BmkgEarthquakeService(client: mockClient),
      );
      final client = _FakeNotificationClient();
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      final result = await service.checkForNewEarthquakes();

      expect(result.status, EarthquakeNotificationCheckStatus.error);
      expect(result.message, contains('Gagal memeriksa data gempa BMKG'));
      expect(client.shown, isEmpty);
    });

    test('handles denied permission and avoids repeated prompts', () async {
      final repo = _StubEarthquakeRepository(
        bmkgItems: [_sampleEarthquake(id: 'eq_1')],
      );
      final client = _FakeNotificationClient()
        ..notificationsEnabled = false
        ..requestPermissionResult = false;
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      await service.initialize();
      final firstRequest = await service.requestPermission();
      expect(firstRequest, isFalse);
      expect(client.permissionRequestCalls, 1);
      expect(
        service.permissionStatus,
        NotificationPermissionStatus.permanentlyDenied,
      );

      // Panggilan otomatis berikutnya tidak meminta ulang OS prompt.
      final secondRequest = await service.requestPermission();
      expect(secondRequest, isFalse);
      expect(client.permissionRequestCalls, 1);

      // Baseline tetap dibuat pada check pertama, lalu gempa baru ditahan karena izin ditolak.
      await service.checkForNewEarthquakes();
      repo.bmkgItems = [
        _sampleEarthquake(id: 'eq_2'),
        _sampleEarthquake(id: 'eq_1'),
      ];
      final checkResult = await service.checkForNewEarthquakes();
      expect(
        checkResult.status,
        EarthquakeNotificationCheckStatus.permissionDenied,
      );
      expect(client.shown, isEmpty);
    });

    test('limits stored seen IDs to maxStoredIds', () async {
      final items = List.generate(
        EarthquakeNotificationService.maxStoredIds + 20,
        (index) => _sampleEarthquake(id: 'eq_$index'),
      );
      final repo = _StubEarthquakeRepository(bmkgItems: items);
      final client = _FakeNotificationClient();
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      await service.checkForNewEarthquakes();

      expect(
        service.seenIds.length,
        EarthquakeNotificationService.maxStoredIds,
      );
      // ID terbaru tetap tersimpan.
      expect(
        service.seenIds.contains(
          'eq_${EarthquakeNotificationService.maxStoredIds + 19}',
        ),
        isTrue,
      );
      // ID paling lama dibuang.
      expect(service.seenIds.contains('eq_0'), isFalse);
    });

    test('omits unavailable fields when formatting notification body', () {
      const minimal = EarthquakeModel(
        id: 'eq_min',
        location: 'Lokasi belum tersedia',
        region: 'Wilayah belum tersedia',
        magnitude: 0,
        depth: 0,
        dateTime: 'Waktu belum tersedia',
        description: '',
        impact: '',
        source: BmkgEarthquakeService.bmkgSourceLabel,
      );

      expect(
        EarthquakeNotificationService.buildNotificationTitle(minimal),
        'Peringatan Gempa BMKG',
      );
      expect(
        EarthquakeNotificationService.buildNotificationBody(minimal),
        'Terdapat pembaruan informasi gempa dari BMKG.',
      );
    });

    test('works end-to-end with BmkgEarthquakeService JSON parsing', () async {
      var sequence = 0;
      final mockClient = MockClient((request) async {
        final isLatest =
            request.url.toString() == BmkgEarthquakeService.latestEarthquakeUrl;
        if (sequence == 0) {
          return http.Response(
            jsonEncode({
              'Infogempa': {
                'gempa': isLatest
                    ? {
                        'Tanggal': '16 Feb 2026',
                        'Jam': '14:00:00 WITA',
                        'DateTime': '2026-02-16T06:00:00+00:00',
                        'Coordinates': '-8.65,115.22',
                        'Magnitude': '4.5',
                        'Kedalaman': '10 km',
                        'Wilayah': 'Denpasar',
                      }
                    : [],
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'Infogempa': {
              'gempa': isLatest
                  ? {
                      'Tanggal': '16 Feb 2026',
                      'Jam': '14:30:00 WITA',
                      'DateTime': '2026-02-16T06:30:00+00:00',
                      'Coordinates': '-8.65,115.22',
                      'Magnitude': '5.2',
                      'Kedalaman': '10 km',
                      'Wilayah': 'Denpasar',
                      'Dirasakan': 'III Denpasar',
                    }
                  : [],
            },
          }),
          200,
        );
      });

      final repo = EarthquakeRepository(
        bmkgService: BmkgEarthquakeService(client: mockClient),
      );
      final client = _FakeNotificationClient();
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      final first = await service.checkForNewEarthquakes();
      expect(first.status, EarthquakeNotificationCheckStatus.baselineCreated);
      expect(client.shown, isEmpty);

      sequence = 1;
      final second = await service.checkForNewEarthquakes();
      expect(second.status, EarthquakeNotificationCheckStatus.notified);
      expect(client.shown.length, 1);
      expect(
        client.shown.first.title,
        'Peringatan Gempa BMKG - Magnitudo 5.2',
      );
    });
  });

  group('NotificationSettingsScreen', () {
    testWidgets('allows toggling notifications and checking BMKG manually', (
      WidgetTester tester,
    ) async {
      final repo = _StubEarthquakeRepository(
        bmkgItems: [_sampleEarthquake(id: 'eq_1')],
      );
      final client = _FakeNotificationClient();
      final provider = EarthquakeNotificationProvider(
        EarthquakeNotificationService(repository: repo, client: client),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<EarthquakeNotificationProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const NotificationSettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aktif'), findsOneWidget);
      expect(find.text('Periksa Gempa Terbaru Sekarang'), findsOneWidget);

      await tester.tap(find.text('Periksa Gempa Terbaru Sekarang'));
      await tester.pumpAndSettle();

      expect(
        find.text('Baseline awal data gempa berhasil dibuat.'),
        findsWidgets,
      );

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(provider.isEnabled, isFalse);
      expect(find.text('Nonaktif'), findsOneWidget);
    });
  });
}
