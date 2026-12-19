import '../models/earthquake_model.dart';
import '../services/bmkg_earthquake_service.dart';

class EarthquakeRepositoryException implements Exception {
  final String message;

  const EarthquakeRepositoryException(this.message);

  @override
  String toString() => message;
}

class EarthquakeRepository {
  final BmkgEarthquakeService? bmkgService;

  EarthquakeRepository({this.bmkgService});

  final List<EarthquakeModel> _earthquakes = [
    const EarthquakeModel(
      id: '1',
      location: 'Wilayah A',
      region: 'Data simulasi',
      magnitude: 4.2,
      depth: 10,
      dateTime: '18 Desember 2026, 10:30 WITA',
      description:
          'Contoh informasi kejadian gempa untuk demonstrasi aplikasi SIGAP.',
      impact: 'Dampak belum tersedia karena data ini merupakan simulasi.',
      source: 'Data Simulasi',
      tsunamiPotential: 'Tidak berpotensi tsunami (simulasi)',
    ),
    const EarthquakeModel(
      id: '2',
      location: 'Wilayah B',
      region: 'Data simulasi',
      magnitude: 3.5,
      depth: 15,
      dateTime: '17 Desember 2026, 08:15 WITA',
      description:
          'Contoh informasi gempa untuk menguji tampilan daftar dan detail.',
      impact: 'Dampak belum tersedia karena data ini merupakan simulasi.',
      source: 'Data Simulasi',
    ),
  ];

  /// Mengembalikan daftar gempa terurut dari yang terbaru di atas.
  List<EarthquakeModel> getEarthquakes() {
    final sorted = List<EarthquakeModel>.from(_earthquakes);
    sorted.sort((a, b) {
      final dateA = a.parsedDateTime;
      final dateB = b.parsedDateTime;

      if (dateA != null && dateB != null) {
        return dateB.compareTo(dateA);
      }
      if (dateA != null) return -1;
      if (dateB != null) return 1;
      return 0;
    });
    return List.unmodifiable(sorted);
  }

  /// Pengambilan data asinkron yang mempertahankan data lokal/CRUD Admin.
  /// Exception tidak ditelan diam-diam agar Provider dan UI dapat menampilkan
  /// pesan error dan tombol retry dengan jelas.
  Future<List<EarthquakeModel>> fetchEarthquakes() async {
    try {
      return getEarthquakes();
    } on EarthquakeRepositoryException {
      rethrow;
    } catch (error) {
      throw EarthquakeRepositoryException(
        'Gagal memuat data informasi gempa: $error',
      );
    }
  }

  /// Mengambil 1 gempa terbaru resmi dari BMKG (`autogempa.json`).
  Future<EarthquakeModel> fetchLatestBmkgEarthquake() async {
    final service = bmkgService ?? BmkgEarthquakeService();
    final shouldDispose = bmkgService == null;
    try {
      return await service.fetchLatestEarthquake();
    } on BmkgServiceException catch (error) {
      throw EarthquakeRepositoryException(error.message);
    } catch (error) {
      throw EarthquakeRepositoryException(
        'Gagal memuat gempa terbaru BMKG: $error',
      );
    } finally {
      if (shouldDispose) {
        service.dispose();
      }
    }
  }

  /// Mengambil daftar gempa dirasakan resmi dari BMKG (`gempadirasakan.json`).
  Future<List<EarthquakeModel>> fetchFeltBmkgEarthquakes() async {
    final service = bmkgService ?? BmkgEarthquakeService();
    final shouldDispose = bmkgService == null;
    try {
      return await service.fetchFeltEarthquakes();
    } on BmkgServiceException catch (error) {
      throw EarthquakeRepositoryException(error.message);
    } catch (error) {
      throw EarthquakeRepositoryException(
        'Gagal memuat daftar gempa dirasakan BMKG: $error',
      );
    } finally {
      if (shouldDispose) {
        service.dispose();
      }
    }
  }

  /// Menggabungkan gempa terbaru dan gempa dirasakan BMKG tanpa duplikasi ID,
  /// terurut dari waktu kejadian terbaru di bagian atas.
  Future<List<EarthquakeModel>> fetchBmkgEarthquakes() async {
    final service = bmkgService ?? BmkgEarthquakeService();
    final shouldDispose = bmkgService == null;
    try {
      final latest = await service.fetchLatestEarthquake();
      final felt = await service.fetchFeltEarthquakes();

      final byId = <String, EarthquakeModel>{
        latest.id: latest,
      };
      for (final item in felt) {
        byId.putIfAbsent(item.id, () => item);
      }

      final combined = byId.values.toList();
      combined.sort((a, b) {
        final dateA = a.sortDateTime;
        final dateB = b.sortDateTime;
        if (dateA != null && dateB != null) {
          return dateB.compareTo(dateA);
        }
        if (dateA != null) return -1;
        if (dateB != null) return 1;
        return 0;
      });
      return List.unmodifiable(combined);
    } on BmkgServiceException catch (error) {
      throw EarthquakeRepositoryException(error.message);
    } catch (error) {
      throw EarthquakeRepositoryException(
        'Gagal memuat data informasi gempa BMKG: $error',
      );
    } finally {
      if (shouldDispose) {
        service.dispose();
      }
    }
  }

  EarthquakeModel? getEarthquakeById(String id) {
    for (final earthquake in _earthquakes) {
      if (earthquake.id == id) {
        return earthquake;
      }
    }
    return null;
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
