
import '../models/earthquake_guide_model.dart';

class EarthquakeGuideRepository {
  final List<EarthquakeGuideSection> _sections = const [
    // ==========================================
    // TAHAP 1: SEBELUM GEMPA
    // ==========================================
    EarthquakeGuideSection(
      id: 'before',
      phase: GuidePhaseType.before,
      title: 'Sebelum Gempa',
      subtitle:
          'Langkah persiapan untuk mengurangi risiko sebelum gempa terjadi.',
      steps: [
        EarthquakeGuideStep(
          title: 'Siapkan Tas Siaga Bencana',
          description:
              'Sediakan air minum, makanan tahan lama, obat-obatan P3K, '
              'senter, baterai cadangan, peluit, masker, serta salinan '
              'dokumen penting di tempat yang mudah dijangkau.',
        ),
        EarthquakeGuideStep(
          title: 'Kenali Jalur Evakuasi',
          description:
              'Pelajari rute keluar tercepat dan teraman di rumah, sekolah, '
              'maupun tempat kerja serta pastikan jalur tidak terhalang barang.',
        ),
        EarthquakeGuideStep(
          title: 'Amankan Perabotan Rumah',
          description:
              'Tambatkan lemari atau rak tinggi ke dinding, letakkan benda '
              'berat di bagian bawah, dan jauhkan benda mudah pecah dari '
              'tempat tidur.',
        ),
        EarthquakeGuideStep(
          title: 'Ketahui Titik Kumpul Aman',
          description:
              'Tentukan titik kumpul terbuka bersama keluarga yang jauh '
              'dari bangunan tinggi, tiang listrik, papan reklame, dan '
              'pohon besar.',
        ),
        EarthquakeGuideStep(
          title: 'Buat Rencana Komunikasi Keluarga',
          description:
              'Sepakati cara menghubungi anggota keluarga jika terpisah '
              'saat bencana. Tentukan satu orang yang dapat dihubungi '
              'sebagai kontak keluarga di luar daerah.',
        ),
      ],
    ),

    // ==========================================
    // TAHAP 2: SAAT GEMPA
    // ==========================================
    EarthquakeGuideSection(
      id: 'during',
      phase: GuidePhaseType.during,
      title: 'Saat Gempa',
      subtitle:
          'Tindakan cepat untuk melindungi diri selama guncangan berlangsung.',
      steps: [
        EarthquakeGuideStep(
          title: 'Tetap Tenang dan Jangan Panik',
          description:
              'Jaga ketenangan agar dapat berpikir jernih dan segera '
              'mengambil langkah perlindungan yang tepat.',
        ),
        EarthquakeGuideStep(
          title: 'Berlindung di Bawah Meja yang Kokoh',
          description:
              'Merunduk, berlindung di bawah meja yang kuat, dan '
              'berpegangan pada kaki meja hingga guncangan benar-benar '
              'berhenti.',
        ),
        EarthquakeGuideStep(
          title: 'Lindungi Kepala dan Leher',
          description:
              'Jika tidak berada di dekat meja, lindungi kepala dan leher '
              'menggunakan kedua lengan, bantal, atau tas. Jika memungkinkan, '
              'berlindung di dekat bagian dalam bangunan dan jauhi jendela.',
        ),
        EarthquakeGuideStep(
          title: 'Jauhi Kaca dan Benda Mudah Jatuh',
          description:
              'Hindari jendela kaca, cermin, lemari, lampu gantung, serta '
              'area yang berpotensi tertimpa benda atau puing bangunan.',
        ),
        EarthquakeGuideStep(
          title: 'Jangan Menggunakan Lift',
          description:
              'Jangan menggunakan lift selama gempa berlangsung. Tetap '
              'berlindung sampai guncangan berhenti. Jika perlu melakukan '
              'evakuasi, gunakan tangga setelah memastikan jalurnya aman.',
        ),
        EarthquakeGuideStep(
          title: 'Jika Berada di Luar Ruangan',
          description:
              'Segera menjauh dari bangunan, tiang listrik, pohon besar, '
              'jembatan, dan papan reklame. Cari tempat terbuka yang aman '
              'dan lindungi kepala hingga guncangan berhenti.',
        ),
        EarthquakeGuideStep(
          title: 'Jika Sedang Berkendara',
          description:
              'Kurangi kecepatan secara bertahap, menepi di tempat yang '
              'aman, dan berhenti. Hindari berhenti di bawah jembatan, '
              'terowongan, pohon besar, atau jaringan listrik. Tetap '
              'berada di dalam kendaraan sampai guncangan berhenti.',
        ),
      ],
    ),

    // ==========================================
    // TAHAP 3: SETELAH GEMPA
    // ==========================================
    EarthquakeGuideSection(
      id: 'after',
      phase: GuidePhaseType.after,
      title: 'Setelah Gempa',
      subtitle:
          'Langkah aman setelah guncangan berhenti untuk mencegah bahaya lanjutan.',
      steps: [
        EarthquakeGuideStep(
          title: 'Periksa Kondisi Diri dan Sekitar',
          description:
              'Pastikan Anda dan orang di sekitar tidak terluka. Berikan '
              'pertolongan pertama jika diperlukan. Jika mencium bau gas '
              'atau menduga terjadi kebocoran, segera menjauh dan jangan '
              'menyalakan atau mematikan sakelar listrik.',
        ),
        EarthquakeGuideStep(
          title: 'Keluar dengan Tertib Jika Aman',
          description:
              'Jika bangunan mengalami kerusakan atau terdapat arahan '
              'evakuasi, keluar dengan tertib melalui tangga menuju titik '
              'kumpul terbuka yang aman. Jangan menggunakan lift dan '
              'hindari bagian bangunan yang rusak.',
        ),
        EarthquakeGuideStep(
          title: 'Waspadai Gempa Susulan',
          description:
              'Tetap berada di area terbuka yang aman dan waspadai '
              'guncangan susulan. Jangan memasuki bangunan yang tampak '
              'retak atau mengalami kerusakan struktur sebelum dinyatakan aman.',
        ),
        EarthquakeGuideStep(
          title: 'Ikuti Informasi Resmi',
          description:
              'Pantau informasi dan arahan resmi dari BMKG, BNPB, atau '
              'BPBD setempat. Gunakan sumber informasi terpercaya dan '
              'hindari menyebarkan kabar yang belum terverifikasi.',
        ),
        EarthquakeGuideStep(
          title: 'Waspadai Potensi Tsunami',
          description:
              'Jika berada di wilayah pesisir dan merasakan gempa kuat '
              'atau berlangsung lama, segera menjauh dari pantai dan '
              'menuju tempat tinggi atau jalur evakuasi tsunami. Jangan '
              'menunggu peringatan resmi jika tanda bahaya alam sudah dirasakan.',
        ),
        EarthquakeGuideStep(
          title: 'Bantu Orang yang Membutuhkan Pertolongan',
          description:
              'Bantu anak-anak, lansia, penyandang disabilitas, dan orang '
              'yang terluka jika situasi memungkinkan. Hubungi petugas '
              'darurat untuk mendapatkan bantuan medis atau evakuasi.',
        ),
      ],
    ),
  ];

  List<EarthquakeGuideSection> getGuideSections() {
    return List.unmodifiable(_sections);
  }
}
