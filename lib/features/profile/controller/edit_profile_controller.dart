import 'package:caracess/features/profile/controller/edit_profile_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class EditProfileController extends StateNotifier<EditProfileState> {
  EditProfileController() : super(EditProfileState());

  final ImagePicker _picker = ImagePicker();

  // Pick image from gallery
  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 80,
      );

      if (image != null) {
        state = state.copyWith(
          selectedImage: File(image.path),
          clearError: true,
        );
      }
    } catch (e) {
      state = state.copyWith(error: 'Failed to pick image: $e');
    }
  }

  // Take photo from camera
  Future<void> takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 80,
      );

      if (image != null) {
        state = state.copyWith(
          selectedImage: File(image.path),
          clearError: true,
        );
      }
    } catch (e) {
      state = state.copyWith(error: 'Failed to take photo: $e');
    }
  }

  // Update profile
  Future<bool> updateProfile({
    required String username,
    required String oldPassword,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      // Simulate API delay
      await Future.delayed(const Duration(seconds: 2));

      // Validate inputs
      if (oldPassword.isEmpty) {
        throw Exception('Old password is required');
      }

      if (newPassword.length < 6) {
        throw Exception('New password must be at least 6 characters');
      }

      // Update successful
      state = state.copyWith(
        isLoading: false,
        username: username,
        clearImage: true,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  // Remove selected image
  void removeSelectedImage() {
    state = state.copyWith(clearImage: true);
  }

  // Clear error
  void clearError() {
    state = state.copyWith(clearError: true);
  }
}
