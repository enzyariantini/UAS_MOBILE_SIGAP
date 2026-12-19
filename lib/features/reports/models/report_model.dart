
import 'dart:typed_data';

class ReportModel {
  final String id;
  final String reporterName;
  final String location;
  final String dateTime;
  final String condition;
  final String description;
  final String status;

  // Data GPS
  final double? latitude;
  final double? longitude;

  // Data foto
  final Uint8List? photoBytes;

  ReportModel({
    required this.id,
    required this.reporterName,
    required this.location,
    required this.dateTime,
    required this.condition,
    required this.description,
    this.status = 'Menunggu Verifikasi',
    this.latitude,
    this.longitude,
    this.photoBytes,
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
      latitude: latitude,
      longitude: longitude,
      photoBytes: photoBytes,
    );
  }
}
