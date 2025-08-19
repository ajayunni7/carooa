import 'dart:io';

class EditProfileState {
  final bool isLoading;
  final String? error;
  final File? selectedImage;
  final String username;
  final String email;

  EditProfileState({
    this.isLoading = false,
    this.error,
    this.selectedImage,
    this.username = 'Salmanul Faris',
    this.email = 'salmanulfari998@gmail.com',
  });

  EditProfileState copyWith({
    bool? isLoading,
    String? error,
    File? selectedImage,
    String? username,
    String? email,
    bool clearError = false,
    bool clearImage = false,
  }) {
    return EditProfileState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      selectedImage: clearImage ? null : (selectedImage ?? this.selectedImage),
      username: username ?? this.username,
      email: email ?? this.email,
    );
  }
}
