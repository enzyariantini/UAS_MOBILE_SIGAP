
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

  static Future<void> showLogoutDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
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
              child: const Text(
                'BATAL',
                style: TextStyle(color: AppTheme.mediumGrey),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: AppTheme.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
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

    final totalEarthquakes =
        hasEarthquakeProvider ? _readEarthquakeCount(context) : 0;

    final reportStats = hasReportProvider
        ? _readReportStats(context)
        : (total: 0, waiting: 0);

    final totalEvacuations =
        hasEvacuationProvider ? _readEvacuationCount(context) : 0;

    final displayName = (adminName != null && adminName!.trim().isNotEmpty)
        ? adminName!.trim()
        : 'Admin SIGAP';

    final body = SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // HEADER PROFIL
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppTheme.navy,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.white.withValues(alpha: 0.4),
                            width: 2,
                          ),
                        ),
                        child: const CircleAvatar(
                          radius: 42,
                          backgroundColor: AppTheme.white,
                          child: Icon(
                            Icons.admin_panel_settings_rounded,
                            size: 46,
                            color: AppTheme.primaryRed,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        displayName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        adminEmail,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.white.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 13),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryRed,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_user,
                              color: AppTheme.white,
                              size: 15,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'ADMINISTRATOR',
                              style: TextStyle(
                                color: AppTheme.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // INFORMASI AKUN
                _sectionTitle(
                  icon: Icons.account_circle_outlined,
                  title: 'Informasi Akun',
                ),
                const SizedBox(height: 12),
                _infoCard(
                  children: [
                    _adminInfoTile(
                      icon: Icons.person_outline,
                      title: 'Nama Admin',
                      subtitle: displayName,
                    ),
                    _adminInfoTile(
                      icon: Icons.email_outlined,
                      title: 'Email Akun',
                      subtitle: adminEmail,
                    ),
                    _adminInfoTile(
                      icon: Icons.verified_user_outlined,
                      title: 'Peran Akun',
                      subtitle: 'Administrator SIGAP',
                    ),
                    _adminInfoTile(
                      icon: Icons.storage_outlined,
                      title: 'Status Autentikasi & Data',
                      subtitle: 'Mode Simulasi (memori lokal)',
                      showDivider: false,
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // RINGKASAN DATA
                _sectionTitle(
                  icon: Icons.analytics_outlined,
                  title: 'Ringkasan Data Dikelola',
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    if (hasEarthquakeProvider)
                      Expanded(
                        child: _statCard(
                          icon: Icons.public,
                          title: 'Data Gempa',
                          value: '$totalEarthquakes',
                          color: AppTheme.primaryRed,
                        ),
                      ),
                    if (hasEarthquakeProvider && hasReportProvider)
                      const SizedBox(width: 10),
                    if (hasReportProvider)
                      Expanded(
                        child: _statCard(
                          icon: Icons.assignment_outlined,
                          title: 'Laporan',
                          value: '${reportStats.total}',
                          color: AppTheme.navy,
                        ),
                      ),
                    if ((hasEarthquakeProvider || hasReportProvider) &&
                        hasEvacuationProvider)
                      const SizedBox(width: 10),
                    if (hasEvacuationProvider)
                      Expanded(
                        child: _statCard(
                          icon: Icons.location_on_outlined,
                          title: 'Evakuasi',
                          value: '$totalEvacuations',
                          color: AppTheme.success,
                        ),
                      ),
                  ],
                ),

                if (hasReportProvider) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.borderGrey),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.warning.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.pending_actions,
                            color: AppTheme.warning,
                            size: 23,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Laporan Menunggu Verifikasi',
                            style: TextStyle(
                              color: AppTheme.darkGrey,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          '${reportStats.waiting}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.warning,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // TOMBOL LOGOUT
                SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () => showLogoutDialog(context),
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text(
                      'KELUAR DARI PANEL ADMIN',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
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

                const SizedBox(height: 12),
                const Text(
                  'Setelah keluar, Anda harus masuk kembali untuk mengakses Panel Admin SIGAP.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: AppTheme.mediumGrey,
                  ),
                ),
                const SizedBox(height: 12),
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

  Widget _sectionTitle({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryRed, size: 21),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.navy,
          ),
        ),
      ],
    );
  }

  Widget _infoCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: Column(children: children),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 9),
          Text(
            value,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.mediumGrey,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _adminInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 3),
          minLeadingWidth: 38,
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.lightGrey,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: AppTheme.navy,
              size: 21,
            ),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.darkGrey,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.mediumGrey,
            ),
          ),
        ),
        if (showDivider)
          const Divider(height: 1, color: AppTheme.borderGrey),
      ],
    );
  }
}
