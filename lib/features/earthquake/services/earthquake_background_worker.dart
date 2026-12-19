import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../repositories/earthquake_repository.dart';
import 'earthquake_notification_service.dart';

/// Nama unik dan nama task WorkManager untuk pemeriksaan gempa BMKG berkala.
const String earthquakeBackgroundUniqueTaskName =
    'sigapEarthquakeBackgroundCheck';
const String earthquakeBackgroundTaskName = 'sigapEarthquakeBackgroundCheck';

/// Nama unik khusus one-off task mode debug agar tidak mengganggu jadwal
/// periodic produksi 15 menit.
const String earthquakeBackgroundDebugOneOffUniqueName =
    'sigapEarthquakeBackgroundCheckDebug';

/// Interval minimum resmi Android WorkManager untuk periodic work.
const Duration earthquakeBackgroundMinimumInterval = Duration(minutes: 15);

/// Top-level callback dispatcher untuk Android WorkManager.
/// Berjalan pada background isolate Flutter tanpa akses ke Provider/UI utama.
@pragma('vm:entry-point')
void earthquakeBackgroundCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    return executeEarthquakeBackgroundTask(taskName: taskName);
  });
}

/// Menjalankan satu siklus pemeriksaan gempa BMKG di background isolate.
///
/// Mengembalikan `true` untuk `Result.success()` dan `false` untuk
/// `Result.retry()` (ketika terjadi kegagalan jaringan/timeout sementara).
Future<bool> executeEarthquakeBackgroundTask({
  required String taskName,
  EarthquakeNotificationService? service,
}) async {
  if (taskName != earthquakeBackgroundTaskName &&
      taskName != earthquakeBackgroundUniqueTaskName) {
    debugPrint('WorkManager menerima task tidak dikenal: $taskName');
    return true;
  }

  final notificationService = service ??
      EarthquakeNotificationService(
        repository: EarthquakeRepository(),
      );

  try {
    await notificationService.initialize();

    if (!notificationService.isEnabled) {
      return true;
    }

    final result = await notificationService.checkForNewEarthquakes();
    debugPrint(
      'WorkManager BMKG check selesai: ${result.status.name} '
      '(${result.message ?? '-'})',
    );

    switch (result.status) {
      case EarthquakeNotificationCheckStatus.error:
        // Biarkan WorkManager mencoba ulang dengan exponential backoff.
        return false;
      case EarthquakeNotificationCheckStatus.disabled:
      case EarthquakeNotificationCheckStatus.baselineCreated:
      case EarthquakeNotificationCheckStatus.noNewData:
      case EarthquakeNotificationCheckStatus.notified:
      case EarthquakeNotificationCheckStatus.emptyData:
      case EarthquakeNotificationCheckStatus.permissionDenied:
        return true;
    }
  } catch (error) {
    debugPrint('WorkManager BMKG check gagal tak terduga: $error');
    return false;
  }
}

/// Abstraksi penjadwalan WorkManager agar mudah diuji dengan unit test/mock.
abstract class EarthquakeBackgroundScheduler {
  Future<void> initialize();
  Future<void> schedulePeriodicCheck({
    Duration frequency = earthquakeBackgroundMinimumInterval,
  });
  Future<void> cancelPeriodicCheck();
  Future<bool> isPeriodicCheckScheduled();
  Future<void> scheduleDebugOneOffCheck({
    Duration initialDelay = const Duration(seconds: 10),
  });
}

/// Implementasi default berbasis Android WorkManager.
/// Menjadi no-op aman pada platform non-Android.
class WorkmanagerEarthquakeScheduler
    implements EarthquakeBackgroundScheduler {
  final Workmanager _workmanager;
  bool _isInitialized = false;

  WorkmanagerEarthquakeScheduler({Workmanager? workmanager})
      : _workmanager = workmanager ?? Workmanager();

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> initialize() async {
    if (!_isAndroid || _isInitialized) return;
    try {
      await _workmanager.initialize(earthquakeBackgroundCallbackDispatcher);
      _isInitialized = true;
    } catch (error) {
      debugPrint('Gagal inisialisasi WorkManager: $error');
    }
  }

  @override
  Future<void> schedulePeriodicCheck({
    Duration frequency = earthquakeBackgroundMinimumInterval,
  }) async {
    if (!_isAndroid) return;
    await initialize();
    if (!_isInitialized) return;

    final effectiveFrequency = frequency < earthquakeBackgroundMinimumInterval
        ? earthquakeBackgroundMinimumInterval
        : frequency;

    try {
      await _workmanager.registerPeriodicTask(
        earthquakeBackgroundUniqueTaskName,
        earthquakeBackgroundTaskName,
        frequency: effectiveFrequency,
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        constraints: Constraints(networkType: NetworkType.connected),
        backoffPolicy: BackoffPolicy.exponential,
        backoffPolicyDelay: const Duration(minutes: 5),
      );
    } catch (error) {
      debugPrint('Gagal menjadwalkan WorkManager periodic task: $error');
    }
  }

  @override
  Future<void> cancelPeriodicCheck() async {
    if (!_isAndroid) return;
    await initialize();
    if (!_isInitialized) return;

    try {
      await _workmanager.cancelByUniqueName(earthquakeBackgroundUniqueTaskName);
    } catch (error) {
      debugPrint('Gagal membatalkan WorkManager periodic task: $error');
    }
  }

  @override
  Future<bool> isPeriodicCheckScheduled() async {
    if (!_isAndroid) return false;
    await initialize();
    if (!_isInitialized) return false;

    try {
      return await _workmanager.isScheduledByUniqueName(
        earthquakeBackgroundUniqueTaskName,
      );
    } catch (error) {
      debugPrint('Gagal memeriksa status WorkManager: $error');
      return false;
    }
  }

  @override
  Future<void> scheduleDebugOneOffCheck({
    Duration initialDelay = const Duration(seconds: 10),
  }) async {
    if (!_isAndroid || !kDebugMode) return;
    await initialize();
    if (!_isInitialized) return;

    try {
      await _workmanager.registerOneOffTask(
        earthquakeBackgroundDebugOneOffUniqueName,
        earthquakeBackgroundTaskName,
        initialDelay: initialDelay,
        existingWorkPolicy: ExistingWorkPolicy.replace,
        constraints: Constraints(networkType: NetworkType.connected),
      );
    } catch (error) {
      debugPrint('Gagal menjadwalkan one-off debug task: $error');
    }
  }
}
