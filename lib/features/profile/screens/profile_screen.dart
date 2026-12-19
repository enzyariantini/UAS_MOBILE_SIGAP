
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/screens/login_screen.dart';
import '../../earthquake/providers/earthquake_notification_provider.dart';
import '../../earthquake/screens/notification_settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _notificationSubtitle(BuildContext context) {
    try {
      final provider = context.watch<EarthquakeNotificationProvider>();
      return provider.isEnabled
          ? 'Peringatan gempa aktif'
          : 'Peringatan gempa nonaktif';
    } on ProviderNotFoundException {
      return 'Pengaturan pemberitahuan';
    }
  }

  void _openNotificationSettings(BuildContext context) {
    try {
      context.read<EarthquakeNotificationProvider>();
    } on ProviderNotFoundException {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengaturan notifikasi belum tersedia.'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationSettingsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 15),
            const CircleAvatar(
              radius: 55,
              backgroundColor: Color(0xFFFFCDD2),
              child: Icon(
                Icons.person,
                size: 65,
                color: AppTheme.primaryRed,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Pengguna SIGAP',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'pengguna@email.com',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),

            _profileSection(
              title: 'Informasi Akun',
              children: [
                _profileItem(
                  icon: Icons.person_outline,
                  title: 'Nama Lengkap',
                  subtitle: 'Pengguna SIGAP',
                ),
                _profileItem(
                  icon: Icons.email_outlined,
                  title: 'Email',
                  subtitle: 'pengguna@email.com',
                ),
                _profileItem(
                  icon: Icons.phone_outlined,
                  title: 'Nomor Telepon',
                  subtitle: 'Belum ditambahkan',
                ),
              ],
            ),
            const SizedBox(height: 18),

            _profileSection(
              title: 'Pengaturan',
              children: [
                _profileItem(
                  icon: Icons.notifications_outlined,
                  title: 'Notifikasi',
                  subtitle: _notificationSubtitle(context),
                  onTap: () => _openNotificationSettings(context),
                ),
                _profileItem(
                  icon: Icons.lock_outline,
                  title: 'Keamanan Akun',
                  subtitle: 'Pengaturan keamanan',
                ),
              ],
            ),
            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout),
                label: const Text(
                  'KELUAR',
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
    );
  }

  Widget _profileSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGrey,
            ),
          ),
          const Divider(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _profileItem({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          icon,
          color: AppTheme.primaryRed,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap ?? () {},
      ),
    );
  }
}
