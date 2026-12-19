import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/screens/login_screen.dart';
import '../../earthquake/providers/earthquake_provider.dart';
import '../../evacuation/providers/evacuation_provider.dart';
import '../../reports/providers/report_provider.dart';
import 'admin_login_screen.dart';

class AdminProfileScreen extends StatelessWidget {
  final String adminEmail;
  final String? adminName;
  final bool showAppBar;

  const AdminProfileScreen({
    super.key,
    this.adminEmail = AdminLoginScreen.adminEmail,
    this.adminName,
    this.showAppBar = false,
  });

  /// Menampilkan dialog konfirmasi logout lalu membersihkan stack navigasi
  /// agar admin tidak dapat kembali ke halaman admin lewat tombol back.
  static Future<void> showLogoutDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.logout, color: AppTheme.primaryRed),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Konfirmasi Keluar',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari Panel Admin SIGAP?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('BATAL'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: AppTheme.white,
                minimumSize: const Size(0, 42),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              child: const Text(
                'YA, KELUAR',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  int _readEarthquakeCount(BuildContext context) {
    try {
      return context.watch<EarthquakeProvider>().earthquakes.length;
    } on ProviderNotFoundException {
      return 0;
    }
  }

  ({int total, int waiting}) _readReportStats(BuildContext context) {
    try {
      final reports = context.watch<ReportProvider>().reports;
      final waiting = reports
          .where((report) => report.status == 'Menunggu Verifikasi')
          .length;
      return (total: reports.length, waiting: waiting);
    } on ProviderNotFoundException {
      return (total: 0, waiting: 0);
    }
  }

  int _readEvacuationCount(BuildContext context) {
    try {
      return context.watch<EvacuationProvider>().locations.length;
    } on ProviderNotFoundException {
      return 0;
    }
  }

  bool _hasProvider<T extends Object>(BuildContext context) {
    try {
      context.read<T>();
      return true;
    } on ProviderNotFoundException {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasEarthquakeProvider = _hasProvider<EarthquakeProvider>(context);
    final hasReportProvider = _hasProvider<ReportProvider>(context);
    final hasEvacuationProvider = _hasProvider<EvacuationProvider>(context);

    final totalEarthquakes = hasEarthquakeProvider
        ? _readEarthquakeCount(context)
        : 0;
    final reportStats = hasReportProvider
        ? _readReportStats(context)
        : (total: 0, waiting: 0);
    final totalEvacuations = hasEvacuationProvider
        ? _readEvacuationCount(context)
        : 0;

    final displayName = (adminName != null && adminName!.trim().isNotEmpty)
        ? adminName!.trim()
        : 'Admin SIGAP';

    final body = SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 46,
                        backgroundColor: Color(0xFFFFCDD2),
                        child: Icon(
                          Icons.admin_panel_settings,
                          size: 52,
                          color: AppTheme.primaryRed,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        displayName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkGrey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        adminEmail,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFFFCDD2)),
                        ),
                        child: const Text(
                          'Administrator',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informasi Akun Admin',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkGrey,
                        ),
                      ),
                      const Divider(height: 24),
                      _adminInfoTile(
                        icon: Icons.verified_user_outlined,
                        title: 'Peran Akun',
                        subtitle: 'Administrator SIGAP',
                      ),
                      _adminInfoTile(
                        icon: Icons.email_outlined,
                        title: 'Email Akun',
                        subtitle: adminEmail,
                      ),
                      _adminInfoTile(
                        icon: Icons.storage_outlined,
                        title: 'Status Autentikasi & Data',
                        subtitle: 'Mode Simulasi (memori lokal)',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ringkasan Data Dikelola',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkGrey,
                        ),
                      ),
                      const Divider(height: 24),
                      if (hasEarthquakeProvider)
                        _adminInfoTile(
                          icon: Icons.public,
                          title: 'Total Data Informasi Gempa',
                          subtitle: '$totalEarthquakes data aktif',
                        ),
                      if (hasReportProvider)
                        _adminInfoTile(
                          icon: Icons.fact_check_outlined,
                          title: 'Laporan Pengguna',
                          subtitle:
                              '${reportStats.total} laporan (${reportStats.waiting} menunggu verifikasi)',
                        ),
                      if (hasEvacuationProvider)
                        _adminInfoTile(
                          icon: Icons.location_on_outlined,
                          title: 'Total Lokasi Evakuasi',
                          subtitle: '$totalEvacuations lokasi terdaftar',
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () => showLogoutDialog(context),
                    icon: const Icon(Icons.logout),
                    label: const Text(
                      'KELUAR ADMIN',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryRed,
                      side: const BorderSide(
                        color: AppTheme.primaryRed,
                        width: 1.4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Setelah keluar, Anda harus masuk kembali untuk mengakses Panel Admin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!showAppBar) {
      return body;
    }

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text(
          'Profil Admin',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Keluar Admin',
            icon: const Icon(Icons.logout),
            onPressed: () => showLogoutDialog(context),
          ),
        ],
      ),
      body: body,
    );
  }

  Widget _adminInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppTheme.primaryRed, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: AppTheme.darkGrey,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
      ),
    );
  }
}
