import 'package:flutter/material.dart';

import '../models/earthquake_model.dart';
import '../repositories/earthquake_repository.dart';

class EarthquakeProvider extends ChangeNotifier {
  final EarthquakeRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;

  EarthquakeProvider(this._repository);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<EarthquakeModel> get earthquakes {
    return _repository.getEarthquakes();
  }

  EarthquakeModel? getEarthquakeById(String id) {
    return _repository.getEarthquakeById(id);
  }

  /// Memuat ulang daftar gempa dari repository dengan pengelolaan state
  /// loading dan error agar UI dapat menampilkan indikator dan tombol retry.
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
