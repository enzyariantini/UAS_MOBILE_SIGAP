import '../models/report_model.dart';

class ReportRepository {
  final List<ReportModel> _reports = [];

  List<ReportModel> getReports() {
    return List.unmodifiable(_reports);
  }

  void addReport(ReportModel report) {
    _reports.insert(0, report);
  }

  bool updateReportStatus({
    required String id,
    required String status,
  }) {
    final index = _reports.indexWhere((report) => report.id == id);

    if (index == -1) {
      return false;
    }

    _reports[index] = _reports[index].copyWith(
      status: status,
    );

    return true;
  }
}