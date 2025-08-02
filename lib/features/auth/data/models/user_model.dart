import 'package:flutter/material.dart';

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
    debugPrint('🔍 UserModel.fromJson called');
    debugPrint('🔍 Raw JSON: $json');
    debugPrint('🔍 JSON keys: ${json.keys.toList()}');

    // Enhanced phone field detection
    String phone = _extractPhoneNumber(json);
    int id = _extractId(json);
    String username = _extractUsername(json);
    String email = _extractEmail(json);

    debugPrint('✅ Extracted values:');
    debugPrint('  - ID: $id');
    debugPrint('  - Username: "$username"');
    debugPrint('  - Email: "$email"');
    debugPrint('  - Phone: "$phone"');

    return UserModel(id: id, username: username, email: email, phone: phone);
  }

  /// Enhanced phone number extraction
  static String _extractPhoneNumber(Map<String, dynamic> json) {
    // All possible phone field variations
    final phoneFields = [
      'phone',
      'phone_number',
      'phoneNumber',
      'mobile',
      'mobile_number',
      'mobileNumber',
      'cell',
      'cellphone',
      'cell_phone',
      'telephone',
      'tel',
      'contact_number',
      'contactNumber',
      'number',
      'Phone',
      'PHONE',
      'Mobile',
      'MOBILE',
    ];

    for (String field in phoneFields) {
      final value = json[field];
      if (value != null) {
        final phoneStr = value.toString().trim();
        if (phoneStr.isNotEmpty && phoneStr != 'null') {
          debugPrint('📞 Found phone in field "$field": "$phoneStr"');
          return phoneStr;
        }
      }
    }

    debugPrint('❌ No phone number found in any field');
    debugPrint('🔍 Available fields: ${json.keys.toList()}');
    return '';
  }

  /// Extract ID with multiple possible field names
  static int _extractId(Map<String, dynamic> json) {
    final idFields = ['id', 'ID', 'user_id', 'userId', 'pk'];

    for (String field in idFields) {
      final value = json[field];
      if (value != null) {
        if (value is int) return value;
        if (value is String) {
          final parsed = int.tryParse(value);
          if (parsed != null) return parsed;
        }
      }
    }

    debugPrint('⚠️ No valid ID found, using 0');
    return 0;
  }

  /// Extract username with multiple possible field names
  static String _extractUsername(Map<String, dynamic> json) {
    final usernameFields = [
      'username',
      'userName',
      'user_name',
      'name',
      'display_name',
      'displayName',
      'full_name',
      'fullName',
      'first_name',
      'firstName',
    ];

    for (String field in usernameFields) {
      final value = json[field];
      if (value != null) {
        final str = value.toString().trim();
        if (str.isNotEmpty && str != 'null') {
          return str;
        }
      }
    }

    debugPrint('⚠️ No username found');
    return '';
  }

  /// Extract email with multiple possible field names
  static String _extractEmail(Map<String, dynamic> json) {
    final emailFields = [
      'email',
      'Email',
      'EMAIL',
      'email_address',
      'emailAddress',
    ];

    for (String field in emailFields) {
      final value = json[field];
      if (value != null) {
        final str = value.toString().trim();
        if (str.isNotEmpty && str != 'null') {
          return str;
        }
      }
    }

    debugPrint('⚠️ No email found');
    return '';
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'username': username, 'email': email, 'phone': phone};
  }

  @override
  String toString() {
    return 'UserModel(id: $id, username: "$username", email: "$email", phone: "$phone")';
  }

  /// Create a copy with updated fields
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
