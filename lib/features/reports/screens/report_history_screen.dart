
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../models/report_model.dart';
import '../providers/report_provider.dart';
import 'report_detail_screen.dart';

class ReportHistoryScreen extends StatelessWidget {
  const ReportHistoryScreen({super.key});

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

  void _showReportDetail(
    BuildContext context,
    ReportModel report,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReportDetailScreen(
          reporterName: report.reporterName,
          location: report.location,
          dateTime: report.dateTime,
          condition: report.condition,
          description: report.description,
          status: report.status,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(
    String status,
    _StatusStyle style,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            style.icon,
            size: 15,
            color: style.foregroundColor,
          ),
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

  Widget _buildInfoRow({
    required IconData icon,
    required String text,
    Color iconColor = Colors.grey,
    Color textColor = AppTheme.darkGrey,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: iconColor,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: textColor,
              fontWeight: fontWeight,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportCard(
    BuildContext context,
    ReportModel report,
  ) {
    final statusStyle = _getStatusStyle(report.status);

    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => _showReportDetail(context, report),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.grey.shade200,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildInfoRow(
                      icon: Icons.location_on_outlined,
                      text: report.location,
                      iconColor: AppTheme.primaryRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: Colors.grey,
                    size: 20,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              _buildInfoRow(
                icon: Icons.person_outline,
                text: report.reporterName,
              ),

              const SizedBox(height: 8),

              _buildInfoRow(
                icon: Icons.calendar_today_outlined,
                text: report.dateTime,
                iconColor: AppTheme.accentRed,
                textColor: Colors.grey.shade700,
              ),

              const SizedBox(height: 8),

              _buildInfoRow(
                icon: Icons.warning_amber_outlined,
                text: report.condition,
                iconColor: Colors.deepOrange,
              ),

              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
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
                  Flexible(
                    child: _buildStatusBadge(
                      report.status,
                      statusStyle,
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

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 420,
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 36,
            ),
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
    final reports = context.watch<ReportProvider>().reports;

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text(
          'Riwayat Laporan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: reports.isEmpty
            ? _buildEmptyState()
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 600,
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: reports.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 12);
                    },
                    itemBuilder: (context, index) {
                      return _buildReportCard(
                        context,
                        reports[index],
                      );
                    },
                  ),
                ),
              ),
      ),
    );
  }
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
