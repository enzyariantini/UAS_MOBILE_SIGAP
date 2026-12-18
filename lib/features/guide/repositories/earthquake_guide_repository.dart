import '../models/earthquake_guide_model.dart';

class EarthquakeGuideRepository {
  final List<EarthquakeGuideSection> _sections = const [
    EarthquakeGuideSection(
      id: 'before',
      phase: GuidePhaseType.before,
      title: 'Sebelum Gempa',
      subtitle: 'Langkah persiapan untuk mengurangi risiko sebelum gempa terjadi.',
      steps: [
        EarthquakeGuideStep(
          title: 'Siapkan Tas Siaga Bencana',
          description:
              'Sediakan air minum, makanan tahan lama, obat-obatan P3K, senter, baterai cadangan, peluit, masker, serta salinan dokumen penting di tempat yang mudah dijangkau.',
        ),
        EarthquakeGuideStep(
          title: 'Kenali Jalur Evakuasi',
          description:
              'Pelajari rute keluar tercepat dan teraman di rumah, sekolah, maupun tempat kerja serta pastikan jalur tidak terhalang barang.',
        ),
        EarthquakeGuideStep(
          title: 'Amankan Perabotan Rumah',
          description:
              'Tambatkan lemari atau rak tinggi ke dinding, letakkan benda berat di bagian bawah, dan jauhkan benda mudah pecah dari tempat tidur.',
        ),
        EarthquakeGuideStep(
          title: 'Ketahui Titik Kumpul Aman',
          description:
              'Tentukan titik kumpul terbuka bersama keluarga yang jauh dari bangunan tinggi, tiang listrik, papan reklame, dan pohon besar.',
        ),
      ],
    ),
    EarthquakeGuideSection(
      id: 'during',
      phase: GuidePhaseType.during,
      title: 'Saat Gempa',
      subtitle: 'Tindakan cepat untuk melindungi diri selama guncangan berlangsung.',
      steps: [
        EarthquakeGuideStep(
          title: 'Tetap Tenang dan Jangan Panik',
          description:
              'Jaga ketenangan agar dapat berpikir jernih dan segera mengambil langkah perlindungan yang tepat.',
        ),
        EarthquakeGuideStep(
          title: 'Berlindung di Bawah Meja yang Kokoh',
          description:
              'Merunduk, berlindung di bawah meja yang kuat, dan berpegangan pada kaki meja hingga guncangan benar-benar berhenti.',
        ),
        EarthquakeGuideStep(
          title: 'Lindungi Kepala dan Leher',
          description:
              'Jika tidak berada di dekat meja, lindungi kepala dan leher menggunakan kedua lengan, bantal, atau tas di dekat dinding bagian dalam.',
        ),
        EarthquakeGuideStep(
          title: 'Jauhi Kaca dan Benda Mudah Jatuh',
          description:
              'Hindari jendela kaca, cermin, lemari, lampu gantung, serta area yang berpotensi tertimpa puing bangunan.',
        ),
        EarthquakeGuideStep(
          title: 'Jangan Menggunakan Lift',
          description:
              'Jangan memakai lift saat gempa terjadi karena listrik dapat padam sewaktu-waktu. Gunakan tangga darurat setelah guncangan mereda.',
        ),
      ],
    ),
    EarthquakeGuideSection(
      id: 'after',
      phase: GuidePhaseType.after,
      title: 'Setelah Gempa',
      subtitle: 'Langkah aman setelah guncangan berhenti untuk mencegah bahaya lanjutan.',
      steps: [
        EarthquakeGuideStep(
          title: 'Periksa Kondisi Diri dan Sekitar',
          description:
              'Pastikan Anda dan orang di sekitar tidak terluka, berikan pertolongan pertama bila diperlukan, serta cek potensi kebocoran gas atau korsleting listrik.',
        ),
        EarthquakeGuideStep(
          title: 'Keluar dengan Tertib Jika Aman',
          description:
              'Segera keluar dari bangunan melalui tangga menuju titik kumpul terbuka secara tertib tanpa berdesakan.',
        ),
        EarthquakeGuideStep(
          title: 'Waspadai Gempa Susulan',
          description:
              'Tetap berada di area terbuka yang aman dan hindari memasuki bangunan yang tampak retak atau mengalami kerusakan struktur.',
        ),
        EarthquakeGuideStep(
          title: 'Ikuti Informasi Resmi',
          description:
              'Pantau informasi dan arahan resmi dari BMKG, BNPB, atau BPBD setempat dan hindari menyebarkan kabar yang belum terverifikasi.',
        ),
      ],
    ),
  ];

  List<EarthquakeGuideSection> getGuideSections() {
    return List.unmodifiable(_sections);
  }
}
