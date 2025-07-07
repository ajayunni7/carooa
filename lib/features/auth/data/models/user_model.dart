// in lib/features/auth/models/user_model.dart
class UserModel {
  final int id;
  final String username;
  final String email;
  final String phone;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.phone,
  });

  // From JSON factory
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      username: json['username'].toString(),
      email: json['email'].toString(),
      phone: json['phone'].toString(),
    );
  }
}
