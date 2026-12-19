import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../models/earthquake_model.dart';
import '../providers/earthquake_provider.dart';

class EarthquakeDetailScreen extends StatelessWidget {
  final EarthquakeModel earthquake;
  final String? earthquakeId;

  const EarthquakeDetailScreen({
    super.key,
    required this.earthquake,
    this.earthquakeId,
  });

  EarthquakeModel _resolveEarthquake(BuildContext context) {
    final id = earthquakeId ?? earthquake.id;
    try {
      return context.watch<EarthquakeProvider>().getEarthquakeById(id) ??
          earthquake;
    } on ProviderNotFoundException {
      return earthquake;
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _resolveEarthquake(context);

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text(
          'Detail Informasi Gempa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.public,
                          size: 56,
                          color: AppTheme.white,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          data.magnitude.isFinite && data.magnitude > 0
                              ? 'Magnitudo ${data.magnitude.toStringAsFixed(1)}'
                              : 'Magnitudo -',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          data.displayLocation,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          data.displayRegion,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompact = constraints.maxWidth < 340;
                      if (isCompact) {
                        return Column(
                          children: [
                            _SummaryTile(
                              icon: Icons.vertical_align_bottom,
                              label: 'Kedalaman',
                              value: data.formattedDepth,
                            ),
                            const SizedBox(height: 12),
                            _SummaryTile(
                              icon: Icons.waves_outlined,
                              label: 'Potensi Tsunami',
                              value: data.displayTsunamiPotential,
                            ),
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _SummaryTile(
                              icon: Icons.vertical_align_bottom,
                              label: 'Kedalaman',
                              value: data.formattedDepth,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _SummaryTile(
                              icon: Icons.waves_outlined,
                              label: 'Potensi Tsunami',
                              value: data.displayTsunamiPotential,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rincian Kejadian',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                        const Divider(height: 24),
                        _buildInfo('Lokasi', data.displayLocation),
                        _buildInfo('Wilayah', data.displayRegion),
                        _buildInfo('Tanggal dan Waktu', data.formattedDateTime),
                        _buildInfo('Kedalaman', data.formattedDepth),
                        _buildInfo(
                          'Potensi Tsunami',
                          data.displayTsunamiPotential,
                        ),
                        _buildInfo('Deskripsi', data.description),
                        _buildInfo('Dampak', data.impact),
                        _buildInfo(
                          'Sumber Informasi',
                          data.source,
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.orange.shade200,
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.orange,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Perhatian: Informasi yang ditampilkan saat ini '
                            'merupakan data simulasi untuk keperluan demonstrasi '
                            'aplikasi SIGAP, bukan data gempa aktual.',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.darkGrey,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildInfo(
    String title,
    String value, {
    bool showDivider = true,
  }) {
    final safeValue = value.trim().isEmpty ? 'Belum tersedia' : value.trim();

    return Padding(
      padding: EdgeInsets.only(bottom: showDivider ? 4 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            safeValue,
            style: const TextStyle(
              fontSize: 14.5,
              color: AppTheme.darkGrey,
              height: 1.45,
            ),
          ),
          if (showDivider) const Divider(height: 22),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryRed),
          const SizedBox(width: 10),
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
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
