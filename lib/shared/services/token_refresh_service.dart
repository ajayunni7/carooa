import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:caracess/shared/services/api_service.dart';

/// Service to handle token refresh operations
class TokenRefreshService {
  static final TokenRefreshService _instance = TokenRefreshService._internal();
  factory TokenRefreshService() => _instance;
  TokenRefreshService._internal();

  final ApiService _apiService = ApiService();

  /// Check if token is expired
  bool isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return true;
      }

      final payload = parts[1];
      String normalized = payload;
      final remainder = payload.length % 4;
      if (remainder > 0) {
        normalized += '=' * (4 - remainder);
      }

      final decoded = utf8.decode(base64Url.decode(normalized));
      final claims = json.decode(decoded) as Map<String, dynamic>;

      if (claims.containsKey('exp')) {
        final exp = claims['exp'] as int;
        final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        return now >= exp;
      }
      return true; // If no exp claim, consider expired
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error checking token expiration: $e');
      }
      return true;
    }
  }

  /// Refresh access token using refresh token
  Future<String?> refreshAccessToken() async {
    try {
      final refreshToken = await StorageService.getRefreshToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        if (kDebugMode) {
          print('❌ No refresh token available');
        }
        return null;
      }

      if (kDebugMode) {
        print('🔄 Attempting to refresh access token...');
      }

      final response = await _apiService.refreshToken(refreshToken);

      if (response != null) {
        // Extract new access token
        String? newAccessToken;
        if (response.containsKey('access')) {
          newAccessToken = response['access'] as String;
        } else if (response.containsKey('token')) {
          newAccessToken = response['token'] as String;
        }

        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          // Save the new access token
          await StorageService.saveToken(newAccessToken);

          // Update refresh token if provided
          if (response.containsKey('refresh')) {
            await StorageService.saveRefreshToken(
              response['refresh'] as String,
            );
          }

          if (kDebugMode) {
            print('✅ Access token refreshed successfully');
          }
          return newAccessToken;
        }
      }

      if (kDebugMode) {
        print('❌ Failed to refresh access token');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error refreshing access token: $e');
      }
      return null;
    }
  }

  /// Check and refresh token if needed
  Future<bool> checkAndRefreshToken() async {
    try {
      final token = await StorageService.getToken();

      if (token == null || token.isEmpty) {
        return false;
      }

      // Check if token is expired
      if (isTokenExpired(token)) {
        if (kDebugMode) {
          print('🔄 Token is expired, attempting refresh...');
        }

        final newToken = await refreshAccessToken();
        return newToken != null;
      }

      return true; // Token is still valid
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error checking and refreshing token: $e');
      }
      return false;
    }
  }

  /// Get valid token (refresh if needed)
  Future<String?> getValidToken() async {
    try {
      final token = await StorageService.getToken();

      if (token == null || token.isEmpty) {
        return null;
      }

      // Check if token is expired
      if (isTokenExpired(token)) {
        // Try to refresh
        final newToken = await refreshAccessToken();
        return newToken;
      }

      return token; // Token is still valid
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting valid token: $e');
      }
      return null;
    }
  }

  /// Clear all tokens
  Future<void> clearTokens() async {
    try {
      await StorageService.clearAllAuthData();
      if (kDebugMode) {
        print('🧹 All tokens cleared');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error clearing tokens: $e');
      }
    }
  }
}
