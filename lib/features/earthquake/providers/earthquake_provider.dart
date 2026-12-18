import 'package:flutter/material.dart';

import '../models/earthquake_model.dart';
import '../repositories/earthquake_repository.dart';

class EarthquakeProvider extends ChangeNotifier {
  final EarthquakeRepository _repository;

  EarthquakeProvider(this._repository);

  List<EarthquakeModel> get earthquakes {
    return _repository.getEarthquakes();
  }

  EarthquakeModel? getEarthquakeById(String id) {
    return _repository.getEarthquakeById(id);
  }

  void addEarthquake(EarthquakeModel earthquake) {
    _repository.addEarthquake(earthquake);
    notifyListeners();
  }

  bool updateEarthquake(EarthquakeModel earthquake) {
    final isUpdated = _repository.updateEarthquake(earthquake);
    if (isUpdated) {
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