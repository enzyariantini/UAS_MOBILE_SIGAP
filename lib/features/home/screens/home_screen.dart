import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../earthquake/providers/earthquake_notification_provider.dart';
import '../../earthquake/screens/earthquake_list_screen.dart';
import '../../earthquake/screens/notification_settings_screen.dart';
import '../../evacuation/screens/evacuation_list_screen.dart';
import '../../guide/screens/earthquake_guide_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../reports/screens/report_form_screen.dart';
import '../../reports/screens/report_history_screen.dart';
import '../../sos/screens/sos_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  EarthquakeNotificationProvider? _notificationProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _initNotifications();
    });
  }

  void _initNotifications() {
    try {
      final provider = context.read<EarthquakeNotificationProvider>();
      _notificationProvider = provider;
      provider.initialize(
        requestPermissionIfNeeded: true,
        checkOnStart: true,
      );
      provider.startForegroundPolling();
    } on ProviderNotFoundException {
      _notificationProvider = null;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final provider = _notificationProvider;
    if (provider == null) return;
    if (state == AppLifecycleState.resumed) {
      provider.refreshPermissionStatus();
      if (provider.isEnabled) {
        provider.checkForNewEarthquakes();
      }
      provider.startForegroundPolling();
    } else if (state == AppLifecycleState.paused) {
      provider.stopForegroundPolling();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notificationProvider?.stopForegroundPolling();
    super.dispose();
  }

  void _openNotificationSettings() {
    if (_notificationProvider == null) {
      try {
        _notificationProvider = context.read<EarthquakeNotificationProvider>();
      } on ProviderNotFoundException {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pengaturan notifikasi belum tersedia.'),
          ),
        );
        return;
      }
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotificationSettingsScreen(),
      ),
    );
  }

  void _onTabTapped(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: _currentIndex == 0
          ? AppBar(
              title: const Text(
                'SIGAP',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              actions: [
                IconButton(
                  tooltip: 'Pengaturan Notifikasi',
                  onPressed: _openNotificationSettings,
                  icon: const Icon(Icons.notifications_outlined),
                ),
                const SizedBox(width: 8),
              ],
            )
          : null,
      body: _currentIndex == 0 ? _buildDashboardBody() : const ProfileScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        selectedItemColor: AppTheme.primaryRed,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Halo, Pengguna!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGrey,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tetap waspada dan selalu siap menghadapi gempa bumi.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),

          // Informasi gempa
          Material(
            color: AppTheme.primaryRed,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EarthquakeListScreen(),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(
                          Icons.public,
                          color: Colors.white,
                          size: 35,
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white70,
                          size: 18,
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      'INFORMASI GEMPA',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Pantau Informasi Gempa Terkini',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Dapatkan informasi dan peringatan gempa bumi.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Layanan Utama',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGrey,
            ),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _menuCard(
                  icon: Icons.sos,
                  title: 'SOS Darurat',
                  subtitle: 'Bantuan darurat',
                  color: AppTheme.primaryRed,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SosScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _menuCard(
                  icon: Icons.menu_book_outlined,
                  title: 'Panduan',
                  subtitle: 'Panduan gempa',
                  color: Colors.blueGrey,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EarthquakeGuideScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _menuCard(
                  icon: Icons.location_on_outlined,
                  title: 'Evakuasi',
                  subtitle: 'Titik evakuasi',
                  color: Colors.deepOrange,
                  onTap: () {
                    debugPrint('MENU EVAKUASI DIKLIK');

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Menu Evakuasi berhasil diklik'),
                      ),
                    );

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EvacuationListScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _menuCard(
                  icon: Icons.report_outlined,
                  title: 'Laporan',
                  subtitle: 'Kirim laporan',
                  color: Colors.blueGrey,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ReportFormScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: _menuCard(
              icon: Icons.history,
              title: 'Riwayat Laporan',
              subtitle: 'Lihat laporan saya',
              color: AppTheme.accentRed,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ReportHistoryScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Tips Keselamatan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGrey,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.health_and_safety,
                  color: AppTheme.primaryRed,
                  size: 30,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Saat terjadi gempa, lindungi kepala, berlindung di bawah meja yang kokoh, dan jauhi kaca.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.darkGrey,
                      height: 1.5,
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

  Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}