import 'package:flutter/material.dart';

import '../models/emergency_contact_model.dart';
import '../repositories/emergency_repository.dart';

class EmergencyProvider extends ChangeNotifier {
  final EmergencyRepository _repository;

  EmergencyProvider(this._repository);

  List<EmergencyContactModel> get contacts =>
      _repository.getEmergencyContacts();
}
