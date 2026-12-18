import '../models/emergency_contact_model.dart';

class EmergencyRepository {
  // Daftar nomor layanan darurat nasional sebagai referensi awal.
  // Ketersediaan tiap nomor dapat berbeda antarwilayah dan perlu diverifikasi
  // sesuai cakupan layanan resmi di daerah pengguna.
  final List<EmergencyContactModel> _contacts = const [
    EmergencyContactModel(
      id: '112',
      name: 'Panggilan Darurat',
      description:
          'Layanan panggilan darurat terpadu. Ketersediaan dapat berbeda di '
          'setiap wilayah; pastikan layanan aktif di daerah Anda.',
      phone: '112',
      isPrimary: true,
    ),
    EmergencyContactModel(
      id: '110',
      name: 'Kepolisian',
      description:
          'Bantuan keamanan, ketertiban, dan penanganan situasi darurat oleh '
          'kepolisian sesuai cakupan wilayah.',
      phone: '110',
    ),
    EmergencyContactModel(
      id: '119',
      name: 'Ambulans',
      description:
          'Layanan ambulans dan kegawatdaruratan medis. Pastikan ketersediaan '
          'layanan 119 atau nomor medis setempat di daerah Anda.',
      phone: '119',
    ),
    EmergencyContactModel(
      id: '113',
      name: 'Pemadam Kebakaran',
      description:
          'Bantuan pemadaman kebakaran dan penyelamatan darurat. Cakupan nomor '
          'dapat berbeda pada beberapa wilayah.',
      phone: '113',
    ),
    EmergencyContactModel(
      id: '115',
      name: 'Basarnas',
      description:
          'Layanan pencarian dan pertolongan (SAR) pada kondisi darurat atau '
          'bencana sesuai ketersediaan layanan wilayah.',
      phone: '115',
    ),
  ];

  List<EmergencyContactModel> getEmergencyContacts() {
    return List.unmodifiable(_contacts);
  }
}
