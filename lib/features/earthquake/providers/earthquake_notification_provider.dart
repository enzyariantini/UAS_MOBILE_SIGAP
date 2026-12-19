import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/earthquake_background_worker.dart';
import '../services/earthquake_notification_service.dart';

/// Provider state untuk pengaturan dan pemeriksaan notifikasi lokal gempa BMKG
/// baik saat aplikasi berjalan (foreground) maupun melalui Android WorkManager
/// di latar belakang.
class EarthquakeNotificationProvider extends ChangeNotifier {
  final EarthquakeNotificationService _service;
  final EarthquakeBackgroundScheduler? scheduler;

  Timer? _pollingTimer;
  bool _isChecking = false;
  bool _isUpdating = false;
  bool _isBackgroundScheduled = false;
  String? _lastStatusMessage;
  EarthquakeNotificationCheckStatus? _lastStatus;

  EarthquakeNotificationProvider(
    this._service, {
    this.scheduler,
  });

  bool get isInitialized => _service.isInitialized;
  bool get isEnabled => _service.isEnabled;
  bool get baselineInitialized => _service.baselineInitialized;
  bool get permissionRequested => _service.permissionRequested;
  NotificationPermissionStatus get permissionStatus =>
      _service.permissionStatus;
  int get seenCount => _service.seenIds.length;
  bool get isChecking => _isChecking;
  bool get isUpdating => _isUpdating;
  bool get hasBackgroundScheduler => scheduler != null;
  bool get isBackgroundScheduled => _isBackgroundScheduled;
  String? get lastStatusMessage => _lastStatusMessage;
  EarthquakeNotificationCheckStatus? get lastStatus => _lastStatus;

  /// Menginisialisasi service notifikasi dan menyinkronkan jadwal WorkManager
  /// sesuai preferensi tersimpan tanpa membuat jadwal duplikat.
  Future<void> initialize({
    bool requestPermissionIfNeeded = false,
    bool checkOnStart = false,
  }) async {
    await _service.initialize();
    if (requestPermissionIfNeeded &&
        _service.isEnabled &&
        !_service.permissionRequested) {
      await _service.requestPermission();
    }
    await _syncBackgroundSchedule();
    notifyListeners();

    if (checkOnStart && _service.isEnabled) {
      await checkForNewEarthquakes();
    }
  }

  /// Menyinkronkan jadwal periodic WorkManager dengan preferensi pengguna.
  Future<void> _syncBackgroundSchedule() async {
    final backgroundScheduler = scheduler;
    if (backgroundScheduler == null) return;

    await backgroundScheduler.initialize();
    if (_service.isEnabled) {
      final alreadyScheduled =
          await backgroundScheduler.isPeriodicCheckScheduled();
      if (!alreadyScheduled) {
        await backgroundScheduler.schedulePeriodicCheck();
      }
      _isBackgroundScheduled =
          await backgroundScheduler.isPeriodicCheckScheduled();
    } else {
      await backgroundScheduler.cancelPeriodicCheck();
      _isBackgroundScheduled = false;
    }
  }

  /// Mengubah status aktif/nonaktif notifikasi gempa serta menjadwalkan atau
  /// membatalkan task WorkManager secara konsisten.
  Future<void> setEnabled(bool enabled) async {
    if (_isUpdating) return;
    _isUpdating = true;
    notifyListeners();

    try {
      await _service.setEnabled(enabled);
      await _syncBackgroundSchedule();
      _lastStatusMessage = enabled
          ? 'Notifikasi peringatan gempa diaktifkan. Baseline data diperbarui.'
          : 'Notifikasi peringatan gempa dinonaktifkan.';
      _lastStatus = enabled
          ? EarthquakeNotificationCheckStatus.baselineCreated
          : EarthquakeNotificationCheckStatus.disabled;
    } catch (error) {
      _lastStatusMessage = 'Gagal menyimpan pengaturan notifikasi: $error';
      _lastStatus = EarthquakeNotificationCheckStatus.error;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  /// Menjadwalkan one-off task WorkManager khusus mode debug untuk pengujian
  /// cepat di perangkat Android tanpa mengubah interval periodic 15 menit.
  Future<bool> triggerDebugBackgroundCheck() async {
    final backgroundScheduler = scheduler;
    if (backgroundScheduler == null) return false;
    if (!_service.isEnabled) {
      _lastStatusMessage =
          'Aktifkan notifikasi terlebih dahulu sebelum menguji latar belakang.';
      notifyListeners();
      return false;
    }

    await backgroundScheduler.scheduleDebugOneOffCheck();
    _lastStatusMessage =
        'Uji pemeriksaan latar belakang (debug) dijadwalkan (~10 detik).';
    notifyListeners();
    return true;
  }

  /// Memperbarui status izin notifikasi dari sistem Android.
  Future<NotificationPermissionStatus> refreshPermissionStatus() async {
    final status = await _service.refreshPermissionStatus();
    notifyListeners();
    return status;
  }

  /// Meminta izin notifikasi Android 13+.
  Future<bool> requestPermission({bool force = false}) async {
    final granted = await _service.requestPermission(force: force);
    _lastStatusMessage = granted
        ? 'Izin notifikasi berhasil diberikan.'
        : 'Izin notifikasi belum aktif. Aktifkan melalui pengaturan Android.';
    notifyListeners();
    return granted;
  }

  /// Membuka pengaturan notifikasi aplikasi di Android.
  Future<bool> openSystemNotificationSettings() {
    return _service.openSystemNotificationSettings();
  }

  /// Menjalankan pemeriksaan data BMKG untuk kemungkinan gempa baru.
  Future<EarthquakeNotificationCheckResult> checkForNewEarthquakes() async {
    if (_isChecking) {
      return const EarthquakeNotificationCheckResult(
        status: EarthquakeNotificationCheckStatus.noNewData,
        message: 'Pemeriksaan gempa sedang berlangsung.',
      );
    }

    _isChecking = true;
    notifyListeners();

    try {
      final result = await _service.checkForNewEarthquakes();
      _lastStatus = result.status;
      _lastStatusMessage = result.message;
      return result;
    } finally {
      _isChecking = false;
      notifyListeners();
    }
  }

  /// Memulai pemeriksaan berkala selama aplikasi berada di foreground.
  void startForegroundPolling({
    Duration interval = const Duration(minutes: 5),
  }) {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(interval, (_) {
      if (_service.isEnabled) {
        checkForNewEarthquakes();
      }
    });
  }

  /// Menghentikan pemeriksaan berkala di foreground.
  void stopForegroundPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  void dispose() {
    stopForegroundPolling();
    super.dispose();
  }
}
