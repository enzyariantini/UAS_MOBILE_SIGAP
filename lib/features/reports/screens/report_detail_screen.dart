import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ReportDetailScreen extends StatelessWidget {
  // Parameter memiliki nilai contoh sementara (dummy) agar halaman tetap dapat
  // ditampilkan langsung sebelum dihubungkan dengan Riwayat Laporan.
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
          backgroundColor: Color(0xFFFFF3E0),
          foregroundColor: Color(0xFFE65100),
          icon: Icons.hourglass_top_outlined,
        );
      case 'Diproses':
        return const _DetailStatusStyle(
          backgroundColor: Color(0xFFE3F2FD),
          foregroundColor: Color(0xFF1565C0),
          icon: Icons.sync_outlined,
        );
      case 'Selesai':
        return const _DetailStatusStyle(
          backgroundColor: Color(0xFFE8F5E9),
          foregroundColor: Color(0xFF2E7D32),
          icon: Icons.check_circle_outline,
        );
      default:
        return const _DetailStatusStyle(
          backgroundColor: Color(0xFFFFEBEE),
          foregroundColor: AppTheme.primaryRed,
          icon: Icons.info_outline,
        );
    }
  }

  Widget _buildStatusBadge(_DetailStatusStyle style) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 16, color: style.foregroundColor),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: style.foregroundColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color iconColor = AppTheme.primaryRed,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: AppTheme.lightGrey,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkGrey,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusStyle = _getStatusStyle(status);

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text(
          'Detail Laporan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFEBEE),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.assignment_outlined,
                            color: AppTheme.primaryRed,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Status Laporan',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 6),
                              _buildStatusBadge(statusStyle),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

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
                          'Informasi Laporan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                        const Divider(height: 24),
                        _buildInfoRow(
                          icon: Icons.person_outline,
                          label: 'Nama Pelapor',
                          value: reporterName,
                          iconColor: AppTheme.primaryRed,
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          icon: Icons.location_on_outlined,
                          label: 'Lokasi Kejadian',
                          value: location,
                          iconColor: AppTheme.primaryRed,
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Tanggal dan Waktu Kejadian',
                          value: dateTime,
                          iconColor: AppTheme.accentRed,
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          icon: Icons.warning_amber_outlined,
                          label: 'Kondisi Kerusakan',
                          value: condition,
                          iconColor: Colors.deepOrange,
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(
                          icon: statusStyle.icon,
                          label: 'Status Laporan',
                          value: status,
                          iconColor: statusStyle.foregroundColor,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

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
                          'Deskripsi Laporan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                        const Divider(height: 24),
                        _buildInfoRow(
                          icon: Icons.description_outlined,
                          label: 'Keterangan Kondisi di Lokasi',
                          value: description,
                          iconColor: AppTheme.darkGrey,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text(
                        'Kembali',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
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
