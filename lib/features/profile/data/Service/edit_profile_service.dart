import 'dart:io';
import 'package:caracess/features/profile/data/model/edit_profile_model.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditProfileService {
  final Dio _dio;
  late final String baseUrl;

  EditProfileService(this._dio) {
    // Use the base URL from the Dio instance (which has the interceptor)
    baseUrl = _dio.options.baseUrl;
    print('🔧 EditProfileService initialized with baseUrl: $baseUrl');
    print('🔧 EditProfileService Dio instance: ${_dio.hashCode}');
    print('🔧 EditProfileService interceptors: ${_dio.interceptors.length}');
  }

  // Update user profile
  Future<EditProfileResponse> updateProfile({
    String? firstName,
    String? lastName,
    String? username,
    String? email,
    String? phoneNumber,
    String? oldPassword,
    String? newPassword,
    File? profileImage,
  }) async {
    try {
      print('👤 Updating profile at: /api/auth/user/edit_profile/');

      // If we have a profile image, use FormData for multipart upload
      if (profileImage != null) {
        print('🖼️ Uploading profile with image');

        final formData = FormData.fromMap({
          if (firstName != null && firstName.isNotEmpty)
            'first_name': firstName,
          if (lastName != null && lastName.isNotEmpty) 'last_name': lastName,
          if (username != null && username.isNotEmpty) 'username': username,
          if (email != null && email.isNotEmpty) 'email': email,
          if (phoneNumber != null && phoneNumber.isNotEmpty)
            'phone_number': phoneNumber,
          if (oldPassword != null && oldPassword.isNotEmpty)
            'old_password': oldPassword,
          if (newPassword != null && newPassword.isNotEmpty)
            'new_password': newPassword,
          'profile_image': await MultipartFile.fromFile(
            profileImage.path,
            filename: 'profile_image.jpg',
          ),
        });

        print('📋 Update profile with image request: ${formData.fields}');

        final response = await _dio.patch(
          '/api/auth/user/edit_profile/',
          data: formData,
          options: Options(
            receiveTimeout: const Duration(seconds: 60),
            headers: {'Content-Type': 'multipart/form-data'},
          ),
        );

        print(
          '📡 Update profile with image response status: ${response.statusCode}',
        );
        print('✅ Profile with image updated successfully');
        return EditProfileResponse.fromJson(response.data);
      } else {
        // Regular JSON request without image
        final requestData = <String, dynamic>{};

        if (firstName != null && firstName.isNotEmpty)
          requestData['first_name'] = firstName;
        if (lastName != null && lastName.isNotEmpty)
          requestData['last_name'] = lastName;
        if (username != null && username.isNotEmpty)
          requestData['username'] = username;
        if (email != null && email.isNotEmpty) requestData['email'] = email;
        if (phoneNumber != null && phoneNumber.isNotEmpty)
          requestData['phone_number'] = phoneNumber;
        if (oldPassword != null && oldPassword.isNotEmpty)
          requestData['old_password'] = oldPassword;
        if (newPassword != null && newPassword.isNotEmpty)
          requestData['new_password'] = newPassword;

        print('📋 Update profile request: $requestData');

        final response = await _dio.patch(
          '/api/auth/user/edit_profile/',
          data: requestData,
          options: Options(receiveTimeout: const Duration(seconds: 30)),
        );

        print('📡 Update profile response status: ${response.statusCode}');
        print('✅ Profile updated successfully');
        return EditProfileResponse.fromJson(response.data);
      }
    } on DioException catch (e) {
      print('❌ DioException updating profile: ${e.type} - ${e.message}');
      String errorMessage;

      if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage =
            'Connection timeout. Please check your network connection.';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage =
            'Connection error. Please check if your server is running and accessible.';
      } else {
        errorMessage = 'Network error. Please try again.';
      }

      return EditProfileResponse(message: errorMessage, success: false);
    } catch (e) {
      print('❌ Error updating profile: $e');
      return EditProfileResponse(
        message: 'Unexpected error occurred. Please try again.',
        success: false,
      );
    }
  }

  // Get current user profile
  Future<UserProfile?> getCurrentProfile() async {
    try {
      print('👤 Getting profile from: /api/auth/user/me/');

      final response = await _dio.get(
        '/api/auth/user/me/',
        options: Options(receiveTimeout: const Duration(seconds: 30)),
      );

      print('📡 Get profile response status: ${response.statusCode}');

      print('✅ Profile retrieved successfully');
      return UserProfile.fromJson(response.data);
    } on DioException catch (e) {
      print('❌ DioException getting profile: ${e.type} - ${e.message}');
    } catch (e) {
      print('❌ Error getting profile: $e');
    }
    return null;
  }

  // Upload profile image separately (if your API supports multipart upload)
  Future<String?> uploadProfileImage(File imageFile) async {
    try {
      print('🖼️ Uploading image to: /api/auth/user/upload-image/');

      final formData = FormData.fromMap({
        'profile_image': await MultipartFile.fromFile(
          imageFile.path,
          filename: 'profile_image.jpg',
        ),
      });

      final response = await _dio.post(
        '/api/auth/user/upload-image/',
        data: formData,
        options: Options(receiveTimeout: const Duration(seconds: 60)),
      );

      print('📡 Upload image response status: ${response.statusCode}');

      print('✅ Image uploaded successfully');
      final responseData = response.data;
      return responseData['image_url'] ?? responseData['profile_image'];
    } on DioException catch (e) {
      print('❌ DioException uploading image: ${e.type} - ${e.message}');
    } catch (e) {
      print('❌ Error uploading image: $e');
    }
    return null;
  }
}

// Provider for the EditProfileService
final editProfileServiceProvider = Provider<EditProfileService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  print(
    '🔧 Creating EditProfileService with Dio instance: ${apiService.dio.hashCode}',
  );
  print('🔧 Dio interceptors: ${apiService.dio.interceptors.length}');
  return EditProfileService(apiService.dio);
});
