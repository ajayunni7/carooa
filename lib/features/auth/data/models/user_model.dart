class UserModel {
  final int id;
  final String username;
  final String email;
  final String phone;
  final String? profileImage;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.phone,
    this.profileImage,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawPhone = (json['phone_number'] ?? json['phone'])?.toString().trim();

    return UserModel(
      id: json['id'] ?? 0,
      username: json['username']?.toString().trim() ?? '',
      email: json['email']?.toString().trim() ?? '',
      phone: rawPhone ?? '',
      profileImage: json['profile_image']?.toString().trim(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'phone': phone,
      'phone_number': phone,
      'profile_image': profileImage,
    };
  }

  @override
  String toString() {
    return 'UserModel(id: $id, username: "$username", email: "$email", phone: "$phone", profileImage: "$profileImage")';
  }

  UserModel copyWith({
    int? id,
    String? username,
    String? email,
    String? phone,
    String? profileImage,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
    );
  }
}
