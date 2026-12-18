
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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

            // Foto profil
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

            // Informasi akun
            _profileSection(
              title: 'Informasi Akun',
              children: [
                _profileItem(
                  icon: Icons.person_outline,
                  title: 'Nama Lengkap',
                  subtitle: 'Pengguna SIGAP',
                  onTap: () {},
                ),
                _profileItem(
                  icon: Icons.email_outlined,
                  title: 'Email',
                  subtitle: 'pengguna@email.com',
                  onTap: () {},
                ),
                _profileItem(
                  icon: Icons.phone_outlined,
                  title: 'Nomor Telepon',
                  subtitle: 'Belum ditambahkan',
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Pengaturan
            _profileSection(
              title: 'Pengaturan',
              children: [
                _profileItem(
                  icon: Icons.notifications_outlined,
                  title: 'Notifikasi',
                  subtitle: 'Pengaturan pemberitahuan',
                  onTap: () {},
                ),
                _profileItem(
                  icon: Icons.lock_outline,
                  title: 'Keamanan Akun',
                  subtitle: 'Pengaturan keamanan',
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 25),

            // Tombol keluar
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Fitur keluar belum diaktifkan.'),
                    ),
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
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppTheme.primaryRed),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
