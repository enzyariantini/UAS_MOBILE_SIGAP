import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../providers/earthquake_notification_provider.dart';
import '../services/earthquake_notification_service.dart';

/// Halaman pengaturan notifikasi peringatan gempa BMKG (notifikasi lokal).
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<EarthquakeNotificationProvider>();
      if (!provider.isInitialized) {
        provider.initialize();
      } else {
        provider.refreshPermissionStatus();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<EarthquakeNotificationProvider>().refreshPermissionStatus();
    }
  }

  Future<void> _onToggleChanged(
    EarthquakeNotificationProvider provider,
    bool value,
  ) async {
    await provider.setEnabled(value);
    if (!mounted) return;
    final message = provider.lastStatusMessage;
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  Future<void> _onRequestPermission(
    EarthquakeNotificationProvider provider,
  ) async {
    final granted = await provider.requestPermission(force: true);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          granted
              ? 'Izin notifikasi berhasil diaktifkan.'
              : 'Izin notifikasi ditolak. Aktifkan melalui pengaturan Android.',
        ),
      ),
    );
  }

  Future<void> _onOpenSettings(
    EarthquakeNotificationProvider provider,
  ) async {
    final opened = await provider.openSystemNotificationSettings();
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka pengaturan notifikasi Android.'),
        ),
      );
    }
  }

  Future<void> _onCheckNow(EarthquakeNotificationProvider provider) async {
    final result = await provider.checkForNewEarthquakes();
    if (!mounted) return;
    final message = result.message;
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  Future<void> _onTriggerDebugBackground(
    EarthquakeNotificationProvider provider,
  ) async {
    await provider.triggerDebugBackgroundCheck();
    if (!mounted) return;
    final message = provider.lastStatusMessage;
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EarthquakeNotificationProvider>();
    final permissionStatus = provider.permissionStatus;
    final isGranted = permissionStatus == NotificationPermissionStatus.granted;
    final isPermanentlyDenied =
        permissionStatus == NotificationPermissionStatus.permanentlyDenied;

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text(
          'Notifikasi Gempa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildStatusCard(provider, isGranted),
                  const SizedBox(height: 16),
                  _buildToggleCard(provider),
                  if (!isGranted) ...[
                    const SizedBox(height: 16),
                    _buildPermissionCard(provider, isPermanentlyDenied),
                  ],
                  const SizedBox(height: 16),
                  _buildCheckNowCard(provider),
                  const SizedBox(height: 16),
                  _buildInfoCard(provider),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(
    EarthquakeNotificationProvider provider,
    bool isGranted,
  ) {
    final isActive = provider.isEnabled && isGranted;
    final badgeColor = isActive
        ? const Color(0xFF2E7D32)
        : (provider.isEnabled ? Colors.orange.shade800 : Colors.grey.shade700);
    final badgeBg = isActive
        ? const Color(0xFFE8F5E9)
        : (provider.isEnabled
            ? const Color(0xFFFFF3E0)
            : const Color(0xFFEEEEEE));
    final statusLabel = isActive
        ? 'Aktif'
        : (provider.isEnabled ? 'Menunggu Izin Android' : 'Nonaktif');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              provider.isEnabled
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
              color: AppTheme.primaryRed,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Peringatan Gempa BMKG',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleCard(EarthquakeNotificationProvider provider) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ),
        activeThumbColor: AppTheme.primaryRed,
        title: const Text(
          'Aktifkan Notifikasi Gempa',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: AppTheme.darkGrey,
          ),
        ),
        subtitle: Text(
          provider.isEnabled
              ? 'Notifikasi lokal akan muncul saat gempa baru BMKG terdeteksi.'
              : 'Tidak ada notifikasi gempa baru yang akan dikirim.',
          style: const TextStyle(fontSize: 13),
        ),
        value: provider.isEnabled,
        onChanged: provider.isUpdating
            ? null
            : (value) => _onToggleChanged(provider, value),
      ),
    );
  }

  Widget _buildPermissionCard(
    EarthquakeNotificationProvider provider,
    bool isPermanentlyDenied,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFE082)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange.shade800,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Izin Notifikasi Android Diperlukan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isPermanentlyDenied
                ? 'Izin notifikasi sebelumnya ditolak. Silakan aktifkan izin notifikasi untuk aplikasi SIGAP melalui Pengaturan Android agar peringatan gempa dapat tampil.'
                : 'Izinkan aplikasi SIGAP menampilkan notifikasi agar peringatan gempa BMKG dapat diterima di perangkat ini.',
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.darkGrey,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              if (!isPermanentlyDenied)
                ElevatedButton.icon(
                  onPressed: () => _onRequestPermission(provider),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Izinkan Notifikasi'),
                ),
              OutlinedButton.icon(
                onPressed: () => _onOpenSettings(provider),
                icon: const Icon(Icons.settings_outlined),
                label: const Text('Buka Pengaturan Android'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryRed,
                  side: const BorderSide(color: AppTheme.primaryRed),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckNowCard(EarthquakeNotificationProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pemeriksaan Data BMKG',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGrey,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pemeriksaan otomatis dijadwalkan melalui Android WorkManager (interval minimum 15 menit) dan dapat tertunda karena penghematan baterai/Doze. Jika aplikasi di-force stop, pemeriksaan latar belakang berhenti sampai aplikasi dibuka kembali.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.black54,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: provider.isChecking || !provider.isEnabled
                ? null
                : () => _onCheckNow(provider),
            icon: provider.isChecking
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.refresh),
            label: Text(
              provider.isChecking
                  ? 'Memeriksa BMKG...'
                  : 'Periksa Gempa Terbaru Sekarang',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          if (kDebugMode && provider.hasBackgroundScheduler) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: !provider.isEnabled
                  ? null
                  : () => _onTriggerDebugBackground(provider),
              icon: const Icon(Icons.schedule_outlined),
              label: const Text('Uji Cek Latar Belakang (Debug)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryRed,
                side: const BorderSide(color: AppTheme.primaryRed),
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
          if (provider.lastStatusMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              provider.lastStatusMessage!,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.darkGrey,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard(EarthquakeNotificationProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi Channel & Deduplikasi',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGrey,
            ),
          ),
          const Divider(height: 20),
          _infoRow(
            'Channel Android',
            EarthquakeNotificationService.channelName,
          ),
          const SizedBox(height: 8),
          _infoRow(
            'Status Baseline',
            provider.baselineInitialized ? 'Sudah dibuat' : 'Belum dibuat',
          ),
          const SizedBox(height: 8),
          _infoRow(
            'ID Gempa Tersimpan',
            '${provider.seenCount} / ${EarthquakeNotificationService.maxStoredIds}',
          ),
          const SizedBox(height: 8),
          _infoRow(
            'Pemeriksaan Latar Belakang',
            provider.hasBackgroundScheduler
                ? (provider.isBackgroundScheduled
                    ? 'Dijadwalkan (~15 menit)'
                    : 'Nonaktif')
                : 'Belum tersedia',
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkGrey,
            ),
          ),
        ),
      ],
    );
  }
}
