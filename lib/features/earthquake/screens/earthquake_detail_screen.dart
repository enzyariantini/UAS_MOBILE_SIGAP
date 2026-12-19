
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

    final latitude = data.latitude!;
    final longitude = data.longitude!;

    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.location_on,
                color: AppTheme.primaryRed,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Titik Lokasi Gempa',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.displayLocation,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              Text(data.displayRegion),
              const SizedBox(height: 12),
              Text(
                'Magnitudo: ${data.magnitude.toStringAsFixed(1)}',
              ),
              Text('Kedalaman: ${data.formattedDepth}'),
              const SizedBox(height: 8),
              Text(
                'Latitude: ${data.latitude}',
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                'Longitude: ${data.longitude}',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);
                _openMap(context, data);
              },
              icon: const Icon(Icons.map_outlined),
              label: const Text('Buka Google Maps'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMapSection(
    BuildContext context,
    EarthquakeModel data,
  ) {
    final hasCoordinates = data.hasValidCoordinates;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.map_outlined,
                color: AppTheme.primaryRed,
              ),
              SizedBox(width: 8),
              Text(
                'Peta Lokasi Gempa',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (hasCoordinates) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 260,
                width: double.infinity,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(
                      data.latitude!,
                      data.longitude!,
                    ),
                    initialZoom: 13,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'com.example.uas_mobile_sigap',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(
                            data.latitude!,
                            data.longitude!,
                          ),
                          width: 60,
                          height: 65,
                          child: GestureDetector(
                            onTap: () {
                              _showMarkerInfo(context, data);
                            },
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  color: Colors.red,
                                  size: 42,
                                ),
                                Icon(
                                  Icons.circle,
                                  color: Colors.red,
                                  size: 9,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                '© OpenStreetMap contributors',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 12),

            InkWell(
              onTap: () => _openMap(context, data),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppTheme.primaryRed,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.displayLocation,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkGrey,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            data.displayRegion,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tekan untuk membuka Google Maps',
                            style: TextStyle(
                              color: AppTheme.primaryRed,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.open_in_new,
                      size: 18,
                      color: AppTheme.primaryRed,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _openMap(context, data),
                icon: const Icon(Icons.directions_outlined),
                label: const Text('Buka Lokasi di Google Maps'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryRed,
                ),
              ),
            ),
          ] else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.orange.shade200,
                ),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.location_off_outlined,
                    size: 42,
                    color: Colors.orange,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Koordinat lokasi belum tersedia',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGrey,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Admin perlu mengisi Latitude dan Longitude '
                    'pada data gempa agar titik lokasi dapat '
                    'ditampilkan di peta.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.darkGrey,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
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

                  // Peta lokasi gempa
                  _buildMapSection(context, data),

                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.grey.shade200,
                      ),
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
                        _buildInfo(
                          'Tanggal dan Waktu',
                          data.formattedDateTime,
                        ),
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
    final safeValue =
        value.trim().isEmpty ? 'Belum tersedia' : value.trim();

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
          Icon(
            icon,
            size: 20,
            color: AppTheme.primaryRed,
          ),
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
