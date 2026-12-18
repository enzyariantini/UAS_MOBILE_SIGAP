import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ReportHistoryScreen extends StatefulWidget {
  const ReportHistoryScreen({super.key});

  @override
  State<ReportHistoryScreen> createState() => _ReportHistoryScreenState();
}

class _ReportHistoryScreenState extends State<ReportHistoryScreen> {
  // Data contoh sementara (dummy), belum berasal dari database atau formulir laporan.
  final List<_ReportHistoryItem> _reports = const [
    _ReportHistoryItem(
      location: 'Kec. Coblong, Kota Bandung',
      dateTime: '18/12/2026, 09:15',
      condition: 'Kerusakan ringan',
      status: 'Menunggu Verifikasi',
      description:
          'Getaran terasa cukup kuat selama beberapa detik. Terdapat retakan halus pada dinding ruang tamu.',
    ),
    _ReportHistoryItem(
      location: 'Kec. Cianjur, Kab. Cianjur',
      dateTime: '17/12/2026, 21:40',
      condition: 'Membutuhkan bantuan segera',
      status: 'Diproses',
      description:
          'Atap teras rumah ambruk sebagian dan warga sekitar membutuhkan tenda darurat serta pemeriksaan medis.',
    ),
    _ReportHistoryItem(
      location: 'Kec. Lembang, Kab. Bandung Barat',
      dateTime: '15/12/2026, 14:05',
      condition: 'Kerusakan berat',
      status: 'Diproses',
      description:
          'Dinding bangunan pos warga retak parah dan aliran listrik di sekitar lokasi sempat terputus.',
    ),
    _ReportHistoryItem(
      location: 'Kec. Sumedang Selatan, Kab. Sumedang',
      dateTime: '12/12/2026, 07:25',
      condition: 'Tidak ada kerusakan terlihat',
      status: 'Selesai',
      description:
          'Getaran gempa terasa singkat, kondisi bangunan rumah dan jalan sekitar terpantau aman.',
    ),
  ];

  _StatusStyle _getStatusStyle(String status) {
    switch (status) {
      case 'Menunggu Verifikasi':
        return const _StatusStyle(
          backgroundColor: Color(0xFFFFF3E0),
          foregroundColor: Color(0xFFE65100),
          icon: Icons.hourglass_top_outlined,
        );
      case 'Diproses':
        return const _StatusStyle(
          backgroundColor: Color(0xFFE3F2FD),
          foregroundColor: Color(0xFF1565C0),
          icon: Icons.sync_outlined,
        );
      case 'Selesai':
        return const _StatusStyle(
          backgroundColor: Color(0xFFE8F5E9),
          foregroundColor: Color(0xFF2E7D32),
          icon: Icons.check_circle_outline,
        );
      default:
        return const _StatusStyle(
          backgroundColor: Color(0xFFFFEBEE),
          foregroundColor: AppTheme.primaryRed,
          icon: Icons.info_outline,
        );
    }
  }

  void _showReportDetail(_ReportHistoryItem report) {
    final statusStyle = _getStatusStyle(report.status);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Detail Laporan Gempa',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkGrey,
                            ),
                          ),
                        ),
                        _buildStatusBadge(report.status, statusStyle),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildDetailItem(
                      icon: Icons.location_on_outlined,
                      label: 'Lokasi Kejadian',
                      value: report.location,
                      iconColor: AppTheme.primaryRed,
                    ),
                    const SizedBox(height: 14),
                    _buildDetailItem(
                      icon: Icons.calendar_today_outlined,
                      label: 'Tanggal dan Waktu Laporan',
                      value: report.dateTime,
                      iconColor: AppTheme.accentRed,
                    ),
                    const SizedBox(height: 14),
                    _buildDetailItem(
                      icon: Icons.warning_amber_outlined,
                      label: 'Kondisi Kerusakan',
                      value: report.condition,
                      iconColor: Colors.deepOrange,
                    ),
                    const SizedBox(height: 14),
                    _buildDetailItem(
                      icon: statusStyle.icon,
                      label: 'Status Laporan',
                      value: report.status,
                      iconColor: statusStyle.foregroundColor,
                    ),
                    const SizedBox(height: 14),
                    _buildDetailItem(
                      icon: Icons.description_outlined,
                      label: 'Deskripsi Kondisi',
                      value: report.description,
                      iconColor: AppTheme.darkGrey,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryRed,
                          foregroundColor: AppTheme.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Tutup',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusBadge(String status, _StatusStyle style) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 15, color: style.foregroundColor),
          const SizedBox(width: 5),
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

  Widget _buildCardInfoRow({
    required IconData icon,
    required String text,
    Color iconColor = Colors.grey,
    FontWeight fontWeight = FontWeight.normal,
    Color textColor = AppTheme.darkGrey,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: fontWeight,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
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
              const SizedBox(height: 2),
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

  Widget _buildReportCard(_ReportHistoryItem report) {
    final statusStyle = _getStatusStyle(report.status);

    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => _showReportDetail(report),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildCardInfoRow(
                      icon: Icons.location_on_outlined,
                      text: report.location,
                      iconColor: AppTheme.primaryRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.grey,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildCardInfoRow(
                icon: Icons.calendar_today_outlined,
                text: report.dateTime,
                iconColor: AppTheme.accentRed,
                textColor: Colors.grey.shade700,
              ),
              const SizedBox(height: 8),
              _buildCardInfoRow(
                icon: Icons.warning_amber_outlined,
                text: report.condition,
                iconColor: Colors.deepOrange,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.assignment_turned_in_outlined,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Status:',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusBadge(report.status, statusStyle),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
            decoration: BoxDecoration(
              color: AppTheme.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFEBEE),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.history_outlined,
                    size: 52,
                    color: AppTheme.primaryRed,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Belum Ada Riwayat Laporan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Laporan gempa yang pernah Anda kirim akan tampil di halaman ini beserta status penanganannya.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text(
          'Riwayat Laporan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: _reports.isEmpty
            ? _buildEmptyState()
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: _reports.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        _buildReportCard(_reports[index]),
                  ),
                ),
              ),
      ),
    );
  }
}

class _ReportHistoryItem {
  const _ReportHistoryItem({
    required this.location,
    required this.dateTime,
    required this.condition,
    required this.status,
    required this.description,
  });

  final String location;
  final String dateTime;
  final String condition;
  final String status;
  final String description;
}

class _StatusStyle {
  const _StatusStyle({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.icon,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final IconData icon;
}
