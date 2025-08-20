class CompatibleVehicle {
  final int id;
  final String make;
  final String model;
  final String variant;
  final int year;

  CompatibleVehicle({
    required this.id,
    required this.make,
    required this.model,
    required this.variant,
    required this.year,
  });

  factory CompatibleVehicle.fromJson(Map<String, dynamic> json) {
    return CompatibleVehicle(
      id: json['id'],
      make: json['make'],
      model: json['model'],
      variant: json['variant'],
      year: json['year'],
    );
  }
}
