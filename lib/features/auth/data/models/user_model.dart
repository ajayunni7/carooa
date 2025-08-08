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

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      username: json['username']?.toString().trim() ?? '',
      email: json['email']?.toString().trim() ?? '',
      phone: json['phone_number']?.toString().trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'username': username, 'email': email, 'phone': phone};
  }

  @override
  String toString() {
    return 'UserModel(id: $id, username: "$username", email: "$email", phone: "$phone")';
  }

  UserModel copyWith({
    int? id,
    String? username,
    String? email,
    String? phone,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }
}
