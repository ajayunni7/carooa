// features/profile/controller/edit_profile_controller.dart
import 'dart:io';
import 'package:caracess/features/profile/controller/dit_profile_state.dart';

import 'package:caracess/features/profile/data/Service/edit_profile_service.dart';
import 'package:caracess/features/profile/data/model/edit_profile_model.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileController extends StateNotifier<EditProfileState> {
  final EditProfileService _editProfileService;

  EditProfileController(this._editProfileService) : super(EditProfileState()) {
    _loadCurrentProfile();
  }

  final ImagePicker _imagePicker = ImagePicker();

  /// Load current user profile when controller initializes
  Future<void> _loadCurrentProfile() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final profile = await _editProfileService.getCurrentProfile();
      if (profile != null) {
        final normalizedImage = _resolveProfileImageUrl(profile.profileImage);
        state = state.copyWith(
          isLoading: false,
          currentProfile: profile.copyWith(profileImage: normalizedImage),
          username: profile.username,
          firstName: profile.firstName,
          lastName: profile.lastName,
          email: profile.email,
          phoneNumber: profile.phoneNumber,
          profileImageUrl: normalizedImage,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to load profile data',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error loading profile: $e',
      );
    }
  }

  /// Update profile information
  Future<bool> updateProfile({
    String? username,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? oldPassword,
    String? newPassword,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      // Update profile with all information including image
      final response = await _editProfileService.updateProfile(
        username: username,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phoneNumber: phoneNumber,
        oldPassword: oldPassword,
        newPassword: newPassword,
        profileImage: state.selectedImage,
      );

      if (response.success) {
        // Prefer the server response; fall back to a fresh fetch if missing
        UserProfile? updatedProfile = response.user;

        if (updatedProfile == null ||
            (updatedProfile.profileImage == null &&
                state.selectedImage != null)) {
          try {
            updatedProfile = await _editProfileService.getCurrentProfile();
          } catch (_) {
            // Ignore - we'll use existing state as fallback below
          }
        }

        updatedProfile ??= state.currentProfile?.copyWith(
          username: username ?? state.currentProfile!.username,
          firstName: firstName ?? state.currentProfile?.firstName,
          lastName: lastName ?? state.currentProfile?.lastName,
          email: email ?? state.currentProfile!.email,
          phoneNumber: phoneNumber ?? state.currentProfile?.phoneNumber,
        );

        final normalizedImage = _resolveProfileImageUrl(
          updatedProfile?.profileImage ?? state.profileImageUrl,
        );

        final normalizedProfile = updatedProfile?.copyWith(
          profileImage: normalizedImage,
        );

        state = state.copyWith(
          isLoading: false,
          currentProfile: normalizedProfile ?? updatedProfile,
          username: (normalizedProfile ?? updatedProfile)?.username ??
              username ??
              state.username,
          firstName: (normalizedProfile ?? updatedProfile)?.firstName ??
              firstName,
          lastName: (normalizedProfile ?? updatedProfile)?.lastName ?? lastName,
          email:
              (normalizedProfile ?? updatedProfile)?.email ?? email,
          phoneNumber:
              (normalizedProfile ?? updatedProfile)?.phoneNumber ?? phoneNumber,
          profileImageUrl: normalizedImage,
          hasUnsavedChanges: false,
          clearSelectedImage: true,
        );

        return true;
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to update profile: $e',
      );
      return false;
    }
  }

  /// Pick image from gallery
  Future<void> pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        final File imageFile = File(image.path);
        state = state.copyWith(
          selectedImage: imageFile,
          hasUnsavedChanges: true,
        );
      }
    } catch (e) {
      state = state.copyWith(error: 'Failed to pick image: $e');
    }
  }

  /// Take photo with camera
  Future<void> takePhoto() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (photo != null) {
        final File photoFile = File(photo.path);
        state = state.copyWith(
          selectedImage: photoFile,
          hasUnsavedChanges: true,
        );
      }
    } catch (e) {
      state = state.copyWith(error: 'Failed to take photo: $e');
    }
  }

  /// Remove selected image
  void removeSelectedImage() {
    state = state.copyWith(clearSelectedImage: true, hasUnsavedChanges: true);
  }

  /// Update username
  void updateUsername(String username) {
    if (username != state.username) {
      state = state.copyWith(username: username, hasUnsavedChanges: true);
    }
  }

  /// Update first name
  void updateFirstName(String? firstName) {
    if (firstName != state.firstName) {
      state = state.copyWith(firstName: firstName, hasUnsavedChanges: true);
    }
  }

  /// Update last name
  void updateLastName(String? lastName) {
    if (lastName != state.lastName) {
      state = state.copyWith(lastName: lastName, hasUnsavedChanges: true);
    }
  }

  /// Update email
  void updateEmail(String? email) {
    if (email != state.email) {
      state = state.copyWith(email: email, hasUnsavedChanges: true);
    }
  }

  /// Update phone number
  void updatePhoneNumber(String? phoneNumber) {
    if (phoneNumber != state.phoneNumber) {
      state = state.copyWith(phoneNumber: phoneNumber, hasUnsavedChanges: true);
    }
  }

  /// Toggle password change mode
  void togglePasswordChangeMode() {
    state = state.copyWith(isPasswordChangeMode: !state.isPasswordChangeMode);
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Reset form to original values
  void resetForm() {
    if (state.currentProfile != null) {
      state = state.copyWith(
        username: state.currentProfile!.username,
        firstName: state.currentProfile!.firstName,
        lastName: state.currentProfile!.lastName,
        email: state.currentProfile!.email,
        phoneNumber: state.currentProfile!.phoneNumber,
        clearSelectedImage: true,
        hasUnsavedChanges: false,
        isPasswordChangeMode: false,
        clearError: true,
      );
    }
  }

  /// Validate form data
  bool validateForm({
    String? username,
    String? email,
    String? oldPassword,
    String? newPassword,
  }) {
    // Username validation
    if (username == null || username.trim().isEmpty) {
      state = state.copyWith(error: 'Username is required');
      return false;
    }

    if (username.trim().length < 2) {
      state = state.copyWith(error: 'Username must be at least 2 characters');
      return false;
    }

    // Email validation (if provided)
    if (email != null && email.isNotEmpty) {
      if (!_isValidEmail(email)) {
        state = state.copyWith(error: 'Please enter a valid email address');
        return false;
      }
    }

    // Password validation (if changing password)
    if (state.isPasswordChangeMode) {
      if (oldPassword == null || oldPassword.isEmpty) {
        state = state.copyWith(error: 'Old password is required');
        return false;
      }

      if (newPassword == null || newPassword.isEmpty) {
        state = state.copyWith(error: 'New password is required');
        return false;
      }

      if (newPassword.length < 6) {
        state = state.copyWith(
          error: 'New password must be at least 6 characters',
        );
        return false;
      }
    }

    return true;
  }

  /// Email validation helper
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Refresh profile data
  Future<void> refreshProfile() async {
    await _loadCurrentProfile();
  }

  String? _resolveProfileImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return null;
    }

    final parsedUri = Uri.tryParse(imagePath);
    if (parsedUri != null && parsedUri.hasScheme) {
      return imagePath;
    }

    final baseUrl = _editProfileService.baseUrl;
    final baseUri = Uri.tryParse(
      baseUrl.endsWith('/') ? baseUrl : '$baseUrl/',
    );

    if (baseUri == null) {
      return imagePath;
    }

    final sanitizedPath = imagePath.startsWith('/')
        ? imagePath.substring(1)
        : imagePath;

    return baseUri.resolve(sanitizedPath).toString();
  }
}
