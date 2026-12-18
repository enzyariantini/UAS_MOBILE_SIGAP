import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/earthquake_model.dart';

class EarthquakeDetailScreen extends StatelessWidget {
  final EarthquakeModel earthquake;

  const EarthquakeDetailScreen({
    super.key,
    required this.earthquake,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Informasi Gempa'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Icon(
                Icons.public,
                size: 75,
                color: AppTheme.primaryRed,
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Magnitudo ${earthquake.magnitude}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryRed,
                ),
              ),
            ),
            const SizedBox(height: 25),
            _buildInfo(
              'Lokasi',
              earthquake.location,
            ),
            _buildInfo(
              'Wilayah',
              earthquake.region,
            ),
            _buildInfo(
              'Tanggal dan Waktu',
              earthquake.dateTime,
            ),
            _buildInfo(
              'Kedalaman',
              '${earthquake.depth} km',
            ),
            _buildInfo(
              'Deskripsi',
              earthquake.description,
            ),
            _buildInfo(
              'Dampak',
              earthquake.impact,
            ),
            _buildInfo(
              'Sumber Informasi',
              earthquake.source,
            ),
            const SizedBox(height: 20),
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
              child: const Text(
                'Perhatian: Informasi yang ditampilkan saat ini '
                'merupakan data simulasi untuk keperluan demonstrasi '
                'aplikasi SIGAP, bukan data gempa aktual.',
                style: TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfo(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(fontSize: 14),
          ),
          const Divider(height: 18),
        ],
      ),
    );
  }
}