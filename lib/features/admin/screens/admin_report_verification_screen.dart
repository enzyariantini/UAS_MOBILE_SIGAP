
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
        return Colors.orange;
      case 'Diproses':
        return Colors.blue;
      case 'Selesai':
        return Colors.green;
      case 'Ditolak':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showReportDetail(ReportModel report) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Detail Laporan',
            style: TextStyle(fontWeight: FontWeight.bold),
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
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Chip(
                  label: Text(
                    report.status,
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: _statusColor(report.status),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('TUTUP'),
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
                child: const Text('PROSES'),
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
                child: const Text('SELESAI'),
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
                  style: TextStyle(color: Colors.red),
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
    final success = context.read<ReportProvider>().updateReportStatus(
          id: reportId,
          status: newStatus,
        );

    Navigator.pop(dialogContext);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Status laporan berhasil diubah menjadi $newStatus'
              : 'Laporan tidak ditemukan',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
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
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGrey,
            ),
          ),
          const SizedBox(height: 4),
          Text(value.isEmpty ? '-' : value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reports = context.watch<ReportProvider>().reports;

    final filteredReports = _selectedFilter == 'Semua'
        ? reports
        : reports
            .where((report) => report.status == _selectedFilter)
            .toList();

    final waitingCount = reports
        .where((report) => report.status == 'Menunggu Verifikasi')
        .length;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFFFFCDD2),
                    child: Icon(
                      Icons.fact_check_outlined,
                      color: AppTheme.primaryRed,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Laporan Pengguna',
                          style: TextStyle(color: Colors.grey),
                        ),
                        Text(
                          '${reports.length} Laporan',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        '$waitingCount',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      const Text(
                        'Menunggu',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: _filters.map((filter) {
                final selected = _selectedFilter == filter;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selected,
                    selectedColor: AppTheme.primaryRed,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppTheme.darkGrey,
                      fontSize: 12,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filteredReports.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Belum ada laporan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _selectedFilter == 'Semua'
                              ? 'Laporan dari pengguna akan muncul di sini.'
                              : 'Tidak ada laporan dengan status $_selectedFilter.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: filteredReports.length,
                    itemBuilder: (context, index) {
                      final report = filteredReports[index];

                      return Card(
                        color: AppTheme.white,
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _showReportDetail(report),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.person_outline,
                                      color: AppTheme.primaryRed,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        report.reporterName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.circle,
                                      size: 9,
                                      color: _statusColor(report.status),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 17,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        report.location,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  report.condition,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        report.dateTime,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    Flexible(
                                      child: Chip(
                                        label: Text(
                                          report.status,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                          ),
                                        ),
                                        backgroundColor:
                                            _statusColor(report.status),
                                        visualDensity:
                                            VisualDensity.compact,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(),
                                const Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'Lihat Detail dan Verifikasi →',
                                    style: TextStyle(
                                      color: AppTheme.primaryRed,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
