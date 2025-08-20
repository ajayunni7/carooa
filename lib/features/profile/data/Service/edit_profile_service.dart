import 'dart:convert';
import 'dart:io';
import 'package:caracess/features/profile/data/model/edit_profile_model.dart';

import 'package:caracess/shared/services/storage_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class EditProfileService {
  final Dio _dio = Dio();

  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000/api';
    } else if (Platform.isIOS) {
      return 'http://127.0.0.1:8000/api';
    } else {
      throw UnsupportedError("Unsupported platform");
    }
  }

  /// Retrieves token from storage with JWT format
  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await StorageService.getToken();
    if (token == null || token.isEmpty) {
      return {};
    }

    // Using JWT format to match your existing services
    return {"Authorization": "JWT $token"};
  }

  // Update user profile
  static Future<EditProfileResponse> updateProfile({
    String? firstName,
    String? lastName,
    String? username,
    String? email,
    String? phoneNumber,
    String? oldPassword,
    String? newPassword,
    File? profileImage,
  }) async {
    final service = EditProfileService();

    try {
      final headers = await service._getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot update profile");
      }

      print('🔍 Platform: ${Platform.operatingSystem}');
      print('👤 Updating profile at: ${baseUrl}/auth/user/edit_profile/');

      // Create request data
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

      print('📋 Update profile request  $requestData');

      // FIX: Add 'data:' parameter name
      final response = await service._dio.patch(
        '${baseUrl}/auth/user/edit_profile/',
        data: requestData, // <- Fixed: added 'data:' parameter name
        options: Options(
          headers: {...headers, 'Content-Type': 'application/json'},
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Update profile response status: ${response.statusCode}');
      print('📋 Update profile response  ${response.data}');

      if (response.statusCode == 401) {
        return EditProfileResponse(
          message: 'Authentication failed. Please login again.',
          success: false,
        );
      }

      if (response.statusCode == 200) {
        print('✅ Profile updated successfully');
        return EditProfileResponse.fromJson(response.data);
      } else {
        // Handle different error status codes
        String errorMessage =
            _extractErrorMessage(response.data) ??
            'Failed to update profile. Please try again.';

        switch (response.statusCode) {
          case 400:
            errorMessage =
                _extractErrorMessage(response.data) ?? 'Invalid data provided';
            break;
          case 403:
            errorMessage = 'You don\'t have permission to update this profile';
            break;
          case 404:
            errorMessage = 'Profile not found';
            break;
          case 422:
            errorMessage =
                _extractValidationErrors(response.data) ?? 'Validation error';
            break;
          case 500:
            errorMessage = 'Server error. Please try again later.';
            break;
        }

        return EditProfileResponse(message: errorMessage, success: false);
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

  // Extract error message from API response
  static String? _extractErrorMessage(dynamic errorData) {
    if (errorData == null) return null;

    if (errorData is Map<String, dynamic>) {
      if (errorData['message'] != null) {
        return errorData['message'];
      } else if (errorData['error'] != null) {
        return errorData['error'];
      } else if (errorData['detail'] != null) {
        return errorData['detail'];
      } else if (errorData['non_field_errors'] != null) {
        final nonFieldErrors = errorData['non_field_errors'];
        if (nonFieldErrors is List && nonFieldErrors.isNotEmpty) {
          return nonFieldErrors.join('\n');
        }
        if (nonFieldErrors is String) {
          return nonFieldErrors;
        }
      }
    }
    return null;
  }

  // Extract validation errors and format them
  static String? _extractValidationErrors(dynamic errorData) {
    if (errorData == null) return null;

    if (errorData is Map<String, dynamic>) {
      if (errorData['errors'] != null) {
        final errors = errorData['errors'] as Map<String, dynamic>;
        final errorMessages = <String>[];

        errors.forEach((field, messages) {
          if (messages is List) {
            errorMessages.addAll(messages.cast<String>());
          } else if (messages is String) {
            errorMessages.add(messages);
          }
        });

        return errorMessages.isNotEmpty ? errorMessages.join('\n') : null;
      }

      final fieldErrors = <String>[];

      [
        'first_name',
        'last_name',
        'username',
        'email',
        'phone_number',
        'old_password',
        'new_password',
      ].forEach((field) {
        if (errorData[field] != null) {
          final fieldError = errorData[field];
          if (fieldError is List && fieldError.isNotEmpty) {
            fieldErrors.add(fieldError.first.toString());
          } else if (fieldError is String) {
            fieldErrors.add(fieldError);
          }
        }
      });

      return fieldErrors.isNotEmpty ? fieldErrors.join('\n') : null;
    }
    return null;
  }

  // Get current user profile
  static Future<UserProfile?> getCurrentProfile() async {
    final service = EditProfileService();

    try {
      final headers = await service._getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot get profile");
      }

      print('👤 Getting profile from: ${baseUrl}/auth/user/me/');

      final response = await service._dio.get(
        '${baseUrl}/auth/user/me/',
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Get profile response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Profile retrieved successfully');
        return UserProfile.fromJson(response.data);
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }
    } on DioException catch (e) {
      print('❌ DioException getting profile: ${e.type} - ${e.message}');
    } catch (e) {
      print('❌ Error getting profile: $e');
    }
    return null;
  }

  // Upload profile image separately (if your API supports multipart upload)
  static Future<String?> uploadProfileImage(File imageFile) async {
    final service = EditProfileService();

    try {
      final headers = await service._getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot upload image");
      }

      print('🖼️ Uploading image to: ${baseUrl}/auth/user/upload-image/');

      final formData = FormData.fromMap({
        'profile_image': await MultipartFile.fromFile(
          imageFile.path,
          filename: 'profile_image.jpg',
        ),
      });

      // FIX: Add 'data:' parameter name
      final response = await service._dio.post(
        '${baseUrl}/auth/user/upload-image/',
        data: formData, // <- Fixed: added 'data:' parameter name
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      print('📡 Upload image response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Image uploaded successfully');
        final responseData = response.data;
        return responseData['image_url'] ?? responseData['profile_image'];
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }
    } on DioException catch (e) {
      print('❌ DioException uploading image: ${e.type} - ${e.message}');
    } catch (e) {
      print('❌ Error uploading image: $e');
    }
    return null;
  }
}
