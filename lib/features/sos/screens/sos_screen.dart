
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../models/emergency_contact_model.dart';
import '../providers/emergency_provider.dart';

class SosScreen extends StatelessWidget {
  const SosScreen({super.key});

  Future<void> _launchPhoneDialer(
    BuildContext context,
    EmergencyContactModel contact,
  ) async {
    final cleanedPhone = contact.phone.trim();

    if (cleanedPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nomor telepon darurat tidak tersedia.'),
        ),
      );
      return;
    }

    final uri = Uri(scheme: 'tel', path: cleanedPhone);

    try {
      final canLaunch = await canLaunchUrl(uri);

      if (!canLaunch) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Perangkat tidak mendukung aplikasi telepon.',
              ),
            ),
          );
        }
        return;
      }

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Tidak dapat membuka aplikasi telepon untuk '
              '${contact.name}.',
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Terjadi kesalahan saat membuka aplikasi telepon.',
            ),
          ),
        );
      }
    }
  }

  IconData _getServiceIcon(String id) {
    switch (id) {
      case '112':
        return Icons.emergency_outlined;
      case '110':
        return Icons.local_police_outlined;
      case '119':
        return Icons.medical_services_outlined;
      case '113':
        return Icons.local_fire_department_outlined;
      case '115':
        return Icons.health_and_safety_outlined;
      default:
        return Icons.phone_in_talk_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final contacts = context.watch<EmergencyProvider>().contacts;

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'SOS Darurat',
          style: TextStyle(
            color: AppTheme.navy,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        iconTheme: const IconThemeData(color: AppTheme.navy),
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildEmergencyHeader(),

                  const SizedBox(height: 26),

                  const Text(
                    'Kontak Bantuan',
                    style: TextStyle(
                      color: AppTheme.navy,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Pilih layanan sesuai kebutuhan darurat Anda.',
                    style: TextStyle(
                      color: AppTheme.mediumGrey,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (contacts.isEmpty)
                    _buildEmptyState()
                  else
                    ...contacts.map(
                      (contact) => Padding(
                        padding: const EdgeInsets.only(bottom: 13),
                        child: _EmergencyContactCard(
                          contact: contact,
                          icon: _getServiceIcon(contact.id),
                          onCall: () => _launchPhoneDialer(
                            context,
                            contact,
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 8),

                  _buildInformationCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryRed,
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
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.sos_rounded,
                  color: Colors.white,
                  size: 29,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'LAYANAN DARURAT',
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
          const SizedBox(height: 19),
          const Text(
            'Butuh Bantuan Segera?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih kontak bantuan yang sesuai dengan kondisi '
            'darurat. Pastikan Anda menyampaikan lokasi dan '
            'situasi dengan jelas.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderGrey),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.contact_phone_outlined,
            color: AppTheme.mediumGrey,
            size: 38,
          ),
          SizedBox(height: 12),
          Text(
            'Kontak belum tersedia',
            style: TextStyle(
              color: AppTheme.navy,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Belum ada kontak darurat yang dapat ditampilkan.',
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

  Widget _buildInformationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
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
            size: 21,
          ),
          SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Informasi Penting',
                  style: TextStyle(
                    color: AppTheme.navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Ketersediaan nomor layanan darurat dapat '
                  'berbeda di setiap daerah. Pastikan nomor '
                  'yang digunakan merupakan nomor resmi '
                  'yang berlaku di wilayah Anda. Tombol '
                  'hubungi hanya membuka aplikasi telepon '
                  'dan tidak melakukan panggilan otomatis.',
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

class _EmergencyContactCard extends StatelessWidget {
  final EmergencyContactModel contact;
  final IconData icon;
  final VoidCallback onCall;

  const _EmergencyContactCard({
    required this.contact,
    required this.icon,
    required this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    final isPrimary = contact.isPrimary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPrimary
              ? AppTheme.primaryRed.withValues(alpha: 0.4)
              : AppTheme.borderGrey,
          width: isPrimary ? 1.3 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isPrimary
                      ? AppTheme.primaryRed.withValues(alpha: 0.10)
                      : AppTheme.lightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isPrimary
                      ? AppTheme.primaryRed
                      : AppTheme.navy,
                  size: 25,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 7,
                      runSpacing: 5,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          contact.name,
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (isPrimary)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryRed.withValues(
                                alpha: 0.10,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'UTAMA',
                              style: TextStyle(
                                color: AppTheme.primaryRed,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      contact.description,
                      style: const TextStyle(
                        color: AppTheme.mediumGrey,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_outlined,
                          color: AppTheme.primaryRed,
                          size: 16,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          contact.phone,
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onCall,
              icon: const Icon(Icons.call_rounded, size: 18),
              label: const Text(
                'Hubungi Sekarang',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isPrimary
                    ? AppTheme.primaryRed
                    : AppTheme.navy,
                foregroundColor: AppTheme.white,
                elevation: 0,
                minimumSize: const Size(double.infinity, 46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
