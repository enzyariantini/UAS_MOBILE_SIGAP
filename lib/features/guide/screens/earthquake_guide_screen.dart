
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
          label: 'Tahap 1',
          icon: Icons.inventory_2_outlined,
          foregroundColor: Color(0xFFE65100),
          backgroundColor: Color(0xFFFFF3E0),
        );
      case GuidePhaseType.during:
        return const _PhaseStyle(
          label: 'Tahap 2',
          icon: Icons.health_and_safety_outlined,
          foregroundColor: AppTheme.primaryRed,
          backgroundColor: Color(0xFFFFEBEE),
        );
      case GuidePhaseType.after:
        return const _PhaseStyle(
          label: 'Tahap 3',
          icon: Icons.verified_user_outlined,
          foregroundColor: Color(0xFF2E7D32),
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
        title: const Text(
          'Panduan Gempa',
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.menu_book_outlined,
                          color: AppTheme.white,
                          size: 36,
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Panduan Kesiapsiagaan Gempa',
                                style: TextStyle(
                                  color: AppTheme.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Pelajari langkah keselamatan sebelum, saat, dan setelah gempa bumi untuk melindungi diri dan keluarga.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChipButton(
                          label: 'Semua',
                          isSelected: selectedPhase == null,
                          onTap: () => provider.selectPhase(null),
                        ),
                        const SizedBox(width: 8),
                        _FilterChipButton(
                          label: 'Sebelum Gempa',
                          isSelected:
                              selectedPhase == GuidePhaseType.before,
                          onTap: () =>
                              provider.selectPhase(GuidePhaseType.before),
                        ),
                        const SizedBox(width: 8),
                        _FilterChipButton(
                          label: 'Saat Gempa',
                          isSelected:
                              selectedPhase == GuidePhaseType.during,
                          onTap: () =>
                              provider.selectPhase(GuidePhaseType.during),
                        ),
                        const SizedBox(width: 8),
                        _FilterChipButton(
                          label: 'Setelah Gempa',
                          isSelected:
                              selectedPhase == GuidePhaseType.after,
                          onTap: () =>
                              provider.selectPhase(GuidePhaseType.after),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  ...sections.map(
                    (section) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _GuideSectionCard(
                        section: section,
                        style: _getPhaseStyle(section.phase),
                      ),
                    ),
                  ),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppTheme.accentRed,
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Selalu utamakan keselamatan jiwa dan ikuti arahan resmi dari BMKG, BNPB, atau BPBD setempat saat terjadi kondisi darurat.',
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
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppTheme.primaryRed : AppTheme.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? AppTheme.primaryRed
                  : Colors.grey.shade300,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? AppTheme.white
                  : AppTheme.darkGrey,
            ),
          ),
        ),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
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
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: style.backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        style.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: style.foregroundColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${section.title} (${section.steps.length} langkah)',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      section.subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(height: 24),

          ...List.generate(section.steps.length, (index) {
            final step = section.steps[index];
            final isLast = index == section.steps.length - 1;

            return Padding(
              padding: EdgeInsets.only(
                bottom: isLast ? 0 : 14,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: style.backgroundColor,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: style.foregroundColor,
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
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          step.description,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                            height: 1.45,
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
