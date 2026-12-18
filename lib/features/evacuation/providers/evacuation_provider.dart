import 'package:flutter/material.dart';

import '../models/evacuation_location_model.dart';
import '../repositories/evacuation_repository.dart';

class EvacuationProvider extends ChangeNotifier {
  final EvacuationRepository _repository;

  EvacuationProvider(this._repository);

  List<EvacuationLocationModel> get locations {
    return _repository.getLocations();
  }

  EvacuationLocationModel? getLocationById(String id) {
    return _repository.getLocationById(id);
  }

  void addLocation(EvacuationLocationModel location) {
    _repository.addLocation(location);
    notifyListeners();
  }

  bool updateLocation(EvacuationLocationModel location) {
    final isUpdated = _repository.updateLocation(location);

    if (isUpdated) {
      notifyListeners();
    }

    return isUpdated;
  }

  bool deleteLocation(String id) {
    final isDeleted = _repository.deleteLocation(id);

    if (isDeleted) {
      notifyListeners();
    }

    return isDeleted;
  }
}
