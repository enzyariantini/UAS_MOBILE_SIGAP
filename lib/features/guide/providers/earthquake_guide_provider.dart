import 'package:flutter/material.dart';

import '../models/earthquake_guide_model.dart';
import '../repositories/earthquake_guide_repository.dart';

class EarthquakeGuideProvider extends ChangeNotifier {
  final EarthquakeGuideRepository _repository;

  EarthquakeGuideProvider(this._repository);

  GuidePhaseType? _selectedPhase;

  GuidePhaseType? get selectedPhase => _selectedPhase;

  List<EarthquakeGuideSection> get allSections => _repository.getGuideSections();

  List<EarthquakeGuideSection> get filteredSections {
    if (_selectedPhase == null) {
      return allSections;
    }
    return allSections
        .where((section) => section.phase == _selectedPhase)
        .toList();
  }

  void selectPhase(GuidePhaseType? phase) {
    if (_selectedPhase == phase) return;
    _selectedPhase = phase;
    notifyListeners();
  }
}
