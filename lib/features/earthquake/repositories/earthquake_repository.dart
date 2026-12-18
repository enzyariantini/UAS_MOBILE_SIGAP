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

  void addEarthquake(EarthquakeModel earthquake) {
    _earthquakes.insert(0, earthquake);
  }

  bool updateEarthquake(EarthquakeModel updatedEarthquake) {
    final index = _earthquakes.indexWhere(
      (earthquake) => earthquake.id == updatedEarthquake.id,
    );
    if (index == -1) return false;
    _earthquakes[index] = updatedEarthquake;
    return true;
  }

  bool deleteEarthquake(String id) {
    final initialLength = _earthquakes.length;
    _earthquakes.removeWhere((earthquake) => earthquake.id == id);
    return _earthquakes.length < initialLength;
  }
}