import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../models/evacuation_location_model.dart';
import '../providers/evacuation_provider.dart';
import 'admin_evacuation_form_screen.dart';
import 'evacuation_detail_screen.dart';

class AdminEvacuationScreen extends StatelessWidget {
  final bool showAppBar;

  const AdminEvacuationScreen({super.key, this.showAppBar = true});

  void _openDetail(BuildContext context, EvacuationLocationModel location) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EvacuationDetailScreen(location: location),
      ),
    );
  }

  void _openForm(BuildContext context, {EvacuationLocationModel? location}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminEvacuationFormScreen(location: location),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    EvacuationLocationModel location,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Lokasi Evakuasi'),
          content: Text(
            'Apakah Anda yakin ingin menghapus "${location.name}"?',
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
              ),
              child: const Text('YA, HAPUS'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final deleted = context.read<EvacuationProvider>().deleteLocation(
      location.id,
    );

    if (deleted && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lokasi berhasil dihapus (simulasi).')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locations = context.watch<EvacuationProvider>().locations;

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
                    'Kelola Lokasi Evakuasi',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Atur informasi tempat evakuasi untuk pengguna SIGAP.',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                ],
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFCDD2)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, color: AppTheme.primaryRed),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Mode Simulasi: data lokasi hanya tersimpan dalam memori aplikasi. Pastikan lokasi dan informasi kapasitas telah diverifikasi oleh pihak berwenang sebelum digunakan sebagai informasi resmi.',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => _openForm(context),
                    icon: const Icon(Icons.add_location_alt_outlined),
                    label: const Text(
                      'TAMBAH LOKASI EVAKUASI',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryRed,
                      foregroundColor: AppTheme.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppTheme.primaryRed,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Daftar Lokasi (${locations.length})',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkGrey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (locations.isEmpty)
                  _buildEmptyState()
                else
                  ...locations.map(
                    (location) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _EvacuationAdminCard(
                        location: location,
                        onTapDetail: () => _openDetail(context, location),
                        onEdit: () => _openForm(context, location: location),
                        onDelete: () => _confirmDelete(context, location),
                      ),
                    ),
                  ),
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
        title: const Text(
          'Kelola Evakuasi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: content,
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.location_off_outlined,
            size: 52,
            color: AppTheme.primaryRed,
          ),
          SizedBox(height: 12),
          Text(
            'Belum Ada Lokasi Evakuasi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGrey,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Tekan tombol tambah lokasi untuk memasukkan data lokasi evakuasi.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _EvacuationAdminCard extends StatelessWidget {
  final EvacuationLocationModel location;
  final VoidCallback onTapDetail;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EvacuationAdminCard({
    required this.location,
    required this.onTapDetail,
    required this.onEdit,
    required this.onDelete,
  });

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
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.location_city,
                      color: AppTheme.primaryRed,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          location.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          location.address,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
              const Divider(height: 24),
              _infoRow(
                Icons.groups_outlined,
                'Kapasitas: ${location.capacity} orang',
              ),
              const SizedBox(height: 8),
              _infoRow(
                Icons.medical_services_outlined,
                'Fasilitas: ${location.facilities}',
              ),
              const SizedBox(height: 8),
              _infoRow(
                Icons.my_location,
                'Koordinat: ${location.latitude}, ${location.longitude}',
              ),
              const SizedBox(height: 8),
              Text(
                location.description,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.darkGrey,
                  height: 1.4,
                ),
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('EDIT'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.darkGrey,
                        side: const BorderSide(color: AppTheme.darkGrey),
                        minimumSize: const Size(0, 44),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('HAPUS'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryRed,
                        foregroundColor: AppTheme.white,
                        minimumSize: const Size(0, 44),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppTheme.primaryRed),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12.5, color: AppTheme.darkGrey),
          ),
        ),
      ],
    );
  }
}
