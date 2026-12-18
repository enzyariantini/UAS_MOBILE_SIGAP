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
}