
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../models/earthquake_guide_model.dart';
import '../providers/earthquake_guide_provider.dart';

class EarthquakeGuideScreen extends StatelessWidget {
  const EarthquakeGuideScreen({super.key});

  _PhaseStyle _getPhaseStyle(GuidePhaseType phase) {
    switch (phase) {
      case GuidePhaseType.before:
        return const _PhaseStyle(
          label: 'SEBELUM GEMPA',
          icon: Icons.inventory_2_outlined,
          foregroundColor: Color(0xFFB76A18),
          backgroundColor: Color(0xFFFFF4E5),
        );
      case GuidePhaseType.during:
        return const _PhaseStyle(
          label: 'SAAT GEMPA',
          icon: Icons.health_and_safety_outlined,
          foregroundColor: AppTheme.primaryRed,
          backgroundColor: Color(0xFFFFEBEE),
        );
      case GuidePhaseType.after:
        return const _PhaseStyle(
          label: 'SETELAH GEMPA',
          icon: Icons.verified_user_outlined,
          foregroundColor: AppTheme.success,
          backgroundColor: Color(0xFFE8F5E9),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EarthquakeGuideProvider>();
    final sections = provider.filteredSections;
    final selectedPhase = provider.selectedPhase;

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.navy),
        title: const Text(
          'Panduan Gempa',
          style: TextStyle(
            color: AppTheme.navy,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),

                  const SizedBox(height: 25),

                  const Text(
                    'Tahapan Kesiapsiagaan',
                    style: TextStyle(
                      color: AppTheme.navy,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Pilih tahapan untuk melihat langkah keselamatan.',
                    style: TextStyle(
                      color: AppTheme.mediumGrey,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 14),

                  _buildPhaseFilter(
                    context,
                    selectedPhase,
                  ),

                  const SizedBox(height: 25),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Materi Panduan',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.borderGrey,
                          ),
                        ),
                        child: Text(
                          '${sections.length} materi',
                          style: const TextStyle(
                            color: AppTheme.mediumGrey,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  if (sections.isEmpty)
                    _buildEmptyState()
                  else
                    ...sections.map(
                      (section) => Padding(
                        padding: const EdgeInsets.only(bottom: 15),
                        child: _GuideSectionCard(
                          section: section,
                          style: _getPhaseStyle(section.phase),
                        ),
                      ),
                    ),

                  const SizedBox(height: 5),

                  _buildSafetyInformation(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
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
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.menu_book_outlined,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryRed,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'PANDUAN SIGAP',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Siapkan Diri, Lindungi Sesama',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pelajari langkah keselamatan sebelum, saat, '
            'dan setelah gempa bumi untuk mengurangi risiko '
            'dan melindungi diri.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseFilter(
    BuildContext context,
    GuidePhaseType? selectedPhase,
  ) {
    final options = <_FilterOption>[
      _FilterOption('Semua', null),
      _FilterOption('Sebelum', GuidePhaseType.before),
      _FilterOption('Saat', GuidePhaseType.during),
      _FilterOption('Setelah', GuidePhaseType.after),
    ];

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: Row(
        children: options.map((option) {
          final isSelected = selectedPhase == option.phase;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                context
                    .read<EarthquakeGuideProvider>()
                    .selectPhase(option.phase);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  vertical: 11,
                  horizontal: 3,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.navy
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  option.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : AppTheme.mediumGrey,
                    fontSize: 10,
                    fontWeight: isSelected
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.menu_book_outlined,
            color: AppTheme.mediumGrey,
            size: 38,
          ),
          SizedBox(height: 12),
          Text(
            'Panduan belum tersedia',
            style: TextStyle(
              color: AppTheme.navy,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Belum ada materi untuk tahapan yang dipilih.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.mediumGrey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyInformation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppTheme.warning,
            size: 22,
          ),
          SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perhatikan Informasi Resmi',
                  style: TextStyle(
                    color: AppTheme.navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Utamakan keselamatan jiwa dan ikuti '
                  'arahan resmi dari BMKG, BNPB, atau '
                  'BPBD setempat saat terjadi kondisi darurat.',
                  style: TextStyle(
                    color: AppTheme.mediumGrey,
                    fontSize: 11,
                    height: 1.6,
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

class _GuideSectionCard extends StatelessWidget {
  final EarthquakeGuideSection section;
  final _PhaseStyle style;

  const _GuideSectionCard({
    required this.section,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: style.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  style.icon,
                  color: style.foregroundColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: style.backgroundColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        style.label,
                        style: TextStyle(
                          color: style.foregroundColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      section.title,
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      section.subtitle,
                      style: const TextStyle(
                        color: AppTheme.mediumGrey,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),
          const Divider(height: 1),
          const SizedBox(height: 16),

          ...List.generate(section.steps.length, (index) {
            final step = section.steps[index];
            final isLast = index == section.steps.length - 1;

            return Padding(
              padding: EdgeInsets.only(
                bottom: isLast ? 0 : 17,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 27,
                    height: 27,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: style.backgroundColor,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: style.foregroundColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.title,
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          step.description,
                          style: const TextStyle(
                            color: AppTheme.mediumGrey,
                            fontSize: 11,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _PhaseStyle {
  final String label;
  final IconData icon;
  final Color foregroundColor;
  final Color backgroundColor;

  const _PhaseStyle({
    required this.label,
    required this.icon,
    required this.foregroundColor,
    required this.backgroundColor,
  });
}

class _FilterOption {
  final String label;
  final GuidePhaseType? phase;

  const _FilterOption(this.label, this.phase);
}
