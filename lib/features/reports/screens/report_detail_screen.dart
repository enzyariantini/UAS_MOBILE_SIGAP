
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({
    super.key,
    this.reporterName = 'Budi Santoso',
    this.location = 'Kec. Coblong, Kota Bandung',
    this.dateTime = '18/12/2026, 09:15',
    this.condition = 'Kerusakan ringan',
    this.description =
        'Getaran terasa cukup kuat selama beberapa detik. Terdapat retakan halus pada dinding ruang tamu dan beberapa barang terjatuh dari rak.',
    this.status = 'Menunggu Verifikasi',
  });

  final String reporterName;
  final String location;
  final String dateTime;
  final String condition;
  final String description;
  final String status;

  _DetailStatusStyle _getStatusStyle(String value) {
    switch (value) {
      case 'Menunggu Verifikasi':
        return const _DetailStatusStyle(
          backgroundColor: Color(0xFFFFF4E5),
          foregroundColor: Color(0xFFB76E00),
          icon: Icons.hourglass_top_rounded,
        );

      case 'Diproses':
        return const _DetailStatusStyle(
          backgroundColor: Color(0xFFEAF1FA),
          foregroundColor: Color(0xFF315D91),
          icon: Icons.sync_rounded,
        );

      case 'Selesai':
        return const _DetailStatusStyle(
          backgroundColor: Color(0xFFE8F5EE),
          foregroundColor: Color(0xFF25845A),
          icon: Icons.check_circle_outline_rounded,
        );

      default:
        return const _DetailStatusStyle(
          backgroundColor: Color(0xFFFFEBEE),
          foregroundColor: AppTheme.primaryRed,
          icon: Icons.info_outline_rounded,
        );
    }
  }

  Widget _buildStatusBadge(_DetailStatusStyle style) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            style.icon,
            size: 15,
            color: style.foregroundColor,
          ),
          const SizedBox(width: 7),
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: style.foregroundColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppTheme.primaryRed.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: AppTheme.primaryRed,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.navy,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color iconColor = AppTheme.mediumGrey,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.lightGrey,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: iconColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.mediumGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkGrey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.borderGrey,
        ),
      ),
      child: child,
    );
  }

  Widget _buildStatusCard(_DetailStatusStyle style) {
    return _buildCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppTheme.navy.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.assignment_turned_in_outlined,
              color: AppTheme.navy,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Status Penanganan',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.mediumGrey,
                  ),
                ),
                const SizedBox(height: 7),
                _buildStatusBadge(style),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportInformation(_DetailStatusStyle style) {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            icon: Icons.receipt_long_outlined,
            title: 'Informasi Laporan',
          ),

          const SizedBox(height: 20),

          _buildInfoRow(
            icon: Icons.person_outline_rounded,
            label: 'Nama Pelapor',
            value: reporterName,
            iconColor: AppTheme.navy,
          ),

          const SizedBox(height: 17),

          _buildInfoRow(
            icon: Icons.location_on_outlined,
            label: 'Lokasi Kejadian',
            value: location,
            iconColor: AppTheme.primaryRed,
          ),

          const SizedBox(height: 17),

          _buildInfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Tanggal dan Waktu Kejadian',
            value: dateTime,
            iconColor: AppTheme.navy,
          ),

          const SizedBox(height: 17),

          _buildInfoRow(
            icon: Icons.warning_amber_rounded,
            label: 'Kondisi Kerusakan',
            value: condition,
            iconColor: AppTheme.warning,
          ),

          const SizedBox(height: 17),

          _buildInfoRow(
            icon: style.icon,
            label: 'Status Laporan',
            value: status,
            iconColor: style.foregroundColor,
          ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard() {
    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(
            icon: Icons.description_outlined,
            title: 'Deskripsi Laporan',
          ),

          const SizedBox(height: 17),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.lightGrey,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              description,
              style: const TextStyle(
                fontSize: 13,
                height: 1.7,
                color: AppTheme.darkGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusStyle = _getStatusStyle(status);

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.navy,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Detail Laporan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.navy,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 600,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusCard(statusStyle),

                  const SizedBox(height: 15),

                  _buildReportInformation(statusStyle),

                  const SizedBox(height: 15),

                  _buildDescriptionCard(),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        size: 19,
                      ),
                      label: const Text(
                        'Kembali ke Riwayat Laporan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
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
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailStatusStyle {
  const _DetailStatusStyle({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.icon,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final IconData icon;
}
