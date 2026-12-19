
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../providers/earthquake_notification_provider.dart';
import '../services/earthquake_notification_service.dart';

/// Halaman pengaturan notifikasi peringatan gempa BMKG.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen>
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
          content: Text(
            'Tidak dapat membuka pengaturan notifikasi Android.',
          ),
        ),
      );
    }
  }

  Future<void> _onCheckNow(
    EarthquakeNotificationProvider provider,
  ) async {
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
    final isGranted =
        permissionStatus == NotificationPermissionStatus.granted;

    final isPermanentlyDenied =
        permissionStatus ==
        NotificationPermissionStatus.permanentlyDenied;

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.navy,
        elevation: 0,
        title: const Text(
          'Notifikasi Gempa',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.navy,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 18),
                  _buildStatusCard(provider, isGranted),
                  const SizedBox(height: 14),
                  _buildToggleCard(provider),
                  if (!isGranted) ...[
                    const SizedBox(height: 14),
                    _buildPermissionCard(
                      provider,
                      isPermanentlyDenied,
                    ),
                  ],
                  const SizedBox(height: 14),
                  _buildCheckNowCard(provider),
                  const SizedBox(height: 14),
                  _buildInfoCard(provider),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: Colors.white,
              size: 27,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tetap Waspada',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Atur pemberitahuan informasi gempa bumi dari BMKG melalui aplikasi SIGAP.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(
    EarthquakeNotificationProvider provider,
    bool isGranted,
  ) {
    final isActive = provider.isEnabled && isGranted;

    final Color statusColor = isActive
        ? AppTheme.success
        : (provider.isEnabled ? AppTheme.warning : AppTheme.mediumGrey);

    final Color statusBackground = isActive
        ? AppTheme.success.withValues(alpha: 0.10)
        : (provider.isEnabled
            ? AppTheme.warning.withValues(alpha: 0.12)
            : AppTheme.lightGrey);

    final String statusLabel = isActive
        ? 'Aktif'
        : (provider.isEnabled ? 'Menunggu Izin Android' : 'Nonaktif');

    return _buildCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.primaryRed.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              provider.isEnabled
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
              color: AppTheme.primaryRed,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Status Peringatan Gempa',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusBackground,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isActive
                ? Icons.check_circle
                : Icons.info_outline,
            color: statusColor,
            size: 22,
          ),
        ],
      ),
    );
  }

  Widget _buildToggleCard(
    EarthquakeNotificationProvider provider,
  ) {
    return _buildCard(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 13,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.navy.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: AppTheme.navy,
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Aktifkan Notifikasi',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  provider.isEnabled
                      ? 'Peringatan gempa baru akan diperiksa.'
                      : 'Notifikasi peringatan gempa sedang dinonaktifkan.',
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppTheme.mediumGrey,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: provider.isEnabled,
            activeTrackColor: AppTheme.primaryRed,
            onChanged: provider.isUpdating
                ? null
                : (value) => _onToggleChanged(provider, value),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionCard(
    EarthquakeNotificationProvider provider,
    bool isPermanentlyDenied,
  ) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9EC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF0D9A5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFB7791F),
                size: 22,
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Izin Notifikasi Diperlukan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isPermanentlyDenied
                ? 'Izin notifikasi sebelumnya ditolak. Aktifkan izin aplikasi SIGAP melalui Pengaturan Android agar peringatan gempa dapat ditampilkan.'
                : 'Izinkan aplikasi SIGAP menampilkan notifikasi agar informasi gempa BMKG dapat diterima pada perangkat ini.',
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: AppTheme.darkGrey,
            ),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              if (!isPermanentlyDenied)
                ElevatedButton.icon(
                  onPressed: () => _onRequestPermission(provider),
                  icon: const Icon(
                    Icons.notifications_active_outlined,
                    size: 17,
                  ),
                  label: const Text('Izinkan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryRed,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () => _onOpenSettings(provider),
                icon: const Icon(
                  Icons.settings_outlined,
                  size: 17,
                ),
                label: const Text('Pengaturan Android'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryRed,
                  side: const BorderSide(
                    color: AppTheme.primaryRed,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckNowCard(
    EarthquakeNotificationProvider provider,
  ) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            Icons.public_outlined,
            'Pemeriksaan Data BMKG',
          ),
          const SizedBox(height: 10),
          const Text(
            'Periksa informasi gempa terbaru dari BMKG secara manual. Pemeriksaan otomatis juga dijadwalkan melalui Android WorkManager.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.5,
              color: AppTheme.mediumGrey,
            ),
          ),
          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: provider.isChecking || !provider.isEnabled
                  ? null
                  : () => _onCheckNow(provider),
              icon: provider.isChecking
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.refresh, size: 19),
              label: Text(
                provider.isChecking
                    ? 'Memeriksa BMKG...'
                    : 'Periksa Gempa Terbaru',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppTheme.borderGrey,
                disabledForegroundColor: AppTheme.mediumGrey,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
          if (kDebugMode && provider.hasBackgroundScheduler) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: !provider.isEnabled
                    ? null
                    : () => _onTriggerDebugBackground(provider),
                icon: const Icon(
                  Icons.schedule_outlined,
                  size: 18,
                ),
                label: const Text(
                  'Uji Cek Latar Belakang (Debug)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.navy,
                  side: const BorderSide(
                    color: AppTheme.borderGrey,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ),
          ],
          if (provider.lastStatusMessage != null) ...[
            const SizedBox(height: 13),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: AppTheme.lightGrey,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                provider.lastStatusMessage!,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: AppTheme.darkGrey,
                ),
              ),
            ),
          ],
          const SizedBox(height: 13),
          const Divider(height: 1, color: AppTheme.borderGrey),
          const SizedBox(height: 12),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                color: AppTheme.mediumGrey,
                size: 17,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pemeriksaan otomatis memiliki interval minimum sekitar 15 menit. Waktu pemeriksaan dapat tertunda karena penghematan baterai Android. Jika aplikasi di-force stop, pemeriksaan latar belakang berhenti sampai aplikasi dibuka kembali.',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.5,
                    color: AppTheme.mediumGrey,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    EarthquakeNotificationProvider provider,
  ) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            Icons.settings_suggest_outlined,
            'Informasi Sistem Notifikasi',
          ),
          const SizedBox(height: 15),
          _infoRow(
            'Channel Android',
            EarthquakeNotificationService.channelName,
          ),
          const Divider(height: 22, color: AppTheme.borderGrey),
          _infoRow(
            'Status Baseline',
            provider.baselineInitialized
                ? 'Sudah dibuat'
                : 'Belum dibuat',
          ),
          const Divider(height: 22, color: AppTheme.borderGrey),
          _infoRow(
            'ID Gempa Tersimpan',
            '${provider.seenCount} / ${EarthquakeNotificationService.maxStoredIds}',
          ),
          const Divider(height: 22, color: AppTheme.borderGrey),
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

  Widget _buildSectionTitle(
    IconData icon,
    String title,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 21,
          color: AppTheme.navy,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.navy,
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTheme.mediumGrey,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkGrey,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(17),
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.borderGrey.withValues(alpha: 0.8),
        ),
      ),
      child: child,
    );
  }
}
