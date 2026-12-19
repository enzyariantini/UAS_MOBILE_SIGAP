import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../earthquake/models/earthquake_model.dart';
import '../../earthquake/providers/earthquake_notification_provider.dart';
import '../../earthquake/providers/earthquake_provider.dart';
import '../../earthquake/screens/earthquake_detail_screen.dart';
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

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  EarthquakeNotificationProvider? _notificationProvider;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _initNotifications();
      _loadLatestEarthquake();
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

  void _loadLatestEarthquake() {
    try {
      context.read<EarthquakeProvider>().loadLatestBmkgEarthquake();
    } on ProviderNotFoundException {
      debugPrint('EarthquakeProvider belum tersedia.');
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
        _notificationProvider =
            context.read<EarthquakeNotificationProvider>();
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
              titleSpacing: 20,
              title: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.shield_outlined,
                      color: AppTheme.primaryRed,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 11),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SIGAP',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        'Siaga Gempa Bumi',
                        style: TextStyle(
                          color: AppTheme.mediumGrey,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Pengaturan Notifikasi',
                  onPressed: _openNotificationSettings,
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            )
          : null,

      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildDashboardBody(),
          const EarthquakeListScreen(),
          const EvacuationListScreen(),
          const ProfileScreen(),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabTapped,
        backgroundColor: AppTheme.white,
        indicatorColor: AppTheme.primaryRed.withValues(alpha: 0.10),
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(
              Icons.home_rounded,
              color: AppTheme.primaryRed,
            ),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.public_outlined),
            selectedIcon: Icon(
              Icons.public_rounded,
              color: AppTheme.primaryRed,
            ),
            label: 'Informasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(
              Icons.location_on_rounded,
              color: AppTheme.primaryRed,
            ),
            label: 'Evakuasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(
              Icons.person_rounded,
              color: AppTheme.primaryRed,
            ),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardBody() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGreeting(),

          const SizedBox(height: 24),

          _buildEarthquakeBanner(),

          const SizedBox(height: 27),

          _buildSectionHeader(
            title: 'Layanan Utama',
            subtitle: 'Akses layanan kesiapsiagaan gempa bumi',
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: _menuCard(
                  icon: Icons.emergency_outlined,
                  title: 'SOS Darurat',
                  subtitle: 'Hubungi bantuan',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SosScreen(),
                      ),
                    );
                  },
                  isEmergency: true,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: _menuCard(
                  icon: Icons.menu_book_outlined,
                  title: 'Panduan',
                  subtitle: 'Tips keselamatan',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const EarthquakeGuideScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              Expanded(
                child: _menuCard(
                  icon: Icons.location_on_outlined,
                  title: 'Evakuasi',
                  subtitle: 'Lokasi aman',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const EvacuationListScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: _menuCard(
                  icon: Icons.campaign_outlined,
                  title: 'Laporan',
                  subtitle: 'Laporkan kondisi',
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

          const SizedBox(height: 13),

          _buildHistoryCard(),

          const SizedBox(height: 27),

          _buildSectionHeader(
            title: 'Tips Keselamatan',
            subtitle: 'Langkah penting saat terjadi gempa',
          ),

          const SizedBox(height: 15),

          _buildSafetyTip(),

          const SizedBox(height: 15),

          _buildSafetyReminder(),
        ],
      ),
    );
  }

  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Halo, Pengguna!',
          style: TextStyle(
            color: AppTheme.navy,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Tetap waspada dan selalu siap menghadapi gempa bumi.',
          style: TextStyle(
            color: AppTheme.mediumGrey,
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildEarthquakeBanner() {
    return Consumer<EarthquakeProvider>(
      builder: (context, provider, child) {
        final earthquake = provider.latestBmkgEarthquake;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppTheme.borderGrey),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.public_rounded,
                      color: AppTheme.primaryRed,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Informasi Gempa Terbaru',
                          style: TextStyle(
                            color: AppTheme.navy,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Sumber data: BMKG',
                          style: TextStyle(
                            color: AppTheme.mediumGrey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Muat ulang',
                    onPressed: provider.isLoadingLatestBmkg
                        ? null
                        : _loadLatestEarthquake,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: AppTheme.navy,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              if (provider.isLoadingLatestBmkg && earthquake == null)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryRed,
                    ),
                  ),
                )
              else if (earthquake != null)
                _buildLatestEarthquakeContent(earthquake)
              else
                _buildEarthquakeUnavailable(provider),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EarthquakeListScreen(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.navy,
                    side: const BorderSide(color: AppTheme.borderGrey),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Lihat Informasi Gempa'),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 17),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLatestEarthquakeContent(EarthquakeModel earthquake) {
    return Material(
      color: AppTheme.lightGrey,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EarthquakeDetailScreen(
                earthquakeId: earthquake.id,
                earthquake: earthquake,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.navy,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'MAG',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          earthquake.formattedMagnitude,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          earthquake.displayLocation,
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          earthquake.displayRegion,
                          style: const TextStyle(
                            color: AppTheme.mediumGrey,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          earthquake.dateTime,
                          style: const TextStyle(
                            color: AppTheme.mediumGrey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),
              const Divider(height: 1),
              const SizedBox(height: 13),

              Row(
                children: [
                  Expanded(
                    child: _earthquakeInfoItem(
                      Icons.arrow_downward_rounded,
                      'Kedalaman',
                      earthquake.formattedDepth,
                    ),
                  ),
                  Expanded(
                    child: _earthquakeInfoItem(
                      Icons.waves_rounded,
                      'Potensi Tsunami',
                      earthquake.displayTsunamiPotential,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(
                    Icons.verified_outlined,
                    color: AppTheme.success,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      earthquake.source,
                      style: const TextStyle(
                        color: AppTheme.mediumGrey,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppTheme.mediumGrey,
                    size: 13,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _earthquakeInfoItem(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: AppTheme.mediumGrey,
          size: 17,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppTheme.mediumGrey,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEarthquakeUnavailable(EarthquakeProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 20,
      ),
      decoration: BoxDecoration(
        color: AppTheme.lightGrey,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: AppTheme.mediumGrey,
            size: 32,
          ),
          const SizedBox(height: 9),
          const Text(
            'Informasi gempa belum tersedia',
            style: TextStyle(
              color: AppTheme.navy,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            provider.latestBmkgErrorMessage ??
                'Silakan periksa kembali koneksi internet Anda.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.mediumGrey,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.navy,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppTheme.mediumGrey,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isEmergency = false,
  }) {
    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 132),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isEmergency
                  ? AppTheme.primaryRed.withValues(alpha: 0.25)
                  : AppTheme.borderGrey,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: isEmergency
                      ? AppTheme.primaryRed.withValues(alpha: 0.10)
                      : AppTheme.lightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isEmergency
                      ? AppTheme.primaryRed
                      : AppTheme.navy,
                  size: 24,
                ),
              ),

              const SizedBox(height: 14),

              Text(
                title,
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                subtitle,
                style: const TextStyle(
                  color: AppTheme.mediumGrey,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard() {
    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ReportHistoryScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderGrey),
          ),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: AppTheme.lightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.history_rounded,
                  color: AppTheme.navy,
                  size: 25,
                ),
              ),

              const SizedBox(width: 13),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Riwayat Laporan',
                      style: TextStyle(
                        color: AppTheme.navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Lihat laporan yang telah dikirim',
                      style: TextStyle(
                        color: AppTheme.mediumGrey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppTheme.mediumGrey,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSafetyTip() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: AppTheme.primaryRed.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.health_and_safety_outlined,
              color: AppTheme.primaryRed,
              size: 25,
            ),
          ),

          const SizedBox(width: 13),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lindungi Diri Saat Gempa',
                  style: TextStyle(
                    color: AppTheme.navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Lindungi kepala, berlindung di bawah meja yang kokoh, dan jauhi kaca atau benda yang mudah jatuh.',
                  style: TextStyle(
                    color: AppTheme.mediumGrey,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyReminder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: Colors.white,
            size: 22,
          ),
          SizedBox(width: 11),
          Expanded(
            child: Text(
              'Tetap tenang. Setelah guncangan berhenti, keluar menuju tempat terbuka dengan tertib dan ikuti arahan petugas.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}