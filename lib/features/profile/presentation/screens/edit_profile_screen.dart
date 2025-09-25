import 'dart:convert';

import 'package:caracess/features/profile/controller/dit_profile_state.dart';
import 'package:caracess/features/profile/controller/edit_profile_controller.dart';
import 'package:caracess/features/profile/data/Service/edit_profile_service.dart';
import 'package:caracess/features/profile/presentation/controller/profile_controller.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final editProfileProvider =
    StateNotifierProvider<EditProfileController, EditProfileState>((ref) {
      final editProfileService = ref.watch(editProfileServiceProvider);
      return EditProfileController(editProfileService);
    });

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({Key? key}) : super(key: key);

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();

  bool _obscureOldPassword = true;
  bool _obscureNewPassword = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeFields();
    });
  }

  void _initializeFields() {
    final state = ref.read(editProfileProvider);
    _usernameController.text = state.username;
    _firstNameController.text = state.firstName ?? '';
    _lastNameController.text = state.lastName ?? '';
    _emailController.text = state.email ?? '';
    _phoneController.text = state.phoneNumber ?? '';
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Select Profile Picture',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library,
                    color: AppColors.primary,
                  ),
                  title: const Text('Choose from Gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    ref.read(editProfileProvider.notifier).pickImage();
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt,
                    color: AppColors.primary,
                  ),
                  title: const Text('Take Photo'),
                  onTap: () {
                    Navigator.pop(context);
                    ref.read(editProfileProvider.notifier).takePhoto();
                  },
                ),
                if (ref.read(editProfileProvider).selectedImage != null ||
                    ref.read(editProfileProvider).profileImageUrl != null)
                  ListTile(
                    leading: const Icon(Icons.delete, color: Colors.red),
                    title: const Text('Remove Photo'),
                    onTap: () {
                      Navigator.pop(context);
                      ref
                          .read(editProfileProvider.notifier)
                          .removeSelectedImage();
                    },
                  ),
                const SizedBox(height: 10),
              ],
            ),
          ),
    );
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = ref.read(editProfileProvider.notifier);

    bool isValid = controller.validateForm(
      username: _usernameController.text.trim(),
      email:
          _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
      oldPassword: _oldPasswordController.text,
      newPassword: _newPasswordController.text,
    );

    if (!isValid) return;

    final success = await controller.updateProfile(
      username: _usernameController.text.trim(),
      firstName:
          _firstNameController.text.trim().isEmpty
              ? null
              : _firstNameController.text.trim(),
      lastName:
          _lastNameController.text.trim().isEmpty
              ? null
              : _lastNameController.text.trim(),
      email:
          _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
      phoneNumber:
          _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
      oldPassword:
          _oldPasswordController.text.isEmpty
              ? null
              : _oldPasswordController.text,
      newPassword:
          _newPasswordController.text.isEmpty
              ? null
              : _newPasswordController.text,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profile updated successfully!',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.pop(context);
    }
  }

  Widget _buildProfileImage(EditProfileState state, String? fallbackImageUrl) {
    ImageProvider? resolveImage() {
      if (state.selectedImage != null) {
        return FileImage(state.selectedImage!);
      }

      final imageUrl =
          (state.profileImageUrl?.isNotEmpty ?? false)
              ? state.profileImageUrl
              : (fallbackImageUrl?.isNotEmpty ?? false)
              ? fallbackImageUrl
              : null;
      if (imageUrl == null || imageUrl.isEmpty) {
        return null;
      }

      if (imageUrl.startsWith('data:image')) {
        try {
          final base64Data = imageUrl.split(',').last;
          final bytes = base64Decode(base64Data);
          return MemoryImage(bytes);
        } catch (_) {
          return null;
        }
      }

      return NetworkImage(imageUrl);
    }

    final imageProvider = resolveImage();

    return Center(
      child: Stack(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 3),
            ),
            child: ClipOval(
              child:
                  imageProvider != null
                      ? Image(
                        image: imageProvider,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) => Image.asset(
                              'assets/images/interior.png',
                              fit: BoxFit.cover,
                            ),
                      )
                      : Image.asset(
                        'assets/images/interior.png',
                        fit: BoxFit.cover,
                      ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _showImagePicker,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(editProfileProvider);
    final fallbackProfile = ref.watch(profileControllerProvider);

    // Listen for errors with WHITE text color
    ref.listen(editProfileProvider, (previous, next) {
      if (next.error != null && previous?.error != next.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              next.error!,
              style: const TextStyle(color: Colors.white), // WHITE TEXT
            ),
            backgroundColor: AppColors.primary, // Changed to red for errors
          ),
        );
        ref.read(editProfileProvider.notifier).clearError();
      }
    });

    // Update text controllers when state changes
    ref.listen(editProfileProvider, (previous, next) {
      if (previous?.currentProfile != next.currentProfile &&
          next.currentProfile != null) {
        _usernameController.text = next.username;
        _firstNameController.text = next.firstName ?? '';
        _lastNameController.text = next.lastName ?? '';
        _emailController.text = next.email ?? '';
        _phoneController.text = next.phoneNumber ?? '';
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          if (profileState.hasChanges)
            TextButton(
              onPressed: () {
                ref.read(editProfileProvider.notifier).resetForm();
                _initializeFields();
              },
              child: const Text('Reset'),
            ),
        ],
      ),
      body:
          profileState.isLoading && profileState.currentProfile == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: 20),

                      // Profile Picture
                      _buildProfileImage(
                        profileState,
                        fallbackProfile.profileImageUrl,
                      ),

                      const SizedBox(height: 40),

                      // Username
                      _buildTextField(
                        controller: _usernameController,
                        label: 'Username *',
                        icon: Icons.alternate_email,
                        onChanged:
                            (value) => ref
                                .read(editProfileProvider.notifier)
                                .updateUsername(value),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Username is required';
                          }
                          if (value.trim().length < 2) {
                            return 'Username must be at least 2 characters';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Phone
                      _buildTextField(
                        controller: _phoneController,
                        label: 'Phone Number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        onChanged:
                            (value) => ref
                                .read(editProfileProvider.notifier)
                                .updatePhoneNumber(
                                  value.isEmpty ? null : value,
                                ),
                        validator: (value) {
                          return null; // Optional
                        },
                      ),

                      const SizedBox(height: 30),

                      // ------- Password Fields (Always Visible) -------
                      _buildTextField(
                        controller: _oldPasswordController,
                        label: 'Current Password',
                        icon: Icons.lock_outline,
                        isPassword: true,
                        obscureText: _obscureOldPassword,
                        onToggleVisibility: () {
                          setState(() {
                            _obscureOldPassword = !_obscureOldPassword;
                          });
                        },
                        validator: (value) {
                          if (value != null &&
                              value.isNotEmpty &&
                              value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _newPasswordController,
                        label: 'New Password',
                        icon: Icons.lock,
                        isPassword: true,
                        obscureText: _obscureNewPassword,
                        onToggleVisibility: () {
                          setState(() {
                            _obscureNewPassword = !_obscureNewPassword;
                          });
                        },
                        validator: (value) {
                          if (value != null &&
                              value.isNotEmpty &&
                              value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 40),

                      // Update Button
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed:
                              profileState.isLoading ? null : _updateProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            disabledBackgroundColor: AppColors.primary
                                .withOpacity(0.6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: 2,
                          ),
                          child:
                              profileState.isLoading
                                  ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : const Text(
                                    'Update Profile',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    void Function(String)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.primary),
          suffixIcon:
              isPassword
                  ? IconButton(
                    icon: Icon(
                      obscureText ? Icons.visibility : Icons.visibility_off,
                      color: AppColors.primary,
                    ),
                    onPressed: onToggleVisibility,
                  )
                  : null,
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide.none,
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        validator: validator,
      ),
    );
  }
}
