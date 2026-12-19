import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uas_mobile_sigap/features/earthquake/models/earthquake_model.dart';
import 'package:uas_mobile_sigap/features/earthquake/providers/earthquake_notification_provider.dart';
import 'package:uas_mobile_sigap/features/earthquake/repositories/earthquake_repository.dart';
import 'package:uas_mobile_sigap/features/earthquake/services/bmkg_earthquake_service.dart';
import 'package:uas_mobile_sigap/features/earthquake/services/earthquake_background_worker.dart';
import 'package:uas_mobile_sigap/features/earthquake/services/earthquake_notification_service.dart';

class _FakeBackgroundScheduler implements EarthquakeBackgroundScheduler {
  bool initialized = false;
  bool scheduled = false;
  int initializeCalls = 0;
  int scheduleCalls = 0;
  int cancelCalls = 0;
  int debugOneOffCalls = 0;
  Duration? lastFrequency;

  @override
  Future<void> initialize() async {
    initializeCalls++;
    initialized = true;
  }

  @override
  Future<void> schedulePeriodicCheck({
    Duration frequency = earthquakeBackgroundMinimumInterval,
  }) async {
    lastFrequency = frequency;
    scheduleCalls++;
    scheduled = true;
  }

  @override
  Future<void> cancelPeriodicCheck() async {
    cancelCalls++;
    scheduled = false;
  }

  @override
  Future<bool> isPeriodicCheckScheduled() async => scheduled;

  @override
  Future<void> scheduleDebugOneOffCheck({
    Duration initialDelay = const Duration(seconds: 10),
  }) async {
    debugOneOffCalls++;
  }
}

class _FakeNotificationClient implements EarthquakeNotificationClient {
  bool? notificationsEnabled = true;
  final List<String> shownPayloads = <String>[];

  @override
  Future<bool> initialize() async => true;

  @override
  Future<bool?> areNotificationsEnabled() async => notificationsEnabled;

  @override
  Future<bool?> requestNotificationsPermission() async => notificationsEnabled;

  @override
  Future<bool?> openAppNotificationSettings() async => true;

  @override
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    shownPayloads.add(payload ?? '');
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

EarthquakeModel _eq(String id, {double magnitude = 5.0}) {
  return EarthquakeModel(
    id: id,
    location: 'Denpasar',
    region: '8.65 LS, 115.22 BT',
    magnitude: magnitude,
    depth: 10,
    dateTime: '16 Feb 2026, 14:30:00 WITA',
    description: 'Data uji WorkManager.',
    impact: 'Dirasakan: III Denpasar',
    source: BmkgEarthquakeService.bmkgSourceLabel,
    occurredAt: DateTime.utc(2026, 2, 16, 6, 30),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('EarthquakeNotificationProvider WorkManager scheduling', () {
    test('schedules periodic task on init and avoids duplicates on reopen',
        () async {
      final repo = _StubEarthquakeRepository(bmkgItems: [_eq('eq_1')]);
      final client = _FakeNotificationClient();
      final scheduler = _FakeBackgroundScheduler();
      final provider = EarthquakeNotificationProvider(
        EarthquakeNotificationService(repository: repo, client: client),
        scheduler: scheduler,
      );

      await provider.initialize();
      expect(scheduler.initializeCalls, 1);
      expect(scheduler.scheduleCalls, 1);
      expect(scheduler.scheduled, isTrue);
      expect(provider.isBackgroundScheduled, isTrue);
      expect(
        scheduler.lastFrequency,
        earthquakeBackgroundMinimumInterval,
      );

      // Aplikasi dibuka kembali ketika task sudah terjadwal -> tidak duplikat.
      await provider.initialize();
      expect(scheduler.scheduleCalls, 1);
      expect(provider.isBackgroundScheduled, isTrue);
    });

    test('cancels task when disabled and reschedules when re-enabled',
        () async {
      final repo = _StubEarthquakeRepository(bmkgItems: [_eq('eq_1')]);
      final client = _FakeNotificationClient();
      final scheduler = _FakeBackgroundScheduler();
      final provider = EarthquakeNotificationProvider(
        EarthquakeNotificationService(repository: repo, client: client),
        scheduler: scheduler,
      );

      await provider.initialize();
      expect(scheduler.scheduled, isTrue);

      await provider.setEnabled(false);
      expect(scheduler.cancelCalls, 1);
      expect(scheduler.scheduled, isFalse);
      expect(provider.isBackgroundScheduled, isFalse);

      // Pastikan init ulang dengan status nonaktif tetap membatalkan task.
      await provider.initialize();
      expect(scheduler.cancelCalls, 2);
      expect(scheduler.scheduleCalls, 1);

      // Aktifkan kembali -> dijadwalkan lagi tanpa duplikasi.
      await provider.setEnabled(true);
      expect(scheduler.scheduleCalls, 2);
      expect(scheduler.scheduled, isTrue);
      expect(provider.isBackgroundScheduled, isTrue);
    });

    test('schedules debug one-off check only when notifications are enabled',
        () async {
      final repo = _StubEarthquakeRepository(bmkgItems: [_eq('eq_1')]);
      final client = _FakeNotificationClient();
      final scheduler = _FakeBackgroundScheduler();
      final provider = EarthquakeNotificationProvider(
        EarthquakeNotificationService(repository: repo, client: client),
        scheduler: scheduler,
      );

      await provider.initialize();
      final triggeredWhileEnabled = await provider.triggerDebugBackgroundCheck();
      expect(triggeredWhileEnabled, isTrue);
      expect(scheduler.debugOneOffCalls, 1);
      // Tidak mengganggu jadwal periodic 15 menit.
      expect(scheduler.scheduleCalls, 1);

      await provider.setEnabled(false);
      final triggeredWhileDisabled =
          await provider.triggerDebugBackgroundCheck();
      expect(triggeredWhileDisabled, isFalse);
      expect(scheduler.debugOneOffCalls, 1);
    });

    test('keeps manual check working alongside background scheduler', () async {
      final repo = _StubEarthquakeRepository(bmkgItems: [_eq('eq_1')]);
      final client = _FakeNotificationClient();
      final scheduler = _FakeBackgroundScheduler();
      final provider = EarthquakeNotificationProvider(
        EarthquakeNotificationService(repository: repo, client: client),
        scheduler: scheduler,
      );

      await provider.initialize();
      final baseline = await provider.checkForNewEarthquakes();
      expect(
        baseline.status,
        EarthquakeNotificationCheckStatus.baselineCreated,
      );
      expect(client.shownPayloads, isEmpty);

      final repeat = await provider.checkForNewEarthquakes();
      expect(repeat.status, EarthquakeNotificationCheckStatus.noNewData);

      repo.bmkgItems = [_eq('eq_2'), _eq('eq_1')];
      final notified = await provider.checkForNewEarthquakes();
      expect(notified.status, EarthquakeNotificationCheckStatus.notified);
      expect(client.shownPayloads, ['eq_2']);
    });
  });

  group('executeEarthquakeBackgroundTask', () {
    test('respects disabled preference without fetching BMKG or notifying',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        EarthquakeNotificationService.prefEnabledKey: false,
      });
      final repo = _StubEarthquakeRepository(bmkgItems: [_eq('eq_1')]);
      final client = _FakeNotificationClient();
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      final success = await executeEarthquakeBackgroundTask(
        taskName: earthquakeBackgroundTaskName,
        service: service,
      );

      expect(success, isTrue);
      expect(repo.fetchCalls, 0);
      expect(client.shownPayloads, isEmpty);
    });

    test('builds baseline, deduplicates, and notifies only for new earthquake',
        () async {
      final repo = _StubEarthquakeRepository(bmkgItems: [_eq('eq_old')]);
      final client = _FakeNotificationClient();
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      // Run pertama: membuat baseline tanpa notifikasi.
      final first = await executeEarthquakeBackgroundTask(
        taskName: earthquakeBackgroundTaskName,
        service: service,
      );
      expect(first, isTrue);
      expect(client.shownPayloads, isEmpty);
      expect(service.baselineInitialized, isTrue);

      // Run kedua: data lama -> tidak ada notifikasi.
      final second = await executeEarthquakeBackgroundTask(
        taskName: earthquakeBackgroundTaskName,
        service: service,
      );
      expect(second, isTrue);
      expect(client.shownPayloads, isEmpty);

      // Run ketiga: ada gempa baru -> notifikasi dikirim 1 kali.
      repo.bmkgItems = [_eq('eq_new', magnitude: 5.4), _eq('eq_old')];
      final third = await executeEarthquakeBackgroundTask(
        taskName: earthquakeBackgroundTaskName,
        service: service,
      );
      expect(third, isTrue);
      expect(client.shownPayloads, ['eq_new']);

      // Run keempat: ID gempa sama -> tidak dikirim ulang.
      final fourth = await executeEarthquakeBackgroundTask(
        taskName: earthquakeBackgroundTaskName,
        service: service,
      );
      expect(fourth, isTrue);
      expect(client.shownPayloads, ['eq_new']);
    });

    test('returns true on empty BMKG data without crashing or notifying',
        () async {
      final repo = _StubEarthquakeRepository(bmkgItems: const []);
      final client = _FakeNotificationClient();
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      final result = await executeEarthquakeBackgroundTask(
        taskName: earthquakeBackgroundTaskName,
        service: service,
      );

      expect(result, isTrue);
      expect(client.shownPayloads, isEmpty);
      expect(service.baselineInitialized, isFalse);
    });

    test('returns false (retry) on BMKG network failure without crashing',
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

      final result = await executeEarthquakeBackgroundTask(
        taskName: earthquakeBackgroundTaskName,
        service: service,
      );

      expect(result, isFalse);
      expect(client.shownPayloads, isEmpty);
    });

    test('returns true when notification permission is denied without crashing',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        EarthquakeNotificationService.prefEnabledKey: true,
        EarthquakeNotificationService.prefBaselineInitializedKey: true,
        EarthquakeNotificationService.prefSeenIdsKey: <String>['eq_old'],
      });
      final repo = _StubEarthquakeRepository(
        bmkgItems: [_eq('eq_new'), _eq('eq_old')],
      );
      final client = _FakeNotificationClient()..notificationsEnabled = false;
      final service = EarthquakeNotificationService(
        repository: repo,
        client: client,
      );

      final result = await executeEarthquakeBackgroundTask(
        taskName: earthquakeBackgroundTaskName,
        service: service,
      );

      expect(result, isTrue);
      expect(client.shownPayloads, isEmpty);
    });

    test('ignores unknown task names safely', () async {
      final result = await executeEarthquakeBackgroundTask(
        taskName: 'unknownTaskName',
      );
      expect(result, isTrue);
    });
  });
}
