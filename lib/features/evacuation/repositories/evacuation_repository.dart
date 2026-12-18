import '../models/evacuation_location_model.dart';

class EvacuationRepository {
  final List<EvacuationLocationModel> _locations = [];

  List<EvacuationLocationModel> getLocations() {
    return List.unmodifiable(_locations);
  }

  EvacuationLocationModel? getLocationById(String id) {
    try {
      return _locations.firstWhere((location) => location.id == id);
    } catch (_) {
      return null;
    }
  }

  void addLocation(EvacuationLocationModel location) {
    _locations.insert(0, location);
  }

  bool updateLocation(EvacuationLocationModel updatedLocation) {
    final index = _locations.indexWhere(
      (location) => location.id == updatedLocation.id,
    );

    if (index == -1) return false;

    _locations[index] = updatedLocation;
    return true;
  }

  bool deleteLocation(String id) {
    final initialLength = _locations.length;
    _locations.removeWhere((location) => location.id == id);
    return _locations.length < initialLength;
  }
}
