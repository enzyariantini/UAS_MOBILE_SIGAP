
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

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

  Future<void> _openMap(
    BuildContext context,
    EarthquakeModel data,
  ) async {
    if (!data.hasValidCoordinates) return;

    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${data.latitude},${data.longitude}',
    );

    try {
      final launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka aplikasi peta.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Terjadi kesalahan saat membuka peta.'),
          ),
        );
      }
    }
  }

  void _showMarkerInfo(
    BuildContext context,
    EarthquakeModel data,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Lokasi Kejadian Gempa',
            style: TextStyle(
              color: AppTheme.navy,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.displayLocation,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(data.displayRegion),
              const SizedBox(height: 14),
              Text('Magnitudo: ${data.formattedMagnitude}'),
              Text('Kedalaman: ${data.formattedDepth}'),
              const SizedBox(height: 8),
              Text(
                'Koordinat: ${data.latitude}, ${data.longitude}',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _openMap(context, data);
              },
              child: const Text('Buka Peta'),
            ),
          ],
        );
      },
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.navy, size: 20),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildMapSection(
    BuildContext context,
    EarthquakeModel data,
  ) {
    if (!data.hasValidCoordinates) {
      return _sectionCard(
        title: 'Lokasi Kejadian',
        icon: Icons.map_outlined,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.lightGrey,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.location_off_outlined,
                size: 34,
                color: AppTheme.mediumGrey,
              ),
              SizedBox(height: 10),
              Text(
                'Koordinat belum tersedia',
                style: TextStyle(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Lokasi kejadian belum dapat ditampilkan pada peta.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.mediumGrey,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return _sectionCard(
      title: 'Lokasi Kejadian',
      icon: Icons.map_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 230,
              width: double.infinity,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(
                    data.latitude!,
                    data.longitude!,
                  ),
                  initialZoom: 8,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.uas_mobile_sigap',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(
                          data.latitude!,
                          data.longitude!,
                        ),
                        width: 50,
                        height: 55,
                        child: GestureDetector(
                          onTap: () => _showMarkerInfo(context, data),
                          child: const Icon(
                            Icons.location_on,
                            color: AppTheme.primaryRed,
                            size: 42,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 7),
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              '© OpenStreetMap contributors',
              style: TextStyle(
                color: AppTheme.mediumGrey,
                fontSize: 10,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppTheme.primaryRed,
                size: 20,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.displayLocation,
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      data.displayRegion,
                      style: const TextStyle(
                        color: AppTheme.mediumGrey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openMap(context, data),
              icon: const Icon(Icons.directions_outlined, size: 18),
              label: const Text('Buka di Google Maps'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderGrey),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.mediumGrey, size: 20),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.mediumGrey,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.navy,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    final safeValue =
        value.trim().isEmpty ? 'Belum tersedia' : value.trim();

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.mediumGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            safeValue,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.darkGrey,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _resolveEarthquake(context);
    final isSimulation = data.source.toLowerCase().contains('simulasi');

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text('Detail Gempa'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.navy,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.public,
                              color: Colors.white70,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'INFORMASI KEJADIAN GEMPA',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  letterSpacing: 0.8,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (isSimulation)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'SIMULASI',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              data.magnitude.isFinite && data.magnitude > 0
                                  ? data.magnitude.toStringAsFixed(1)
                                  : '-',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 48,
                                height: 1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 5, left: 9),
                              child: Text(
                                'Magnitudo',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const Divider(color: Colors.white24),
                        const SizedBox(height: 12),
                        Text(
                          data.displayLocation,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          data.displayRegion,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 15,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                data.formattedDateTime,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _summaryItem(
                        icon: Icons.vertical_align_bottom,
                        label: 'Kedalaman',
                        value: data.formattedDepth,
                      ),
                      const SizedBox(width: 12),
                      _summaryItem(
                        icon: Icons.waves_outlined,
                        label: 'Potensi tsunami',
                        value: data.displayTsunamiPotential,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _buildMapSection(context, data),

                  const SizedBox(height: 16),

                  _sectionCard(
                    title: 'Rincian Kejadian',
                    icon: Icons.description_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoRow('Lokasi', data.displayLocation),
                        _infoRow('Wilayah', data.displayRegion),
                        _infoRow('Tanggal dan waktu', data.formattedDateTime),
                        _infoRow('Magnitudo', data.formattedMagnitude),
                        _infoRow('Kedalaman', data.formattedDepth),
                        _infoRow(
                          'Potensi tsunami',
                          data.displayTsunamiPotential,
                        ),
                        _infoRow('Deskripsi', data.description),
                        _infoRow('Informasi dampak', data.impact),
                        _infoRow('Sumber informasi', data.source),
                      ],
                    ),
                  ),

                  if (isSimulation) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7E8),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFF0D9A8),
                        ),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Color(0xFF9A6A18),
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Informasi ini merupakan data simulasi untuk '
                              'keperluan demonstrasi aplikasi SIGAP, bukan '
                              'data kejadian gempa aktual.',
                              style: TextStyle(
                                color: AppTheme.darkGrey,
                                fontSize: 12,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
