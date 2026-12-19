
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../earthquake/providers/earthquake_provider.dart';
import '../../evacuation/providers/evacuation_provider.dart';
import '../../evacuation/screens/admin_evacuation_screen.dart';
import '../../reports/providers/report_provider.dart';
import 'admin_earthquake_screen.dart';
import 'admin_profile_screen.dart';
import 'admin_report_verification_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String adminEmail;
  final String? adminName;

  const AdminDashboardScreen({
    super.key,
    this.adminEmail = '',
    this.adminName,
  });

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState
    extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  String get _displayName {
    if (widget.adminName != null &&
        widget.adminName!.trim().isNotEmpty) {
      return widget.adminName!.trim();
    }
    return 'Admin SIGAP';
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openEarthquake() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminEarthquakeScreen(),
      ),
    );
  }

  void _logout() {
    AdminProfileScreen.showLogoutDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    final reportProvider =
        Provider.of<ReportProvider?>(context, listen: false);

    final evacuationProvider =
        Provider.of<EvacuationProvider?>(context, listen: false);

    final pages = <Widget>[
      _AdminHomeTab(
        adminName: _displayName,
        onOpenEarthquake: _openEarthquake,
        onOpenVerification: () => _onItemTapped(1),
        onOpenEvacuation: () => _onItemTapped(2),
      ),
      reportProvider != null
          ? const AdminReportVerificationScreen()
          : const _UnavailablePage(
              message: 'Data laporan belum tersedia.',
            ),
      evacuationProvider != null
          ? const AdminEvacuationScreen(showAppBar: false)
          : const _UnavailablePage(
              message: 'Data lokasi evakuasi belum tersedia.',
            ),
      AdminProfileScreen(
        adminEmail: widget.adminEmail,
        adminName: _displayName,
      ),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectedIndex != 0) {
          _onItemTapped(0);
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.lightGrey,
        appBar: AppBar(
          backgroundColor: AppTheme.white,
          foregroundColor: AppTheme.navy,
          elevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dashboard Admin',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.navy,
                ),
              ),
              Text(
                _displayName,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.mediumGrey,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Keluar',
              onPressed: _logout,
              icon: const Icon(
                Icons.logout_rounded,
                color: AppTheme.primaryRed,
              ),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppTheme.white,
            border: Border(
              top: BorderSide(
                color: AppTheme.borderGrey,
              ),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            type: BottomNavigationBarType.fixed,
            backgroundColor: AppTheme.white,
            selectedItemColor: AppTheme.primaryRed,
            unselectedItemColor: AppTheme.mediumGrey,
            selectedFontSize: 10,
            unselectedFontSize: 10,
            elevation: 0,
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard_rounded),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.fact_check_outlined),
                activeIcon: const Icon(Icons.fact_check_rounded),
                label: 'Verifikasi',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.location_on_outlined),
                activeIcon: Icon(Icons.location_on_rounded),
                label: 'Kelola Evakuasi',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                activeIcon: Icon(Icons.person_rounded),
                label: 'Profil Admin',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnavailablePage extends StatelessWidget {
  final String message;

  const _UnavailablePage({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: AppTheme.mediumGrey,
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.mediumGrey,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminHomeTab extends StatelessWidget {
  final String adminName;
  final VoidCallback onOpenEarthquake;
  final VoidCallback onOpenVerification;
  final VoidCallback onOpenEvacuation;

  const _AdminHomeTab({
    required this.adminName,
    required this.onOpenEarthquake,
    required this.onOpenVerification,
    required this.onOpenEvacuation,
  });

  @override
  Widget build(BuildContext context) {
    final earthquakeProvider =
        Provider.of<EarthquakeProvider?>(context);

    final reportProvider =
        Provider.of<ReportProvider?>(context);

    final evacuationProvider =
        Provider.of<EvacuationProvider?>(context);

    final earthquakeCount =
        earthquakeProvider?.earthquakes.length ?? 0;

    final reportCount =
        reportProvider?.reports.length ?? 0;

    final evacuationCount =
        evacuationProvider?.locations.length ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 380;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            isSmallScreen ? 12 : 16,
            16,
            isSmallScreen ? 12 : 16,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(
                  isSmallScreen ? 16 : 20,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.navy,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, $adminName!',
                            style: TextStyle(
                              color: AppTheme.white,
                              fontSize: isSmallScreen ? 18 : 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 9),
                          const Text(
                            'Kelola informasi gempa bumi dan '
                            'layanan tanggap darurat SIGAP.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(
                          alpha: 0.12,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.admin_panel_settings_outlined,
                        color: AppTheme.white,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Ringkasan Data',
                style: TextStyle(
                  color: AppTheme.navy,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: isSmallScreen ? 1.30 : 1.50,
                children: [
                  _SummaryStatCard(
                    title: 'Data Gempa',
                    count: earthquakeCount,
                    icon: Icons.waves_rounded,
                    color: AppTheme.primaryRed,
                  ),
                  _SummaryStatCard(
                    title: 'Laporan',
                    count: reportCount,
                    icon: Icons.assignment_outlined,
                    color: AppTheme.navy,
                  ),
                  _SummaryStatCard(
                    title: 'Lokasi Evakuasi',
                    count: evacuationCount,
                    icon: Icons.location_on_outlined,
                    color: AppTheme.success,
                  ),
                  const _SummaryStatCard(
                    title: 'Layanan SIGAP',
                    count: 3,
                    icon: Icons.health_and_safety_outlined,
                    color: AppTheme.warning,
                  ),
                ],
              ),

              const SizedBox(height: 22),

              const Text(
                'Menu Pengelolaan',
                style: TextStyle(
                  color: AppTheme.navy,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              _QuickMenuCard(
                icon: Icons.waves_rounded,
                title: 'Kelola Data Gempa',
                subtitle: 'Tambah, ubah, dan hapus informasi gempa.',
                color: AppTheme.primaryRed,
                onTap: onOpenEarthquake,
              ),

              const SizedBox(height: 10),

              _QuickMenuCard(
                icon: Icons.fact_check_outlined,
                title: 'Verifikasi Laporan',
                subtitle: 'Periksa laporan yang dikirim pengguna.',
                color: AppTheme.navy,
                onTap: onOpenVerification,
              ),

              const SizedBox(height: 10),

              _QuickMenuCard(
                icon: Icons.location_on_outlined,
                title: 'Kelola Evakuasi',
                subtitle: 'Atur informasi tempat evakuasi.',
                color: AppTheme.success,
                onTap: onOpenEvacuation,
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppTheme.borderGrey,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppTheme.navy,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Pastikan informasi gempa, laporan '
                        'masyarakat, dan lokasi evakuasi '
                        'selalu diperbarui.',
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: AppTheme.mediumGrey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;

  const _SummaryStatCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppTheme.borderGrey,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 19,
                ),
              ),
              const Spacer(),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    count.toString(),
                    style: const TextStyle(
                      color: AppTheme.navy,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.mediumGrey,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickMenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickMenuCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppTheme.borderGrey,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppTheme.mediumGrey,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.mediumGrey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
