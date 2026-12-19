import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/earthquake_model.dart';
import '../repositories/earthquake_repository.dart';

/// Status izin notifikasi pada perangkat.
enum NotificationPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
}

/// Hasil satu siklus pemeriksaan gempa BMKG untuk notifikasi lokal.
enum EarthquakeNotificationCheckStatus {
  disabled,
  baselineCreated,
  noNewData,
  notified,
  emptyData,
  permissionDenied,
  error,
}

class EarthquakeNotificationCheckResult {
  final EarthquakeNotificationCheckStatus status;
  final int notifiedCount;
  final int totalFetched;
  final String? message;

  const EarthquakeNotificationCheckResult({
    required this.status,
    this.notifiedCount = 0,
    this.totalFetched = 0,
    this.message,
  });
}

/// Abstraksi klien notifikasi agar [EarthquakeNotificationService] mudah diuji
/// tanpa memerlukan plugin Android sungguhan.
abstract class EarthquakeNotificationClient {
  Future<bool> initialize();
  Future<bool?> areNotificationsEnabled();
  Future<bool?> requestNotificationsPermission();
  Future<bool?> openAppNotificationSettings();
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  });
}

/// Implementasi default berbasis `flutter_local_notifications` untuk Android.
class LocalEarthquakeNotificationClient implements EarthquakeNotificationClient {
  final FlutterLocalNotificationsPlugin _plugin;

  LocalEarthquakeNotificationClient({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  @override
  Future<bool> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(
      android: androidSettings,
    );

    final initialized = await _plugin.initialize(settings: settings);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          EarthquakeNotificationService.channelId,
          EarthquakeNotificationService.channelName,
          description: EarthquakeNotificationService.channelDescription,
          importance: Importance.high,
        ),
      );
    }

    return initialized ?? false;
  }

  @override
  Future<bool?> areNotificationsEnabled() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return true;
    return androidPlugin.areNotificationsEnabled();
  }

  @override
  Future<bool?> requestNotificationsPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return true;
    return androidPlugin.requestNotificationsPermission();
  }

  @override
  Future<bool?> openAppNotificationSettings() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return false;
    return androidPlugin.openAppNotificationSettings();
  }

  @override
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      EarthquakeNotificationService.channelId,
      EarthquakeNotificationService.channelName,
      channelDescription: EarthquakeNotificationService.channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }
}

/// Service notifikasi lokal peringatan gempa BMKG beserta penyimpanan
/// preferensi, pembuatan baseline awal, dan deduplikasi ID gempa.
class EarthquakeNotificationService {
  static const String channelId = 'earthquake_alerts';
  static const String channelName = 'SIGAP Earthquake Alerts';
  static const String channelDescription =
      'Peringatan informasi gempa bumi dari BMKG.';

  static const String prefEnabledKey = 'earthquake_notifications_enabled';
  static const String prefBaselineInitializedKey =
      'earthquake_notifications_baseline_initialized';
  static const String prefSeenIdsKey = 'earthquake_notifications_seen_ids';
  static const String prefPermissionRequestedKey =
      'earthquake_notifications_permission_requested';

  /// Batas maksimal ID gempa yang disimpan agar penyimpanan tidak membengkak.
  static const int maxStoredIds = 100;

  final EarthquakeRepository repository;
  final EarthquakeNotificationClient _client;
  final Future<SharedPreferences> Function() _prefsProvider;

  bool _isInitialized = false;
  bool _isEnabled = true;
  bool _baselineInitialized = false;
  bool _permissionRequested = false;
  NotificationPermissionStatus _permissionStatus =
      NotificationPermissionStatus.denied;
  final List<String> _seenIds = <String>[];

  EarthquakeNotificationService({
    required this.repository,
    EarthquakeNotificationClient? client,
    Future<SharedPreferences> Function()? prefsProvider,
  })  : _client = client ?? LocalEarthquakeNotificationClient(),
        _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  bool get isInitialized => _isInitialized;
  bool get isEnabled => _isEnabled;
  bool get baselineInitialized => _baselineInitialized;
  bool get permissionRequested => _permissionRequested;
  NotificationPermissionStatus get permissionStatus => _permissionStatus;
  List<String> get seenIds => List.unmodifiable(_seenIds);

  /// Menginisialisasi service, channel notifikasi Android, preferensi, dan
  /// status izin tanpa melempar exception fatal ke UI.
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      final prefs = await _prefsProvider();
      _isEnabled = prefs.getBool(prefEnabledKey) ?? true;
      _baselineInitialized =
          prefs.getBool(prefBaselineInitializedKey) ?? false;
      _permissionRequested =
          prefs.getBool(prefPermissionRequestedKey) ?? false;
      _seenIds
        ..clear()
        ..addAll(prefs.getStringList(prefSeenIdsKey) ?? const <String>[]);
      _trimSeenIds();

      final pluginReady = await _client.initialize();
      await refreshPermissionStatus();
      _isInitialized = true;
      return pluginReady;
    } catch (error) {
      debugPrint('Gagal inisialisasi notifikasi gempa: $error');
      return false;
    }
  }

  /// Memperbarui status izin notifikasi dari sistem operasi.
  Future<NotificationPermissionStatus> refreshPermissionStatus() async {
    try {
      final enabled = await _client.areNotificationsEnabled();
      if (enabled == true) {
        _permissionStatus = NotificationPermissionStatus.granted;
      } else if (_permissionRequested) {
        _permissionStatus = NotificationPermissionStatus.permanentlyDenied;
      } else {
        _permissionStatus = NotificationPermissionStatus.denied;
      }
    } catch (error) {
      debugPrint('Gagal memeriksa izin notifikasi: $error');
    }
    return _permissionStatus;
  }

  /// Meminta izin `POST_NOTIFICATIONS` (Android 13+).
  /// Tidak meminta ulang otomatis bila sudah pernah diminta, kecuali [force]
  /// bernilai true (misalnya dari tombol di halaman pengaturan).
  Future<bool> requestPermission({bool force = false}) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final currentEnabled = await _client.areNotificationsEnabled();
      if (currentEnabled == true) {
        _permissionStatus = NotificationPermissionStatus.granted;
        return true;
      }

      if (_permissionRequested && !force) {
        _permissionStatus = NotificationPermissionStatus.permanentlyDenied;
        return false;
      }

      final prefs = await _prefsProvider();
      _permissionRequested = true;
      await prefs.setBool(prefPermissionRequestedKey, true);

      final granted = await _client.requestNotificationsPermission();
      if (granted == true) {
        _permissionStatus = NotificationPermissionStatus.granted;
        return true;
      }

      _permissionStatus = NotificationPermissionStatus.permanentlyDenied;
      return false;
    } catch (error) {
      debugPrint('Gagal meminta izin notifikasi: $error');
      return false;
    }
  }

  /// Membuka halaman pengaturan notifikasi aplikasi di Android.
  Future<bool> openSystemNotificationSettings() async {
    try {
      final opened = await _client.openAppNotificationSettings();
      return opened ?? false;
    } catch (error) {
      debugPrint('Gagal membuka pengaturan notifikasi Android: $error');
      return false;
    }
  }

  /// Mengaktifkan atau menonaktifkan notifikasi gempa.
  /// Saat diaktifkan kembali, baseline diperbarui secara aman agar gempa lama
  /// tidak dikirim bertubi-tubi.
  Future<void> setEnabled(bool enabled) async {
    if (!_isInitialized) {
      await initialize();
    }

    _isEnabled = enabled;
    final prefs = await _prefsProvider();
    await prefs.setBool(prefEnabledKey, enabled);

    if (enabled) {
      await refreshPermissionStatus();
      if (_permissionStatus == NotificationPermissionStatus.denied) {
        await requestPermission();
      }
      final baselineUpdated = await refreshBaseline();
      if (!baselineUpdated) {
        _baselineInitialized = false;
        await prefs.setBool(prefBaselineInitializedKey, false);
      }
    }
  }

  /// Menyimpan ID gempa BMKG terbaru sebagai baseline tanpa mengirim notifikasi.
  Future<bool> refreshBaseline() async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final earthquakes = await repository.fetchBmkgEarthquakes();
      final validIds = _extractValidIds(earthquakes);
      if (validIds.isEmpty) {
        return false;
      }

      await _recordSeenIds(validIds);
      _baselineInitialized = true;
      final prefs = await _prefsProvider();
      await prefs.setBool(prefBaselineInitializedKey, true);
      return true;
    } catch (error) {
      debugPrint('Gagal memperbarui baseline gempa: $error');
      return false;
    }
  }

  /// Memeriksa data BMKG dan mengirim notifikasi lokal jika terdapat gempa baru
  /// setelah baseline dibuat.
  Future<EarthquakeNotificationCheckResult> checkForNewEarthquakes() async {
    if (!_isInitialized) {
      await initialize();
    }

    if (!_isEnabled) {
      return const EarthquakeNotificationCheckResult(
        status: EarthquakeNotificationCheckStatus.disabled,
        message: 'Notifikasi gempa sedang dinonaktifkan.',
      );
    }

    final List<EarthquakeModel> earthquakes;
    try {
      earthquakes = await repository.fetchBmkgEarthquakes();
    } catch (error) {
      return EarthquakeNotificationCheckResult(
        status: EarthquakeNotificationCheckStatus.error,
        message: 'Gagal memeriksa data gempa BMKG: $error',
      );
    }

    final validEarthquakes = earthquakes
        .where((item) => item.id.trim().isNotEmpty)
        .toList(growable: false);

    if (validEarthquakes.isEmpty) {
      return const EarthquakeNotificationCheckResult(
        status: EarthquakeNotificationCheckStatus.emptyData,
        message: 'Belum ada data gempa BMKG yang valid.',
      );
    }

    // Penggunaan pertama: bentuk baseline tanpa mengirim notifikasi apa pun.
    if (!_baselineInitialized) {
      await _recordSeenIds(validEarthquakes.map((e) => e.id));
      _baselineInitialized = true;
      final prefs = await _prefsProvider();
      await prefs.setBool(prefBaselineInitializedKey, true);
      return EarthquakeNotificationCheckResult(
        status: EarthquakeNotificationCheckStatus.baselineCreated,
        totalFetched: validEarthquakes.length,
        message: 'Baseline awal data gempa berhasil dibuat.',
      );
    }

    final seenSet = _seenIds.toSet();
    final unseen = validEarthquakes
        .where((item) => !seenSet.contains(item.id))
        .toList(growable: false);

    if (unseen.isEmpty) {
      return EarthquakeNotificationCheckResult(
        status: EarthquakeNotificationCheckStatus.noNewData,
        totalFetched: validEarthquakes.length,
        message: 'Tidak ada gempa baru dari BMKG.',
      );
    }

    await refreshPermissionStatus();
    if (_permissionStatus != NotificationPermissionStatus.granted) {
      return EarthquakeNotificationCheckResult(
        status: EarthquakeNotificationCheckStatus.permissionDenied,
        totalFetched: validEarthquakes.length,
        message: 'Izin notifikasi belum diberikan pada perangkat Android.',
      );
    }

    // Kirim hanya gempa terbaru agar tidak membanjiri pengguna saat banyak
    // data baru masuk sekaligus, lalu tandai seluruh ID terbaru sebagai seen.
    final newest = unseen.first;
    try {
      await _client.showNotification(
        id: notificationIdFor(newest.id),
        title: buildNotificationTitle(newest),
        body: buildNotificationBody(newest),
        payload: newest.id,
      );
    } catch (error) {
      return EarthquakeNotificationCheckResult(
        status: EarthquakeNotificationCheckStatus.error,
        totalFetched: validEarthquakes.length,
        message: 'Gagal menampilkan notifikasi lokal: $error',
      );
    }

    await _recordSeenIds(unseen.map((e) => e.id));

    return EarthquakeNotificationCheckResult(
      status: EarthquakeNotificationCheckStatus.notified,
      notifiedCount: 1,
      totalFetched: validEarthquakes.length,
      message: 'Notifikasi gempa baru berhasil ditampilkan.',
    );
  }

  /// Menyusun judul notifikasi berdasarkan data gempa yang tersedia.
  static String buildNotificationTitle(EarthquakeModel earthquake) {
    if (earthquake.magnitude.isFinite && earthquake.magnitude > 0) {
      return 'Peringatan Gempa BMKG - Magnitudo '
          '${earthquake.magnitude.toStringAsFixed(1)}';
    }
    return 'Peringatan Gempa BMKG';
  }

  /// Menyusun isi notifikasi hanya dari informasi yang benar-benar tersedia.
  static String buildNotificationBody(EarthquakeModel earthquake) {
    final parts = <String>[];

    final location = earthquake.location.trim();
    if (location.isNotEmpty && location != 'Lokasi belum tersedia') {
      final isFelt = earthquake.impact.trim().toLowerCase().startsWith(
            'dirasakan:',
          );
      final verb = isFelt ? 'dirasakan' : 'terdeteksi';
      parts.add('Gempa $verb di wilayah $location.');
    }

    if (earthquake.depth.isFinite && earthquake.depth > 0) {
      parts.add('Kedalaman ${earthquake.formattedDepth}.');
    }

    final timeText = _extractDisplayTime(earthquake);
    if (timeText != null) {
      parts.add('Waktu kejadian $timeText.');
    }

    if (parts.isEmpty) {
      return 'Terdapat pembaruan informasi gempa dari BMKG.';
    }

    return parts.join(' ');
  }

  /// Menghasilkan ID integer positif yang deterministik dari ID string gempa.
  static int notificationIdFor(String earthquakeId) {
    var hash = 0x811c9dc5;
    for (final unit in earthquakeId.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  static String? _extractDisplayTime(EarthquakeModel earthquake) {
    final raw = earthquake.dateTime.trim();
    if (raw.isEmpty || raw == 'Waktu belum tersedia') return null;

    final parsed = earthquake.parsedDateTime;
    if (parsed == null) return raw;

    final hour = parsed.hour.toString().padLeft(2, '0');
    final minute = parsed.minute.toString().padLeft(2, '0');
    final tzMatch = RegExp(
      r'\b(WITA|WIB|WIT|UTC)\b',
      caseSensitive: false,
    ).firstMatch(raw);
    final tzSuffix =
        tzMatch != null ? ' ${tzMatch.group(1)!.toUpperCase()}' : '';
    return '$hour:$minute$tzSuffix';
  }

  List<String> _extractValidIds(List<EarthquakeModel> earthquakes) {
    return earthquakes
        .map((e) => e.id.trim())
        .where((id) => id.isNotEmpty)
        .toList(growable: false);
  }

  Future<void> _recordSeenIds(Iterable<String> ids) async {
    for (final rawId in ids) {
      final id = rawId.trim();
      if (id.isEmpty) continue;
      _seenIds.remove(id);
      _seenIds.add(id);
    }
    _trimSeenIds();

    final prefs = await _prefsProvider();
    await prefs.setStringList(prefSeenIdsKey, _seenIds);
  }

  void _trimSeenIds() {
    if (_seenIds.length > maxStoredIds) {
      _seenIds.removeRange(0, _seenIds.length - maxStoredIds);
    }
  }
}
