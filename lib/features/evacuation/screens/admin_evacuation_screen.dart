import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../models/evacuation_location_model.dart';
import '../providers/evacuation_provider.dart';
import 'admin_evacuation_form_screen.dart';
import 'evacuation_detail_screen.dart';

class AdminEvacuationScreen extends StatelessWidget {
  final bool showAppBar;

  const AdminEvacuationScreen({
    super.key,
    this.showAppBar = true,
  });

  void _openDetail(BuildContext context, EvacuationLocationModel location) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EvacuationDetailScreen(location: location),
      ),
    );
  }

  void _openForm(
    BuildContext context, {
    EvacuationLocationModel? location,
  }) {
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
          backgroundColor: AppTheme.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.delete_outline,
                color: AppTheme.primaryRed,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Hapus Lokasi Evakuasi',
                  style: TextStyle(
                    color: AppTheme.navy,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin menghapus "${location.name}"?',
            style: const TextStyle(
              color: AppTheme.darkGrey,
              fontSize: 13,
              height: 1.5,
            ),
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
                elevation: 0,
              ),
              child: const Text('YA, HAPUS'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final deleted = context
            .read<EvacuationProvider?>()
            ?.deleteLocation(location.id) ??
        false;

    if (deleted && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lokasi berhasil dihapus (simulasi).'),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildHeader(int totalLocations) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.location_city_outlined,
              color: AppTheme.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lokasi Evakuasi',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$totalLocations Lokasi Terdaftar',
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.shield_outlined,
            color: AppTheme.warning,
            size: 27,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppTheme.secondaryNavy,
            size: 21,
          ),
          SizedBox(width: 11),
          Expanded(
            child: Text(
              'Mode Simulasi: data lokasi hanya tersimpan dalam memori aplikasi. Pastikan lokasi dan informasi kapasitas telah diverifikasi oleh pihak berwenang sebelum digunakan sebagai informasi resmi.',
              style: TextStyle(
                fontSize: 11,
                height: 1.5,
                color: AppTheme.darkGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return SizedBox(
      height: 49,
      child: ElevatedButton.icon(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_location_alt_outlined, size: 20),
        label: const Text(
          'TAMBAH LOKASI EVAKUASI',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryRed,
          foregroundColor: AppTheme.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.location_off_outlined,
            size: 48,
            color: AppTheme.mediumGrey,
          ),
          SizedBox(height: 14),
          Text(
            'Belum Ada Lokasi Evakuasi',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.navy,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'Tekan tombol tambah lokasi untuk memasukkan data lokasi evakuasi.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.mediumGrey,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final evacuationProvider = context.watch<EvacuationProvider?>();
    final locations = evacuationProvider?.locations ?? [];

    final content = SafeArea(
      child: Container(
        color: AppTheme.lightGrey,
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!showAppBar) ...[
                    const Text(
                      'Kelola Lokasi Evakuasi',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Atur informasi tempat evakuasi untuk pengguna SIGAP.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.mediumGrey,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _buildHeader(locations.length),
                  const SizedBox(height: 13),
                  _buildInfoCard(),
                  const SizedBox(height: 15),
                  _buildAddButton(context),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Daftar Lokasi (${locations.length})',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.navy,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.navy.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${locations.length} lokasi',
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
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
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _EvacuationAdminCard(
                          location: location,
                          onTapDetail: () => _openDetail(context, location),
                          onEdit: () => _openForm(
                            context,
                            location: location,
                          ),
                          onDelete: () => _confirmDelete(
                            context,
                            location,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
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
        backgroundColor: AppTheme.navy,
        foregroundColor: AppTheme.white,
        elevation: 0,
        title: const Text(
          'Kelola Evakuasi',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
      ),
      body: content,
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

  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 17,
          color: AppTheme.secondaryNavy,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.darkGrey,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTapDetail,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: AppTheme.borderGrey),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.location_city_outlined,
                      color: AppTheme.primaryRed,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          location.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.navy,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          location.address,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.mediumGrey,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.mediumGrey,
                    size: 22,
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 13),
                child: Divider(
                  height: 1,
                  color: AppTheme.borderGrey,
                ),
              ),
              _infoRow(
                Icons.groups_outlined,
                'Kapasitas: ${location.capacity} orang',
              ),
              const SizedBox(height: 9),
              _infoRow(
                Icons.medical_services_outlined,
                'Fasilitas: ${location.facilities}',
              ),
              const SizedBox(height: 9),
              _infoRow(
                Icons.my_location_outlined,
                'Koordinat: ${location.latitude}, ${location.longitude}',
              ),
              const SizedBox(height: 11),
              Text(
                location.description,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.darkGrey,
                  height: 1.5,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 13),
                child: Divider(
                  height: 1,
                  color: AppTheme.borderGrey,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 16,
                      ),
                      label: const Text(
                        'EDIT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.navy,
                        side: const BorderSide(
                          color: AppTheme.borderGrey,
                        ),
                        minimumSize: const Size(0, 42),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 16,
                      ),
                      label: const Text(
                        'HAPUS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryRed,
                        foregroundColor: AppTheme.white,
                        elevation: 0,
                        minimumSize: const Size(0, 42),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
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
}