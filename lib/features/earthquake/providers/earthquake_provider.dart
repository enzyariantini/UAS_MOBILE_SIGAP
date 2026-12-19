
import 'package:flutter/material.dart';

import '../models/earthquake_model.dart';
import '../repositories/earthquake_repository.dart';

class EarthquakeProvider extends ChangeNotifier {
  final EarthquakeRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;

  // State khusus informasi gempa terbaru BMKG.
  bool _isLoadingLatestBmkg = false;
  String? _latestBmkgErrorMessage;
  EarthquakeModel? _latestBmkgEarthquake;

  EarthquakeProvider(this._repository);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isLoadingLatestBmkg => _isLoadingLatestBmkg;

  String? get latestBmkgErrorMessage => _latestBmkgErrorMessage;

  EarthquakeModel? get latestBmkgEarthquake => _latestBmkgEarthquake;

  List<EarthquakeModel> get earthquakes {
    return _repository.getEarthquakes();
  }

  EarthquakeModel? getEarthquakeById(String id) {
    return _repository.getEarthquakeById(id);
  }

  /// Memuat daftar gempa lokal.
  Future<void> loadEarthquakes() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.fetchEarthquakes();
    } on EarthquakeRepositoryException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage =
          'Terjadi kesalahan saat memuat informasi gempa. Silakan coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mengambil satu informasi gempa terbaru langsung dari BMKG.
  Future<void> loadLatestBmkgEarthquake() async {
    if (_isLoadingLatestBmkg) return;

    _isLoadingLatestBmkg = true;
    _latestBmkgErrorMessage = null;
    notifyListeners();

    try {
      final earthquake =
          await _repository.fetchLatestBmkgEarthquake();

      _latestBmkgEarthquake = earthquake;
      _latestBmkgErrorMessage = null;
    } on EarthquakeRepositoryException catch (error) {
      _latestBmkgErrorMessage = error.message;
    } catch (_) {
      _latestBmkgErrorMessage =
          'Gagal memuat informasi gempa terbaru dari BMKG.';
    } finally {
      _isLoadingLatestBmkg = false;
      notifyListeners();
    }
  }

  void addEarthquake(EarthquakeModel earthquake) {
    _repository.addEarthquake(earthquake);
    _errorMessage = null;
    notifyListeners();
  }

  bool updateEarthquake(EarthquakeModel earthquake) {
    final isUpdated = _repository.updateEarthquake(earthquake);

    if (isUpdated) {
      _errorMessage = null;
      notifyListeners();
    }

    return isUpdated;
  }

  bool deleteEarthquake(String id) {
    final isDeleted = _repository.deleteEarthquake(id);

    if (isDeleted) {
      notifyListeners();
    }

    return isDeleted;
  }
}
