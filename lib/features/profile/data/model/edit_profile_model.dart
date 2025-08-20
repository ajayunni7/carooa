// features/profile/data/model/edit_profile_model.dart

class EditProfileRequest {
  final String? firstName;
  final String? lastName;
  final String? username;
  final String? email;
  final String? phoneNumber;
  final String? oldPassword;
  final String? newPassword;
  final String? profileImage; // Base64 encoded image or file path

  EditProfileRequest({
    this.firstName,
    this.lastName,
    this.username,
    this.email,
    this.phoneNumber,
    this.oldPassword,
    this.newPassword,
    this.profileImage,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (firstName != null && firstName!.isNotEmpty) {
      data['first_name'] = firstName;
    }
    if (lastName != null && lastName!.isNotEmpty) {
      data['last_name'] = lastName;
    }
    if (username != null && username!.isNotEmpty) {
      data['username'] = username;
    }
    if (email != null && email!.isNotEmpty) {
      data['email'] = email;
    }
    if (phoneNumber != null && phoneNumber!.isNotEmpty) {
      data['phone_number'] = phoneNumber;
    }
    if (oldPassword != null && oldPassword!.isNotEmpty) {
      data['old_password'] = oldPassword;
    }
    if (newPassword != null && newPassword!.isNotEmpty) {
      data['new_password'] = newPassword;
    }
    if (profileImage != null && profileImage!.isNotEmpty) {
      data['profile_image'] = profileImage;
    }

    return data;
  }

  @override
  String toString() {
    return 'EditProfileRequest('
        'firstName: $firstName, '
        'lastName: $lastName, '
        'username: $username, '
        'email: $email, '
        'phoneNumber: $phoneNumber, '
        'oldPassword: ${oldPassword != null ? '***' : null}, '
        'newPassword: ${newPassword != null ? '***' : null}, '
        'profileImage: ${profileImage != null ? 'provided' : null}'
        ')';
  }
}

class EditProfileResponse {
  final String message;
  final UserProfile? user;
  final bool success;
  final Map<String, dynamic>? errors;

  EditProfileResponse({
    required this.message,
    this.user,
    required this.success,
    this.errors,
  });

  factory EditProfileResponse.fromJson(Map<String, dynamic> json) {
    return EditProfileResponse(
      message: json['message'] ?? 'Profile updated successfully',
      user: json['user'] != null ? UserProfile.fromJson(json['user']) : null,
      success: json['success'] ?? true,
      errors: json['errors'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'user': user?.toJson(),
      'success': success,
      'errors': errors,
    };
  }

  @override
  String toString() {
    return 'EditProfileResponse('
        'message: $message, '
        'user: $user, '
        'success: $success, '
        'errors: $errors'
        ')';
  }
}

class UserProfile {
  final int id;
  final String username;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? phoneNumber;
  final String? profileImage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserProfile({
    required this.id,
    required this.username,
    required this.email,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.profileImage,
    this.createdAt,
    this.updatedAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['first_name'],
      lastName: json['last_name'],
      phoneNumber: json['phone_number'],
      profileImage: json['profile_image'],
      createdAt:
          json['created_at'] != null
              ? DateTime.tryParse(json['created_at'])
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.tryParse(json['updated_at'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'phone_number': phoneNumber,
      'profile_image': profileImage,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Get the full name of the user
  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName'.trim();
    } else if (firstName != null) {
      return firstName!;
    } else if (lastName != null) {
      return lastName!;
    }
    return username;
  }

  /// Get the display name with fallback options
  String get displayName {
    if (fullName != username) {
      return fullName;
    }
    return username;
  }

  /// Get initials for avatar display
  String get initials {
    if (firstName != null && lastName != null) {
      return '${firstName![0].toUpperCase()}${lastName![0].toUpperCase()}';
    } else if (firstName != null) {
      return firstName![0].toUpperCase();
    } else if (lastName != null) {
      return lastName![0].toUpperCase();
    }
    return username.isNotEmpty ? username[0].toUpperCase() : '?';
  }

  /// Check if the profile has complete information
  bool get isProfileComplete {
    return firstName != null &&
        lastName != null &&
        email.isNotEmpty &&
        phoneNumber != null;
  }

  /// Get profile completion percentage
  double get completionPercentage {
    int filledFields = 0;
    int totalFields = 5; // username, email, firstName, lastName, phoneNumber

    // Username and email are always required
    filledFields += 2;

    if (firstName != null && firstName!.isNotEmpty) filledFields++;
    if (lastName != null && lastName!.isNotEmpty) filledFields++;
    if (phoneNumber != null && phoneNumber!.isNotEmpty) filledFields++;

    return filledFields / totalFields;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserProfile &&
        other.id == id &&
        other.username == username &&
        other.email == email &&
        other.firstName == firstName &&
        other.lastName == lastName &&
        other.phoneNumber == phoneNumber &&
        other.profileImage == profileImage &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      username,
      email,
      firstName,
      lastName,
      phoneNumber,
      profileImage,
      createdAt,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'UserProfile('
        'id: $id, '
        'username: $username, '
        'email: $email, '
        'firstName: $firstName, '
        'lastName: $lastName, '
        'phoneNumber: $phoneNumber, '
        'profileImage: $profileImage, '
        'createdAt: $createdAt, '
        'updatedAt: $updatedAt'
        ')';
  }
}

// Extension to add copyWith functionality to UserProfile
extension UserProfileExtension on UserProfile {
  /// Create a copy of UserProfile with some fields updated
  UserProfile copyWith({
    int? id,
    String? username,
    String? email,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? profileImage,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearFirstName = false,
    bool clearLastName = false,
    bool clearPhoneNumber = false,
    bool clearProfileImage = false,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      firstName: clearFirstName ? null : (firstName ?? this.firstName),
      lastName: clearLastName ? null : (lastName ?? this.lastName),
      phoneNumber: clearPhoneNumber ? null : (phoneNumber ?? this.phoneNumber),
      profileImage:
          clearProfileImage ? null : (profileImage ?? this.profileImage),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Merge with another UserProfile, keeping non-null values from the other profile
  UserProfile mergeWith(UserProfile other) {
    return UserProfile(
      id: other.id != 0 ? other.id : id,
      username: other.username.isNotEmpty ? other.username : username,
      email: other.email.isNotEmpty ? other.email : email,
      firstName: other.firstName ?? firstName,
      lastName: other.lastName ?? lastName,
      phoneNumber: other.phoneNumber ?? phoneNumber,
      profileImage: other.profileImage ?? profileImage,
      createdAt: other.createdAt ?? createdAt,
      updatedAt: other.updatedAt ?? updatedAt,
    );
  }

  /// Create a UserProfile with only the changed fields for API requests
  Map<String, dynamic> getDifferences(UserProfile original) {
    final Map<String, dynamic> differences = {};

    if (username != original.username) {
      differences['username'] = username;
    }
    if (email != original.email) {
      differences['email'] = email;
    }
    if (firstName != original.firstName) {
      differences['first_name'] = firstName;
    }
    if (lastName != original.lastName) {
      differences['last_name'] = lastName;
    }
    if (phoneNumber != original.phoneNumber) {
      differences['phone_number'] = phoneNumber;
    }
    if (profileImage != original.profileImage) {
      differences['profile_image'] = profileImage;
    }

    return differences;
  }

  /// Check if this profile is different from another profile
  bool isDifferentFrom(UserProfile other) {
    return username != other.username ||
        email != other.email ||
        firstName != other.firstName ||
        lastName != other.lastName ||
        phoneNumber != other.phoneNumber ||
        profileImage != other.profileImage;
  }

  /// Create a sanitized version for logging (without sensitive data)
  Map<String, dynamic> toSanitizedJson() {
    return {
      'id': id,
      'username': username,
      'email': email.replaceRange(2, email.indexOf('@'), '*' * 3),
      'first_name': firstName,
      'last_name': lastName,
      'phone_number':
          phoneNumber != null
              ? phoneNumber!.replaceRange(3, phoneNumber!.length - 2, '*' * 4)
              : null,
      'profile_image': profileImage != null ? 'has_image' : null,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
