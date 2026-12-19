
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../models/earthquake_model.dart';
import '../providers/earthquake_provider.dart';
import 'earthquake_detail_screen.dart';

class EarthquakeListScreen extends StatefulWidget {
  const EarthquakeListScreen({super.key});

  @override
  State<EarthquakeListScreen> createState() => _EarthquakeListScreenState();
}

class _EarthquakeListScreenState extends State<EarthquakeListScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<EarthquakeProvider>().loadEarthquakes();
    });
  }

  Future<void> _onRefresh() {
    return context.read<EarthquakeProvider>().loadEarthquakes();
  }

  void _openDetail(EarthquakeModel earthquake) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EarthquakeDetailScreen(
          earthquakeId: earthquake.id,
          earthquake: earthquake,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EarthquakeProvider>();
    final earthquakes = provider.earthquakes;

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text('Informasi Gempa'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: provider.isLoading ? null : _onRefresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(provider, earthquakes),
      ),
    );
  }

  Widget _buildBody(
    EarthquakeProvider provider,
    List<EarthquakeModel> earthquakes,
  ) {
    if (provider.isLoading && earthquakes.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              color: AppTheme.primaryRed,
            ),
            SizedBox(height: 14),
            Text(
              'Memuat informasi gempa...',
              style: TextStyle(color: AppTheme.mediumGrey),
            ),
          ],
        ),
      );
    }

    if (provider.errorMessage != null && earthquakes.isEmpty) {
      return _StateMessageCard(
        icon: Icons.cloud_off_outlined,
        title: 'Gagal Memuat Data',
        message: provider.errorMessage!,
        buttonLabel: 'Coba Lagi',
        onPressed: _onRefresh,
      );
    }

    if (earthquakes.isEmpty) {
      return _StateMessageCard(
        icon: Icons.public_off_outlined,
        title: 'Belum Ada Informasi Gempa',
        message: 'Belum tersedia data kejadian gempa untuk ditampilkan.',
        buttonLabel: 'Muat Ulang',
        onPressed: _onRefresh,
      );
    }

    return RefreshIndicator(
      color: AppTheme.primaryRed,
      onRefresh: _onRefresh,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              _buildPageHeader(earthquakes.length),

              if (provider.errorMessage != null) ...[
                const SizedBox(height: 14),
                _ErrorBanner(
                  message: provider.errorMessage!,
                  onRetry: _onRefresh,
                ),
              ],

              if (provider.isLoading) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(
                  color: AppTheme.primaryRed,
                ),
              ],

              const SizedBox(height: 20),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Riwayat Kejadian',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.navy,
                      ),
                    ),
                  ),
                  Text(
                    '${earthquakes.length} data',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.mediumGrey,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 5),

              const Text(
                'Pilih salah satu kejadian untuk melihat informasi lengkap.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.mediumGrey,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 14),

              ...earthquakes.map(
                (earthquake) => _EarthquakeCard(
                  earthquake: earthquake,
                  onTap: () => _openDetail(earthquake),
                ),
              ),

              const SizedBox(height: 8),

              const Center(
                child: Text(
                  'Tarik ke bawah untuk memperbarui data.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.mediumGrey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageHeader(int total) {
    return Container(
      width: double.infinity,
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
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.public,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pemantauan Gempa Bumi',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Informasi kejadian dan kondisi gempa bumi.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                    height: 1.4,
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

class _EarthquakeCard extends StatelessWidget {
  final EarthquakeModel earthquake;
  final VoidCallback onTap;

  const _EarthquakeCard({
    required this.earthquake,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSimulation =
        earthquake.source.toLowerCase().contains('simulasi');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 57,
                      height: 65,
                      decoration: BoxDecoration(
                        color: AppTheme.navy,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.public,
                            color: Colors.white70,
                            size: 18,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            earthquake.formattedMagnitude,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 13),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            earthquake.displayLocation,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.navy,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            earthquake.displayRegion,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.mediumGrey,
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 5),

                    const Icon(
                      Icons.chevron_right,
                      color: AppTheme.mediumGrey,
                      size: 22,
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                const Divider(height: 1, color: AppTheme.borderGrey),
                const SizedBox(height: 12),

                Wrap(
                  spacing: 15,
                  runSpacing: 9,
                  children: [
                    _MetaItem(
                      icon: Icons.calendar_today_outlined,
                      text: earthquake.formattedDateTime,
                    ),
                    _MetaItem(
                      icon: Icons.vertical_align_bottom,
                      text: earthquake.formattedDepth,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.lightGrey,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.waves_outlined,
                        size: 17,
                        color: AppTheme.mediumGrey,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Potensi tsunami: ${earthquake.displayTsunamiPotential}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppTheme.darkGrey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 11),

                Row(
                  children: [
                    Icon(
                      isSimulation
                          ? Icons.science_outlined
                          : Icons.verified_outlined,
                      color: isSimulation
                          ? AppTheme.warning
                          : AppTheme.success,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        earthquake.source,
                        style: const TextStyle(
                          color: AppTheme.mediumGrey,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isSimulation)
                      const Text(
                        'SIMULASI',
                        style: TextStyle(
                          color: AppTheme.warning,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaItem({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: AppTheme.mediumGrey,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.mediumGrey,
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF2CACA)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: AppTheme.primaryRed,
            size: 20,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppTheme.darkGrey,
                fontSize: 12,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}

class _StateMessageCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _StateMessageCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderGrey),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 46,
                color: AppTheme.primaryRed,
              ),
              const SizedBox(height: 15),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.mediumGrey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: onPressed,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(buttonLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
