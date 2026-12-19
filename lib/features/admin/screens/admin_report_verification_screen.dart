import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../reports/models/report_model.dart';
import '../../reports/providers/report_provider.dart';

class AdminReportVerificationScreen extends StatefulWidget {
  const AdminReportVerificationScreen({super.key});

  @override
  State<AdminReportVerificationScreen> createState() =>
      _AdminReportVerificationScreenState();
}

class _AdminReportVerificationScreenState
    extends State<AdminReportVerificationScreen> {
  String _selectedFilter = 'Semua';

  final List<String> _filters = [
    'Semua',
    'Menunggu Verifikasi',
    'Diproses',
    'Selesai',
    'Ditolak',
  ];

  Color _statusColor(String status) {
    switch (status) {
      case 'Menunggu Verifikasi':
        return AppTheme.warning;
      case 'Diproses':
        return Colors.blue;
      case 'Selesai':
        return AppTheme.success;
      case 'Ditolak':
        return AppTheme.primaryRed;
      default:
        return AppTheme.mediumGrey;
    }
  }

  Color _statusBackground(String status) {
    return _statusColor(status).withValues(alpha: 0.10);
  }

  void _showReportDetail(ReportModel report) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.assignment_outlined,
                color: AppTheme.primaryRed,
              ),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  'Detail Laporan',
                  style: TextStyle(
                    color: AppTheme.navy,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _detailItem('Nama Pelapor', report.reporterName),
                _detailItem('Lokasi', report.location),
                _detailItem('Tanggal dan Waktu', report.dateTime),
                _detailItem('Kondisi', report.condition),
                _detailItem('Deskripsi', report.description),
                const SizedBox(height: 8),
                const Text(
                  'Status Laporan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 8),
                _buildStatusBadge(report.status),
              ],
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'TUTUP',
                style: TextStyle(color: AppTheme.mediumGrey),
              ),
            ),
            if (report.status != 'Diproses')
              TextButton(
                onPressed: () {
                  _updateStatus(
                    dialogContext,
                    report.id,
                    'Diproses',
                  );
                },
                child: const Text(
                  'PROSES',
                  style: TextStyle(color: Colors.blue),
                ),
              ),
            if (report.status != 'Selesai')
              TextButton(
                onPressed: () {
                  _updateStatus(
                    dialogContext,
                    report.id,
                    'Selesai',
                  );
                },
                child: const Text(
                  'SELESAI',
                  style: TextStyle(color: AppTheme.success),
                ),
              ),
            if (report.status != 'Ditolak')
              TextButton(
                onPressed: () {
                  _updateStatus(
                    dialogContext,
                    report.id,
                    'Ditolak',
                  );
                },
                child: const Text(
                  'TOLAK',
                  style: TextStyle(color: AppTheme.primaryRed),
                ),
              ),
          ],
        );
      },
    );
  }

  void _updateStatus(
    BuildContext dialogContext,
    String reportId,
    String newStatus,
  ) {
    final success = context.read<ReportProvider?>()?.updateReportStatus(
          id: reportId,
          status: newStatus,
        ) ??
        false;

    Navigator.pop(dialogContext);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Status laporan berhasil diubah menjadi $newStatus'
              : 'Laporan tidak ditemukan',
        ),
        backgroundColor: success ? AppTheme.success : AppTheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _detailItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppTheme.mediumGrey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value.isEmpty ? '-' : value,
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: _statusBackground(status),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: _statusColor(status),
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildSummaryCard(int total, int waiting) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppTheme.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.fact_check_outlined,
              color: AppTheme.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Laporan Pengguna',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$total Laporan',
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: AppTheme.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '$waiting',
                  style: const TextStyle(
                    color: AppTheme.warning,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Menunggu',
                  style: TextStyle(
                    color: Colors.white70,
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

  Widget _buildFilterSection() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final selected = _selectedFilter == filter;

          return ChoiceChip(
            label: Text(filter),
            selected: selected,
            showCheckmark: false,
            selectedColor: AppTheme.primaryRed,
            backgroundColor: AppTheme.white,
            side: BorderSide(
              color: selected
                  ? AppTheme.primaryRed
                  : AppTheme.borderGrey,
            ),
            labelStyle: TextStyle(
              color: selected ? AppTheme.white : AppTheme.darkGrey,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            onSelected: (_) {
              setState(() {
                _selectedFilter = filter;
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppTheme.navy.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.inbox_outlined,
                size: 38,
                color: AppTheme.mediumGrey,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada laporan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              _selectedFilter == 'Semua'
                  ? 'Laporan dari pengguna akan muncul di sini.'
                  : 'Tidak ada laporan dengan status $_selectedFilter.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.mediumGrey,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(ReportModel report) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _showReportDetail(report),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: AppTheme.primaryRed,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.reporterName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppTheme.navy,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          report.dateTime,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.mediumGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(report.status),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 13),
                child: Divider(
                  height: 1,
                  color: AppTheme.borderGrey,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 17,
                    color: AppTheme.mediumGrey,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      report.location,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.darkGrey,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 17,
                    color: AppTheme.mediumGrey,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      report.condition,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.darkGrey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              const Divider(
                height: 1,
                color: AppTheme.borderGrey,
              ),
              const SizedBox(height: 11),
              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Lihat Detail dan Verifikasi',
                    style: TextStyle(
                      color: AppTheme.primaryRed,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 5),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: AppTheme.primaryRed,
                    size: 15,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reportProvider = context.watch<ReportProvider?>();
    final reports = reportProvider?.reports ?? [];

    final filteredReports = _selectedFilter == 'Semua'
        ? reports
        : reports
            .where((report) => report.status == _selectedFilter)
            .toList();

    final waitingCount = reports
        .where((report) => report.status == 'Menunggu Verifikasi')
        .length;

    return SafeArea(
      child: Container(
        color: AppTheme.lightGrey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: _buildSummaryCard(
                reports.length,
                waitingCount,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filter Status Laporan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 9),
                  _buildFilterSection(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Daftar Laporan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.navy,
                      ),
                    ),
                  ),
                  Text(
                    '${filteredReports.length} laporan',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.mediumGrey,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filteredReports.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        2,
                        16,
                        20,
                      ),
                      itemCount: filteredReports.length,
                      itemBuilder: (context, index) {
                        return _buildReportCard(
                          filteredReports[index],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}