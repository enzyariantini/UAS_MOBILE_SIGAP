import 'package:flutter/material.dart';

import '../models/report_model.dart';
import '../repositories/report_repository.dart';

class ReportProvider extends ChangeNotifier {
  final ReportRepository _repository;

  ReportProvider(this._repository);

  List<ReportModel> get reports => _repository.getReports();

  void addReport(ReportModel report) {
    _repository.addReport(report);
    notifyListeners();
  }

  bool updateReportStatus({
    required String id,
    required String status,
  }) {
    final updated = _repository.updateReportStatus(
      id: id,
      status: status,
    );

    if (updated) {
      notifyListeners();
    }

    return updated;
  }
}