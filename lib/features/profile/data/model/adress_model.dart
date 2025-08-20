class AdressModel {
  final int? id;
  final String line1;
  final String line2;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isPrimary;
  final int? user;

  AdressModel({
    this.id,
    required this.line1,
    required this.line2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    required this.isPrimary,
    this.user,
  });
  factory AdressModel.fromJson(Map<String, dynamic> json) {
    return AdressModel(
      id: json['id'],
      line1: json['line1'] ?? '',
      line2: json['line2'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      postalCode: json['postal_code'] ?? '',
      country: json['country'] ?? '',
      isPrimary: json['is_primary'] ?? false,
      user: json['user'],
    );
  }
  Map<String, dynamic> toJson() => {
    'line1': line1,
    'line2': line2,
    'city': city,
    'state': state,
    'postal_code': postalCode,
    'country': country,
    'is_primary': isPrimary,
  };
}
