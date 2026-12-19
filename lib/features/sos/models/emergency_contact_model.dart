class EmergencyContactModel {
  final String id;
  final String name;
  final String description;
  final String phone;
  final bool isPrimary;

  const EmergencyContactModel({
    required this.id,
    required this.name,
    required this.description,
    required this.phone,
    this.isPrimary = false,
  });
}
