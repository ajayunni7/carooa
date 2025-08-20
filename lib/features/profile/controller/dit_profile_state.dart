// features/profile/controller/edit_profile_state.dart
import 'dart:io';
import 'package:caracess/features/profile/data/model/edit_profile_model.dart';

class EditProfileState {
  final bool isLoading;
  final String? error;
  final String username;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phoneNumber;
  final File? selectedImage;
  final String? profileImageUrl;
  final UserProfile? currentProfile;
  final bool isPasswordChangeMode;
  final bool hasUnsavedChanges;

  EditProfileState({
    this.isLoading = false,
    this.error,
    this.username = '',
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
    this.selectedImage,
    this.profileImageUrl,
    this.currentProfile,
    this.isPasswordChangeMode = false,
    this.hasUnsavedChanges = false,
  });

  EditProfileState copyWith({
    bool? isLoading,
    String? error,
    String? username,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    File? selectedImage,
    String? profileImageUrl,
    UserProfile? currentProfile,
    bool? isPasswordChangeMode,
    bool? hasUnsavedChanges,
    bool clearError = false,
    bool clearSelectedImage = false,
    bool clearProfileImageUrl = false,
  }) {
    return EditProfileState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      selectedImage:
          clearSelectedImage ? null : (selectedImage ?? this.selectedImage),
      profileImageUrl:
          clearProfileImageUrl
              ? null
              : (profileImageUrl ?? this.profileImageUrl),
      currentProfile: currentProfile ?? this.currentProfile,
      isPasswordChangeMode: isPasswordChangeMode ?? this.isPasswordChangeMode,
      hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
    );
  }

  // Check if the current state has changes compared to original profile
  bool get hasChanges {
    if (currentProfile == null) return hasUnsavedChanges;

    return username != (currentProfile!.username) ||
        firstName != currentProfile!.firstName ||
        lastName != currentProfile!.lastName ||
        email != (currentProfile!.email) ||
        phoneNumber != currentProfile!.phoneNumber ||
        selectedImage != null ||
        hasUnsavedChanges;
  }

  // Get display name for the user
  String get displayName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName'.trim();
    } else if (firstName != null) {
      return firstName!;
    } else if (lastName != null) {
      return lastName!;
    }
    return username;
  }

  // Check if form data is valid for submission
  bool get isFormValid {
    return username.isNotEmpty &&
        username.length >= 2 &&
        (email == null || email!.isEmpty || _isValidEmail(email!));
  }

  // Email validation helper
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Check if password change is required
  bool get isPasswordChangeRequired {
    return isPasswordChangeMode;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is EditProfileState &&
        other.isLoading == isLoading &&
        other.error == error &&
        other.username == username &&
        other.firstName == firstName &&
        other.lastName == lastName &&
        other.email == email &&
        other.phoneNumber == phoneNumber &&
        other.selectedImage == selectedImage &&
        other.profileImageUrl == profileImageUrl &&
        other.currentProfile == currentProfile &&
        other.isPasswordChangeMode == isPasswordChangeMode &&
        other.hasUnsavedChanges == hasUnsavedChanges;
  }

  @override
  int get hashCode {
    return Object.hash(
      isLoading,
      error,
      username,
      firstName,
      lastName,
      email,
      phoneNumber,
      selectedImage,
      profileImageUrl,
      currentProfile,
      isPasswordChangeMode,
      hasUnsavedChanges,
    );
  }

  @override
  String toString() {
    return 'EditProfileState('
        'isLoading: $isLoading, '
        'error: $error, '
        'username: $username, '
        'firstName: $firstName, '
        'lastName: $lastName, '
        'email: $email, '
        'phoneNumber: $phoneNumber, '
        'selectedImage: $selectedImage, '
        'profileImageUrl: $profileImageUrl, '
        'currentProfile: $currentProfile, '
        'isPasswordChangeMode: $isPasswordChangeMode, '
        'hasUnsavedChanges: $hasUnsavedChanges'
        ')';
  }
}
