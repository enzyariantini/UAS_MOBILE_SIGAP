import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../models/earthquake_model.dart';
import '../providers/earthquake_provider.dart';
import 'earthquake_detail_screen.dart';

class EarthquakeListScreen extends StatelessWidget {
  const EarthquakeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EarthquakeProvider>();
    final earthquakes = provider.earthquakes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Informasi Gempa'),
      ),
      body: earthquakes.isEmpty
          ? const Center(
              child: Text('Belum ada informasi gempa.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: earthquakes.length,
              itemBuilder: (context, index) {
                final earthquake = earthquakes[index];

                return _EarthquakeCard(
                  earthquake: earthquake,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EarthquakeDetailScreen(
                          earthquake: earthquake,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

class _EarthquakeCard extends StatelessWidget {
  final EarthquakeModel earthquake;
  final VoidCallback onTap;

  const _EarthquakeCard({
    required this.earthquake,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppTheme.primaryRed,
                child: Icon(
                  Icons.public,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      earthquake.location,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(earthquake.region),
                    const SizedBox(height: 5),
                    Text(
                      '${earthquake.dateTime} • M ${earthquake.magnitude}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      earthquake.source,
                      style: const TextStyle(
                        color: AppTheme.primaryRed,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}