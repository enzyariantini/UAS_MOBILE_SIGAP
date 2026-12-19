import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../earthquake/providers/earthquake_provider.dart';
import '../../evacuation/providers/evacuation_provider.dart';
import '../../evacuation/screens/admin_evacuation_screen.dart';
import '../../reports/providers/report_provider.dart';
import 'admin_earthquake_screen.dart';
import 'admin_login_screen.dart';
import 'admin_profile_screen.dart';
import 'admin_report_verification_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String adminEmail;
  final String? adminName;

  const AdminDashboardScreen({
    super.key,
    this.adminEmail = AdminLoginScreen.adminEmail,
    this.adminName,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _currentIndex = 0;

  final List<String> _titles = const [
    'Dashboard Admin',
    'Verifikasi Laporan',
    'Kelola Evakuasi',
    'Profil Admin',
  ];

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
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
    final hasReportProvider = _hasProvider<ReportProvider>(context);
    final hasEvacuationProvider = _hasProvider<EvacuationProvider>(context);
    final earthquakeCount = _readEarthquakeCount(context);
    final reportStats = _readReportStats(context);
    final evacuationCount = _readEvacuationCount(context);

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex != 0) {
          _selectTab(0);
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.lightGrey,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            _titles[_currentIndex],
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              tooltip: 'Keluar Admin',
              icon: const Icon(Icons.logout),
              onPressed: () => AdminProfileScreen.showLogoutDialog(context),
            ),
          ],
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: [
            _AdminHomeTab(
              earthquakeCount: earthquakeCount,
              waitingReportCount: reportStats.waiting,
              totalReportCount: reportStats.total,
              evacuationCount: evacuationCount,
              onSelectTab: _selectTab,
            ),
            hasReportProvider
                ? const AdminReportVerificationScreen()
                : const _MissingProviderFallback(
                    message: 'Fitur verifikasi laporan belum tersedia.',
                  ),
            hasEvacuationProvider
                ? const AdminEvacuationScreen(showAppBar: false)
                : const _MissingProviderFallback(
                    message: 'Fitur manajemen lokasi evakuasi belum tersedia.',
                  ),
            AdminProfileScreen(
              adminEmail: widget.adminEmail,
              adminName: widget.adminName,
              showAppBar: false,
            ),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _selectTab,
          selectedItemColor: AppTheme.primaryRed,
          unselectedItemColor: Colors.grey.shade600,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 11.5),
          backgroundColor: AppTheme.white,
          elevation: 8,
          type: BottomNavigationBarType.fixed,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.public_outlined),
              activeIcon: Icon(Icons.public),
              label: 'Kelola Gempa',
            ),
            BottomNavigationBarItem(
              icon: _VerificationBadgeIcon(
                icon: Icons.fact_check_outlined,
                count: reportStats.waiting,
              ),
              activeIcon: _VerificationBadgeIcon(
                icon: Icons.fact_check,
                count: reportStats.waiting,
              ),
              label: 'Verifikasi',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.location_on_outlined),
              activeIcon: Icon(Icons.location_on),
              label: 'Kelola Evakuasi',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.admin_panel_settings_outlined),
              activeIcon: Icon(Icons.admin_panel_settings),
              label: 'Profil Admin',
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminHomeTab extends StatelessWidget {
  final int earthquakeCount;
  final int waitingReportCount;
  final int totalReportCount;
  final int evacuationCount;
  final ValueChanged<int> onSelectTab;

  const _AdminHomeTab({
    required this.earthquakeCount,
    required this.waitingReportCount,
    required this.totalReportCount,
    required this.evacuationCount,
    required this.onSelectTab,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppTheme.white,
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryStatCard(
                          icon: Icons.public,
                          label: 'Data Gempa',
                          value: '$earthquakeCount',
                          accentColor: AppTheme.primaryRed,
                          onTap: () => onSelectTab(0),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryStatCard(
                          icon: Icons.fact_check_outlined,
                          label: 'Menunggu',
                          value: '$waitingReportCount',
                          sublabel: '/$totalReportCount',
                          accentColor: Colors.orange.shade800,
                          onTap: () => onSelectTab(1),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryStatCard(
                          icon: Icons.location_on_outlined,
                          label: 'Evakuasi',
                          value: '$evacuationCount',
                          accentColor: Colors.blueGrey.shade700,
                          onTap: () => onSelectTab(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _QuickMenuChip(
                          icon: Icons.fact_check_outlined,
                          label: 'Verifikasi Laporan',
                          onTap: () => onSelectTab(1),
                        ),
                        const SizedBox(width: 8),
                        _QuickMenuChip(
                          icon: Icons.location_on_outlined,
                          label: 'Lokasi Evakuasi',
                          onTap: () => onSelectTab(2),
                        ),
                        const SizedBox(width: 8),
                        _QuickMenuChip(
                          icon: Icons.admin_panel_settings_outlined,
                          label: 'Lihat Profil',
                          onTap: () => onSelectTab(3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Expanded(child: AdminEarthquakeScreen(showAppBar: false)),
      ],
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? sublabel;
  final Color accentColor;
  final VoidCallback onTap;

  const _SummaryStatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.sublabel,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.lightGrey,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: accentColor),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGrey,
                    ),
                  ),
                  if (sublabel != null) ...[
                    const SizedBox(width: 2),
                    Text(
                      sublabel!,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickMenuChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickMenuChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFEBEE),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFFCDD2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: AppTheme.primaryRed),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryRed,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerificationBadgeIcon extends StatelessWidget {
  final IconData icon;
  final int count;

  const _VerificationBadgeIcon({required this.icon, required this.count});

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return Icon(icon);
    }

    return Badge(
      label: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
      ),
      backgroundColor: AppTheme.accentRed,
      child: Icon(icon),
    );
  }
}

class _MissingProviderFallback extends StatelessWidget {
  final String message;

  const _MissingProviderFallback({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.info_outline, size: 48, color: Colors.grey.shade500),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: AppTheme.darkGrey),
            ),
          ],
        ),
      ),
    );
  }
}
