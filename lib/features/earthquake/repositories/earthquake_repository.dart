import '../models/earthquake_model.dart';

class EarthquakeRepository {
  final List<EarthquakeModel> _earthquakes = [
    const EarthquakeModel(
      id: '1',
      location: 'Wilayah A',
      region: 'Data simulasi',
      magnitude: 4.2,
      depth: 10,
      dateTime: '18 Desember 2026, 10:30 WITA',
      description: 'Contoh informasi kejadian gempa untuk demonstrasi aplikasi SIGAP.',
      impact: 'Dampak belum tersedia karena data ini merupakan simulasi.',
      source: 'Data Simulasi',
    ),
    const EarthquakeModel(
      id: '2',
      location: 'Wilayah B',
      region: 'Data simulasi',
      magnitude: 3.5,
      depth: 15,
      dateTime: '17 Desember 2026, 08:15 WITA',
      description: 'Contoh informasi gempa untuk menguji tampilan daftar dan detail.',
      impact: 'Dampak belum tersedia karena data ini merupakan simulasi.',
      source: 'Data Simulasi',
    ),
  ];

  List<EarthquakeModel> getEarthquakes() {
    return List.unmodifiable(_earthquakes);
  }

  EarthquakeModel? getEarthquakeById(String id) {
    try {
      return _earthquakes.firstWhere((earthquake) => earthquake.id == id);
    } catch (_) {
      return null;
    }
  }
}