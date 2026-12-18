import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/screens/login_screen.dart';
import '../../earthquake/models/earthquake_model.dart';
import '../../earthquake/providers/earthquake_provider.dart';
import '../../earthquake/screens/earthquake_detail_screen.dart';
import 'admin_earthquake_form_screen.dart';

class AdminEarthquakeScreen extends StatelessWidget {
  final bool showAppBar;

  const AdminEarthquakeScreen({
    super.key,
    this.showAppBar = true,
  });

  void _openAddForm(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminEarthquakeFormScreen(),
      ),
    );
  }

  void _openEditForm(BuildContext context, EarthquakeModel earthquake) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminEarthquakeFormScreen(earthquake: earthquake),
      ),
    );
  }

  void _openDetail(BuildContext context, EarthquakeModel earthquake) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EarthquakeDetailScreen(earthquake: earthquake),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    EarthquakeModel earthquake,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Informasi Gempa'),
          content: Text(
            'Apakah Anda yakin ingin menghapus data gempa di "${earthquake.location}" (M ${earthquake.magnitude})?',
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
              child: const Text('YA, HAPUS'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final deleted =
        context.read<EarthquakeProvider>().deleteEarthquake(earthquake.id);
    if (deleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informasi gempa berhasil dihapus (simulasi).'),
        ),
      );
    }
  }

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
    final earthquakes = context.watch<EarthquakeProvider>().earthquakes;

    final content = SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!showAppBar) ...[
                  const Text(
                    'Halo, Admin SIGAP!',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Kelola data informasi gempa bumi pada panel admin.',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                ],
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFCDD2)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.admin_panel_settings_outlined,
                        color: AppTheme.primaryRed,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Mode Admin (Simulasi): perubahan data langsung memperbarui daftar Informasi Gempa di aplikasi, belum terhubung ke BMKG atau database online.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.darkGrey,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => _openAddForm(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryRed,
                      foregroundColor: AppTheme.white,
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      '+ Tambah Informasi Gempa',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (earthquakes.isEmpty)
                  _buildEmptyState()
                else
                  ...List.generate(earthquakes.length, (index) {
                    final item = earthquakes[index];
                    final isLast = index == earthquakes.length - 1;
                    return Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                      child: _AdminEarthquakeCard(
                        earthquake: item,
                        onTapDetail: () => _openDetail(context, item),
                        onEdit: () => _openEditForm(context, item),
                        onDelete: () => _confirmDelete(context, item),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );

    if (!showAppBar) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Kelola Informasi Gempa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Keluar Admin',
            icon: const Icon(Icons.logout),
            onPressed: () => _logoutAdmin(context),
          ),
        ],
      ),
      body: content,
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.public_off_outlined,
            size: 52,
            color: AppTheme.primaryRed,
          ),
          SizedBox(height: 14),
          Text(
            'Belum Ada Data Informasi Gempa',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGrey,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Tekan tombol "+ Tambah Informasi Gempa" di atas untuk menambahkan data informasi gempa simulasi.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminEarthquakeCard extends StatelessWidget {
  final EarthquakeModel earthquake;
  final VoidCallback onTapDetail;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AdminEarthquakeCard({
    required this.earthquake,
    required this.onTapDetail,
    required this.onEdit,
    required this.onDelete,
  });

  Widget _buildEditButton() {
    return OutlinedButton.icon(
      onPressed: onEdit,
      icon: const Icon(Icons.edit, size: 18),
      label: const Text(
        'EDIT',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.darkGrey,
        side: const BorderSide(color: AppTheme.darkGrey),
        minimumSize: const Size(0, 44),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return ElevatedButton.icon(
      onPressed: onDelete,
      icon: const Icon(Icons.delete, size: 18),
      label: const Text(
        'HAPUS',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryRed,
        foregroundColor: AppTheme.white,
        minimumSize: const Size(0, 44),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTapDetail,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'M ${earthquake.magnitude}',
                      style: const TextStyle(
                        color: AppTheme.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          earthquake.location,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          earthquake.region,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${earthquake.dateTime} • Kedalaman ${earthquake.depth} km',
                style: const TextStyle(fontSize: 12.5, color: Colors.grey),
              ),
              const SizedBox(height: 4),
              Text(
                'Sumber: ${earthquake.source}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryRed,
                ),
              ),
              const Divider(height: 22),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 280) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildEditButton(),
                        const SizedBox(height: 8),
                        _buildDeleteButton(),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: _buildEditButton()),
                      const SizedBox(width: 10),
                      Expanded(child: _buildDeleteButton()),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
