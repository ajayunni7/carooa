// Enhanced API Service with better JWT handling and debugging
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/shared/services/storage_service.dart';

class ApiService {
  late final Dio _dio;
  Dio get dio => _dio;
  ApiService() {
    final String baseUrl;
    if (Platform.isIOS) {
      // For iOS Simulator, use localhost
      baseUrl = 'http://127.0.0.1:8000'; // Same as Postman
    } else {
      // For Android Emulator, use 10.0.2.2 (special IP for host machine)
      baseUrl = 'http://10.0.2.2:8000';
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
        ),
      );
    }
  }

  /// Enhanced method to get current user with JWT token
  Future<Map<String, dynamic>> getCurrentUser(String token) async {
    // Try the most likely endpoint first
    final endpoints = [
      '/api/auth/user/me/', // Your specific endpoint from Postman
      '/api/auth/user/', // Most likely for your backend
      '/auth/user/',
      '/auth/users/me/',
      '/user/',
      '/users/me/',
      '/auth/user/profile/',
      '/profile/',
      '/me/',
    ];

    final authHeaders = [
      {'Authorization': 'JWT $token'}, // This is what works for other APIs
      {'Authorization': 'Bearer $token'},
      {'Authorization': 'Token $token'},
      {'Authorization': token},
    ];

    Exception? lastError;

    for (String endpoint in endpoints) {
      for (Map<String, String> headers in authHeaders) {
        try {
          final response = await _dio.get(
            endpoint,
            options: Options(headers: headers),
          );
          if (response.statusCode == 200 && response.data != null) {
            if (response.data is Map<String, dynamic>) {
              final data = response.data as Map<String, dynamic>;
              // If user object is present, return it
              if (data.containsKey('user') &&
                  data['user'] is Map<String, dynamic>) {
                return data['user'] as Map<String, dynamic>;
              }
              // If the response itself looks like a user object, return it
              if (data.containsKey('email') || data.containsKey('username')) {
                return data;
              }
            }
          }
        } catch (e) {
          lastError = Exception('Failed $endpoint with $headers: $e');
        }
      }
    }
    throw lastError ?? Exception('All user info endpoints failed');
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

      // Parse JSON
      final Map<String, dynamic> claims = json.decode(decoded);

      return claims;
    } catch (e) {
      return {};
    }
  }

  /// Test specific endpoint with token from storage
  Future<Map<String, dynamic>?> testSpecificEndpoint(String endpoint) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        return null;
      }

      final response = await _dio.get(
        endpoint,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.data as Map<String, dynamic>?;
    } catch (e) {
      return null;
    }
  }

  /// Get current user using the specific /api/auth/user/me/ endpoint
  Future<Map<String, dynamic>> getCurrentUserFromMeEndpoint(
    String token,
  ) async {
    // Try different authentication header formats
    final authHeaders = [
      {'Authorization': 'JWT $token'}, // This is what works for other APIs
      {'Authorization': 'Bearer $token'},
      {'Authorization': 'Token $token'},
      {'Authorization': token},
      {'X-Auth-Token': token},
      {'X-API-Key': token},
    ];

    Exception? lastError;

    for (int i = 0; i < authHeaders.length; i++) {
      final headers = authHeaders[i];
      final headerType =
          i == 0
              ? 'Bearer'
              : i == 1
              ? 'Token'
              : i == 2
              ? 'Raw'
              : i == 3
              ? 'X-Auth-Token'
              : 'X-API-Key';

      try {
        final response = await _dio.get(
          '/api/auth/user/me/',
          options: Options(headers: headers),
        );

        if (response.statusCode == 200 && response.data != null) {
          if (response.data is Map<String, dynamic>) {
            final data = response.data as Map<String, dynamic>;

            // Check for phone_number specifically
            if (data.containsKey('phone_number')) {}

            return data;
          }
        }
      } catch (e) {
        lastError = Exception('Failed with $headerType: $e');
      }
    }

    throw lastError ?? Exception('All authentication methods failed');
  }

  /// Test all common API endpoints with current authentication
  Future<void> testAllEndpoints() async {
    final endpoints = [
      '/api/products/',
      '/api/wishlist/',
      '/api/auth/user/',
      '/api/auth/users/me/',
      '/api/cart/',
      '/api/orders/',
      '/api/profile/',
    ];

    for (String endpoint in endpoints) {
      final result = await testSpecificEndpoint(endpoint);
      if (result != null) {
      } else {}
    }
  }

  /// Test different IP addresses to find the correct one
  Future<void> testDifferentIPs() async {
    final testIPs = [
      'http://127.0.0.1:8000',
      'http://localhost:8000',
      'http://10.0.2.2:8000',
      'http://192.168.1.1:8000', // Common router IP
      'http://192.168.0.1:8000', // Alternative router IP
    ];
    for (String ip in testIPs) {
      try {
        final testDio = Dio(BaseOptions(baseUrl: ip));
        await testDio.get('/api/auth/user/me/');
        break;
      } catch (e) {}
    }
  }

  /// Test token validity and decode JWT
  Future<void> testTokenValidity(String token) async {
    try {
      final claims = decodeJWT(token);
      if (claims.containsKey('user_id')) {
      } else {}
      // Remove unused variables 'exp' and 'now'
      // if (claims.containsKey('exp')) {
      //   final exp = claims['exp'] as int;
      //   final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      // }
    } catch (e) {}
  }

  /// Test the exact same request as Postman
  Future<void> testPostmanRequest(String token) async {
    try {
      await _dio.get(
        '/api/auth/user/me/',
        options: Options(
          headers: {
            'Authorization': 'JWT $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'User-Agent': 'PostmanRuntime/7.32.3',
          },
        ),
      );
    } catch (e) {
      try {
        await _dio.get('/');
      } catch (connectError) {}
    }
  }

  /// Refresh JWT token using refresh token
  Future<Map<String, dynamic>?> refreshToken(String refreshToken) async {
    try {
      final response = await _dio.post(
        '/auth/token/refresh/',
        data: {'refresh': refreshToken},
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // Your existing login method (keep as is)
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post(
      '/api/auth/user/login/',
      data: {'email_or_username': email, 'password': password},
    );

    if (response.data is Map) {
      final data = response.data as Map<String, dynamic>;

      if (data.containsKey('user')) {
        final userData = data['user'] as Map<String, dynamic>;

        // Check for phone number in user data
        final phoneFields = ['phone', 'phone_number', 'mobile', 'phoneNumber'];
        for (String field in phoneFields) {
          if (userData.containsKey(field)) {}
        }
      } else {}
    }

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
    final response = await _dio.post(
      '/api/auth/user/register/',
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
