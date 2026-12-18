class EvacuationLocationModel {
  final String id;
  final String name;
  final String address;
  final String description;
  final String facilities;
  final int capacity;
  final double latitude;
  final double longitude;

  const EvacuationLocationModel({
    required this.id,
    required this.name,
    required this.address,
    required this.description,
    required this.facilities,
    required this.capacity,
    required this.latitude,
    required this.longitude,
  });
}
