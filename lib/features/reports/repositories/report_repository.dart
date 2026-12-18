
import '../models/report_model.dart';

class ReportRepository {
  final List<ReportModel> _reports = [];

  List<ReportModel> getReports() {
    return List.unmodifiable(_reports);
  }

  void addReport(ReportModel report) {
    _reports.insert(0, report);
  }
}
