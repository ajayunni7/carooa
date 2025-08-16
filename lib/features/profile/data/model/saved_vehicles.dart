class SavedVehicle {
  final int id;
  final int variantId;
  final String make;
  final String model;
  final String variant;
  final int year;

  SavedVehicle({
    required this.id,
    required this.variantId,
    required this.make,
    required this.model,
    required this.variant,
    required this.year,
  });

  factory SavedVehicle.fromJson(Map<String, dynamic> json) {
    final vehicleVariant = json['vehicle_variant'];
    final make = vehicleVariant['make']['name'];
    final model = vehicleVariant['model']['name'];
    final variant = vehicleVariant['variant'];
    final year = vehicleVariant['year'];

    return SavedVehicle(
      id: json['id'],
      variantId: json['vehicle_variant_id'],
      make: make,
      model: model,
      variant: variant,
      year: year,
    );
  }
}
