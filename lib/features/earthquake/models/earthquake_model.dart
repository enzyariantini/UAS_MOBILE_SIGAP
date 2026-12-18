
class EarthquakeModel {
  final String id;
  final String location;
  final String region;
  final double magnitude;
  final double depth;
  final String dateTime;
  final String description;
  final String impact;
  final String source;

  const EarthquakeModel({
    required this.id,
    required this.location,
    required this.region,
    required this.magnitude,
    required this.depth,
    required this.dateTime,
    required this.description,
    required this.impact,
    required this.source,
  });
}
