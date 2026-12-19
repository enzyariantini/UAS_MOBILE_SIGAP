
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
          backgroundColor: Color(0xFFFFF4E5),
          foregroundColor: Color(0xFFB76E00),
          icon: Icons.hourglass_top_rounded,
        );

      case 'Diproses':
        return const _StatusStyle(
          backgroundColor: Color(0xFFEAF1FA),
          foregroundColor: Color(0xFF315D91),
          icon: Icons.sync_rounded,
        );

      case 'Selesai':
        return const _StatusStyle(
          backgroundColor: Color(0xFFE8F5EE),
          foregroundColor: Color(0xFF25845A),
          icon: Icons.check_circle_outline_rounded,
        );

      default:
        return const _StatusStyle(
          backgroundColor: Color(0xFFFFEBEE),
          foregroundColor: AppTheme.primaryRed,
          icon: Icons.info_outline_rounded,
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

  Widget _buildStatusBadge(String status) {
    final style = _getStatusStyle(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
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
            size: 14,
            color: style.foregroundColor,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              status,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: style.foregroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String text,
    Color iconColor = AppTheme.mediumGrey,
    Color textColor = AppTheme.darkGrey,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 17,
          color: iconColor,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: textColor,
              fontWeight: fontWeight,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(int reportCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.history_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Riwayat Laporan',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pantau laporan kondisi pascagempa Anda.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '$reportCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Laporan',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(
    BuildContext context,
    ReportModel report,
    int index,
  ) {
    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: () => _showReportDetail(context, report),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.borderGrey,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 37,
                    height: 37,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed.withValues(
                        alpha: 0.08,
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.location_on_outlined,
                      color: AppTheme.primaryRed,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Lokasi Kejadian',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.mediumGrey,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          report.location,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.navy,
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

              const SizedBox(height: 17),
              const Divider(
                color: AppTheme.borderGrey,
                height: 1,
              ),
              const SizedBox(height: 15),

              _buildInfoRow(
                icon: Icons.person_outline_rounded,
                text: report.reporterName,
              ),

              const SizedBox(height: 11),

              _buildInfoRow(
                icon: Icons.calendar_today_outlined,
                text: report.dateTime,
              ),

              const SizedBox(height: 11),

              _buildInfoRow(
                icon: Icons.warning_amber_rounded,
                text: report.condition,
                iconColor: AppTheme.warning,
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  const Text(
                    'Status laporan',
                    style: TextStyle(
                      color: AppTheme.mediumGrey,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    child: _buildStatusBadge(report.status),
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
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(
            maxWidth: 420,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 25,
            vertical: 35,
          ),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppTheme.borderGrey,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed.withValues(
                    alpha: 0.08,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.folder_open_outlined,
                  size: 39,
                  color: AppTheme.primaryRed,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Belum Ada Riwayat Laporan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.navy,
                ),
              ),

              const SizedBox(height: 9),

              const Text(
                'Laporan kondisi pascagempa yang Anda kirim akan ditampilkan di halaman ini beserta status penanganannya.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color: AppTheme.mediumGrey,
                ),
              ),
            ],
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
        backgroundColor: AppTheme.white,
        foregroundColor: AppTheme.navy,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Riwayat Laporan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.navy,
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
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      _buildHeader(reports.length),
                      const SizedBox(height: 22),

                      const Text(
                        'Daftar Laporan',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        'Pilih laporan untuk melihat informasi lebih lanjut.',
                        style: TextStyle(
                          color: AppTheme.mediumGrey,
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 14),

                      ...List.generate(
                        reports.length,
                        (index) => Padding(
                          padding: EdgeInsets.only(
                            bottom: index == reports.length - 1
                                ? 0
                                : 13,
                          ),
                          child: _buildReportCard(
                            context,
                            reports[index],
                            index,
                          ),
                        ),
                      ),
                    ],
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
