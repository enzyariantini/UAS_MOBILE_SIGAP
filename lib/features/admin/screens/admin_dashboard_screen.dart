import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/screens/login_screen.dart';
import '../../earthquake/providers/earthquake_provider.dart';
import '../../evacuation/screens/admin_evacuation_screen.dart';
import 'admin_earthquake_screen.dart';
import 'admin_report_verification_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _currentIndex = 0;

  final List<String> _titles = [
    'Dashboard Admin',
    'Verifikasi Laporan',
    'Kelola Evakuasi',
    'Profil Admin',
  ];

  void _logoutAdmin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            onPressed: _logoutAdmin,
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          AdminEarthquakeScreen(showAppBar: false),
          AdminReportVerificationScreen(),
          AdminEvacuationScreen(showAppBar: false),
          _AdminProfileBody(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: AppTheme.primaryRed,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.public),
            label: 'Kelola Gempa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fact_check_outlined),
            label: 'Verifikasi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on_outlined),
            label: 'Kelola Evakuasi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.admin_panel_settings_outlined),
            label: 'Profil Admin',
          ),
        ],
      ),
    );
  }
}

class _AdminProfileBody extends StatelessWidget {
  const _AdminProfileBody();

  void _logoutAdmin(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalEarthquakes =
        context.watch<EarthquakeProvider>().earthquakes.length;

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                const SizedBox(height: 12),
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Color(0xFFFFCDD2),
                  child: Icon(
                    Icons.admin_panel_settings,
                    size: 56,
                    color: AppTheme.primaryRed,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Admin SIGAP',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'admin@sigap.id',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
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
                        icon: Icons.public,
                        title: 'Total Data Informasi Gempa',
                        subtitle: '$totalEarthquakes data simulasi aktif',
                      ),
                      _adminInfoTile(
                        icon: Icons.storage_outlined,
                        title: 'Status Penyimpanan',
                        subtitle: 'Mode Simulasi (memori lokal)',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () => _logoutAdmin(context),
                    icon: const Icon(Icons.logout),
                    label: const Text(
                      'KELUAR ADMIN',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryRed,
                      side: const BorderSide(
                        color: AppTheme.primaryRed,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _adminInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppTheme.primaryRed),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
    );
  }
}
