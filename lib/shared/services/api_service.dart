// Enhanced API Service with better JWT handling and debugging
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    final String baseUrl;
    if (Platform.isIOS) {
      baseUrl = 'http://127.0.0.1:8000/api';
    } else {
      baseUrl = 'http://10.0.2.2:8000/api';
    }

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: true,
          responseHeader: true,
          logPrint: (obj) => debugPrint('🌐 API: $obj'),
        ),
      );
    }
  }

  /// Enhanced method to get current user with JWT token
  Future<Map<String, dynamic>> getCurrentUser(String token) async {
    debugPrint(
      '🔍 getCurrentUser called with token: ${token.substring(0, 20)}...',
    );

    // For JWT tokens, try Bearer authentication first
    final authHeaders = [
      {'Authorization': 'Bearer $token'},
      {'Authorization': 'Token $token'},
      {'Authorization': token},
    ];

    // Common Django/DRF endpoints for user data
    final endpoints = [
      '/auth/user/', // Most common DRF pattern
      '/auth/users/me/', // Djoser pattern
      '/user/', // Simple user endpoint
      '/users/me/', // Alternative Djoser
      '/auth/user/profile/', // Profile endpoint
      '/profile/', // Direct profile
      '/me/', // Simple me
    ];

    Exception? lastError;

    for (String endpoint in endpoints) {
      for (Map<String, String> headers in authHeaders) {
        try {
          debugPrint(
            '🧪 Trying: $endpoint with ${headers['Authorization']?.split(' ').first}',
          );

          final response = await _dio.get(
            endpoint,
            options: Options(headers: headers),
          );

          if (response.statusCode == 200 && response.data != null) {
            debugPrint('✅ SUCCESS: $endpoint');
            debugPrint('📱 Raw response data: ${response.data}');

            // Log all available fields
            if (response.data is Map) {
              final data = response.data as Map<String, dynamic>;
              debugPrint('🔍 Available fields: ${data.keys.toList()}');

              // Check for phone fields specifically
              final phoneFields = [
                'phone',
                'phone_number',
                'mobile',
                'phoneNumber',
              ];
              for (String field in phoneFields) {
                if (data.containsKey(field)) {
                  debugPrint('📞 Found phone field "$field": "${data[field]}"');
                }
              }
            }

            return response.data as Map<String, dynamic>;
          }
        } on DioException catch (e) {
          lastError = Exception(
            '${e.response?.statusCode}: ${e.response?.data}',
          );
          debugPrint('❌ Failed: $endpoint - ${e.response?.statusCode}');

          // If it's not auth error, don't try other auth methods
          if (e.response?.statusCode != 401) {
            break;
          }
        }
      }
    }

    throw lastError ?? Exception('All endpoints failed');
  }

  /// Method to decode and inspect JWT token
  Map<String, dynamic> decodeJWT(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        throw Exception('Invalid JWT format');
      }

      final payload = parts[1];
      // Add padding if needed for base64 decoding
      final normalized = payload + '=' * (4 - payload.length % 4);

      // Decode base64
      final decoded = utf8.decode(base64Url.decode(normalized));

      debugPrint('🔍 JWT Payload: $decoded');

      // Parse JSON
      final Map<String, dynamic> claims = json.decode(decoded);
      debugPrint('🔍 JWT Claims: $claims');

      return claims;
    } catch (e) {
      debugPrint('❌ JWT decode error: $e');
      return {};
    }
  }

  /// Test specific endpoint with your token
  /// Test specific endpoint with your token
  Future<Map<String, dynamic>?> testSpecificEndpoint(
    String token,
    String endpoint,
  ) async {
    try {
      debugPrint('🧪 Testing specific endpoint: $endpoint');

      final response = await _dio.get(
        endpoint,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      debugPrint('✅ Response Status: ${response.statusCode}');
      debugPrint('📱 Response Data: ${response.data}');

      return response.data as Map<String, dynamic>?;
    } catch (e) {
      debugPrint('❌ Test failed: $e');
      return null;
    }
  }

  // Your existing login method (keep as is)
  Future<Map<String, dynamic>> login(String email, String password) async {
    // ... existing code
    final response = await _dio.post(
      '/auth/user/login/',
      data: {'email_or_username': email, 'password': password},
    );
    return response.data as Map<String, dynamic>;
  }

  // Your existing register method (keep as is)
  Future<Map<String, dynamic>> register(
    String username,
    String email,
    String phone,
    String password,
    String role,
  ) async {
    // ... existing code
    final response = await _dio.post(
      '/auth/user/register/',
      data: {
        "username": username,
        "email": email,
        "phone": phone,
        "password": password,
        "role": role,
      },
    );
    return response.data as Map<String, dynamic>;
  }
}

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});
