class ReportModel {
  final String id;
  final String reporterName;
  final String location;
  final String dateTime;
  final String condition;
  final String description;
  final String status;

  ReportModel({
    required this.id,
    required this.reporterName,
    required this.location,
    required this.dateTime,
    required this.condition,
    required this.description,
    this.status = 'Menunggu Verifikasi',
  });

  ReportModel copyWith({
    String? status,
  }) {
    return ReportModel(
      id: id,
      reporterName: reporterName,
      location: location,
      dateTime: dateTime,
      condition: condition,
      description: description,
      status: status ?? this.status,
    );
  }
}