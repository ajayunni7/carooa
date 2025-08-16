import 'package:caracess/features/auth/data/services/google_auth_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/features/auth/data/models/user_model.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:caracess/features/profile/presentation/controller/profile_controller.dart';
import 'dart:convert';
import 'dart:convert' show base64Url, utf8;

class AuthState {
  final bool isAuthenticated;
  final String? token;
  final String? error;
  final UserModel? user;
  final bool isLoading;

  AuthState({
    this.isAuthenticated = false,
    this.error,
    this.token,
    this.user,
    this.isLoading = false,
  });

  factory AuthState.initial() => AuthState(
    isAuthenticated: false,
    token: null,
    error: null,
    user: null,
    isLoading: false,
  );

  AuthState copyWith({
    bool? isAuthenticated,
    String? token,
    String? error,
    UserModel? user,
    bool? isLoading,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      token: token ?? this.token,
      error: error ?? this.error,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref ref;
  final ApiService _apiService;

  AuthNotifier(this._apiService, this.ref) : super(AuthState.initial()) {
    _checkExistingToken();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  /// ---------------- GOOGLE SIGN-IN ----------------
  Future<void> loginWithGoogle() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final googleAuthService = GoogleAuthService(_apiService.dio);
      final tokens = await googleAuthService.signInWithGoogle();

      final accessToken = tokens['access']!;
      final refreshToken = tokens['refresh'] ?? '';

      // Save tokens
      await StorageService.saveToken(accessToken);
      await StorageService.saveRefreshToken(refreshToken);

      // Fetch user data from backend
      final userData = await _apiService.getCurrentUserFromMeEndpoint(
        accessToken,
      );
      final user = UserModel.fromJson(userData);

      await StorageService.saveUser(user);

      state = state.copyWith(
        isAuthenticated: true,
        token: accessToken,
        user: user,
        isLoading: false,
      );

      // Update profile UI state
      ref
          .read(profileControllerProvider.notifier)
          .setProfile(user.username, user.email, user.phone);
    } catch (e) {
      state = state.copyWith(
        isAuthenticated: false,
        error: e.toString(),
        isLoading: false,
      );
    }
  }

  Future<void> _checkExistingToken() async {
    try {
      final token = await StorageService.getToken();
      final storedUser = await StorageService.getUser();

      if (token != null && token.isNotEmpty && storedUser != null) {
        // Check if token is expired before using it
        if (await _isTokenExpired(token)) {
          await _clearStoredAuthData();
          return;
        }

        state = state.copyWith(
          isAuthenticated: true,
          token: token,
          user: storedUser,
        );

        try {
          ref
              .read(profileControllerProvider.notifier)
              .setProfile(
                storedUser.username,
                storedUser.email,
                storedUser.phone,
              );
        } catch (e) {
          // ignore: avoid_print
          print('⚠️ Profile controller error: $e');
        }
      } else {
        await _clearStoredAuthData();
      }
    } catch (error) {
      // ignore: avoid_print
      print('❌ Error checking existing token: $error');
      await _clearStoredAuthData();
    }
  }

  Future<void> _clearStoredAuthData() async {
    try {
      await StorageService.clearAllAuthData();
      state = AuthState.initial();
    } catch (e) {
      // ignore: avoid_print
      print('Error clearing stored auth data: $e');
    }
  }

  Future<void> login(String email, String password) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final Map<String, dynamic> response = await _apiService.login(
        email,
        password,
      );

      String? token =
          response['token']?.toString() ??
          response['access']?.toString() ??
          response['key']?.toString();

      if (token == null || token.isEmpty) {
        throw Exception("No token found in response");
      }

      await StorageService.saveToken(token);

      UserModel user;

      if (response.containsKey('user') && response['user'] != null) {
        user = UserModel.fromJson(response['user']);
      } else {
        try {
          // Try the specific /api/auth/user/me/ endpoint first
          final userData = await _apiService.getCurrentUserFromMeEndpoint(
            token,
          );
          user = UserModel.fromJson(userData);
        } catch (apiError) {
          try {
            final userData = await _apiService.getCurrentUser(token);
            user = UserModel.fromJson(userData);
          } catch (fallbackError) {
            user = UserModel(
              id: 1,
              username: email.split('@').first,
              email: email,
              phone: '', // ⚠️ THIS IS THE PROBLEM IF WE REACH HERE!
            );
          }
        }
      }

      // --- AUTO-FIX: Ensure user fields are not empty ---
      if (user.username.isEmpty || user.email.isEmpty || user.phone.isEmpty) {
        try {
          // Try the specific endpoint first for retry
          final userData = await _apiService.getCurrentUserFromMeEndpoint(
            token,
          );
          final retryUser = UserModel.fromJson(userData);
          if (retryUser.username.isNotEmpty &&
              retryUser.email.isNotEmpty &&
              retryUser.phone.isNotEmpty) {
            user = retryUser;
          } else {
            // Instead of throwing error, create a basic user from login email
            user = UserModel(
              id: 1,
              username: email.split('@').first,
              email: email,
              phone: '', // User can update this later
            );
          }
        } catch (e) {
          user = UserModel(
            id: 1,
            username: email.split('@').first,
            email: email,
            phone: '', // User can update this later
          );
        }
      }

      // 🔍 DEBUG: Always try to fetch user data after login to ensure we have complete info
      try {
        final completeUserData = await _apiService.getCurrentUserFromMeEndpoint(
          token,
        );

        if (completeUserData.isNotEmpty) {
          final completeUser = UserModel.fromJson(completeUserData);

          // Update user with complete data
          user = completeUser;
        }
      } catch (e) {
        // ignore: avoid_print
        print('⚠️ Could not fetch complete user data: $e');
      }

      await StorageService.saveUser(user);

      state = state.copyWith(
        isAuthenticated: true,
        token: token,
        user: user,
        isLoading: false,
        error: null,
      );

      try {
        ref
            .read(profileControllerProvider.notifier)
            .setProfile(user.username, user.email, user.phone);
      } catch (e) {
        // ignore: avoid_print
        print('⚠️ Profile controller error during login: $e');
      }
    } catch (error) {
      state = state.copyWith(
        isAuthenticated: false,
        error: _mapError(error),
        isLoading: false,
        token: null,
        user: null,
      );
    }
  }

  Future<bool> register(
    String username,
    String email,
    String phone,
    String password,
    String role,
  ) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final Map<String, dynamic> response = await _apiService.register(
        username,
        email,
        phone,
        password,
        role,
      );

      if (response.containsKey('token')) {
        final token = response['token'].toString();
        await StorageService.saveToken(token);

        UserModel user;

        if (response.containsKey('user') && response['user'] != null) {
          user = UserModel.fromJson(response['user']);
        } else {
          try {
            final userData = await _apiService.getCurrentUser(token);
            user = UserModel.fromJson(userData);
          } catch (apiError) {
            user = UserModel(
              id: 1,
              username: username,
              email: email,
              phone: phone, // Use the phone provided during registration
            );
          }
        }

        await StorageService.saveUser(user);

        state = state.copyWith(
          isAuthenticated: true,
          token: token,
          user: user,
          isLoading: false,
        );

        try {
          ref
              .read(profileControllerProvider.notifier)
              .setProfile(user.username, user.email, user.phone);
        } catch (e) {
          // ignore: avoid_print
          print('⚠️ Profile controller error during registration: $e');
        }

        return true;
      } else {
        await login(email, password);
        return state.isAuthenticated;
      }
    } catch (error) {
      state = state.copyWith(
        isAuthenticated: false,
        error: _mapError(error),
        isLoading: false,
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await StorageService.clearAllAuthData();
      state = AuthState.initial();

      try {
        ref.read(profileControllerProvider.notifier).logout();
      } catch (e) {
        // ignore: avoid_print
        print('⚠️ Profile controller error during logout: $e');
      }
    } catch (e) {
      // ignore: avoid_print
      print('❌ Logout error: $e');
      state = AuthState.initial();
    }
  }

  /// Refresh user data from the /api/auth/user/me/ endpoint
  Future<void> refreshUserData() async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        return;
      }

      // Test token validity first
      await _apiService.testTokenValidity(token);

      // Test different IP addresses
      await _apiService.testDifferentIPs();

      // Test Postman-style request
      await _apiService.testPostmanRequest(token);

      final userData = await _apiService.getCurrentUserFromMeEndpoint(token);

      final user = UserModel.fromJson(userData);

      // Update stored user data
      await StorageService.saveUser(user);

      // Update state
      state = state.copyWith(user: user);

      // Update profile state
      ref
          .read(profileControllerProvider.notifier)
          .setProfile(user.username, user.email, user.phone);
    } catch (e) {
      // ignore: avoid_print
      print('❌ Error refreshing user data: $e');
    }
  }

  String _mapError(Object error) {
    final errorString = error.toString();
    // Handle DioException with 401
    if (errorString.contains('DioException') &&
        errorString.contains('status code of 401')) {
      return 'Invalid email or password. Please check your credentials.';
    }
    if (errorString.contains('Invalid credentials') ||
        errorString.contains('User not found')) {
      return 'Invalid email or password. Please check your credentials.';
    } else if (errorString.contains('Incorrect password')) {
      return 'Incorrect password. Please try again.';
    } else if (errorString.contains('network') ||
        errorString.contains('connection')) {
      return 'Network error. Please check your internet connection.';
    } else if (errorString.contains('timeout')) {
      return 'Request timeout. Please try again.';
    }
    return 'An unexpected error occurred. Please try again.';
  }

  /// Check if current stored token is still valid
  Future<bool> validateCurrentToken() async {
    final token = await StorageService.getToken();

    if (token == null || token.isEmpty) {
      return false;
    }

    // Check if token is expired by decoding JWT
    if (await _isTokenExpired(token)) {
      return false;
    }

    // Test if token works with API
    try {
      await _apiService.getCurrentUser(token);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Check if JWT token is expired
  Future<bool> _isTokenExpired(String token) async {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return true;
      }

      final payload = parts[1];
      // Fix base64 padding - only add padding if needed
      String normalized = payload;
      final remainder = payload.length % 4;
      if (remainder > 0) {
        normalized = payload + '=' * (4 - remainder);
      }

      final decoded = utf8.decode(base64Url.decode(normalized));
      final claims = json.decode(decoded);

      final exp = claims['exp'] as int?;
      if (exp == null) {
        return true;
      }

      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final isExpired = now > exp;

      return isExpired;
    } catch (e) {
      return false;
    }
  }

  /// Attempt to refresh token if refresh token is available
  Future<bool> _refreshTokenIfPossible() async {
    try {
      final refreshToken = await StorageService.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      final response = await _apiService.refreshToken(refreshToken);

      if (response != null && response.containsKey('access')) {
        final newToken = response['access'] as String;
        await StorageService.saveToken(newToken);

        // Update the state with new token
        state = state.copyWith(token: newToken);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Check if current user is authenticated and token is valid
  Future<bool> isAuthenticatedAndValid() async {
    if (!state.isAuthenticated) {
      return false;
    }

    final token = await StorageService.getToken();
    if (token == null || token.isEmpty) {
      await logout();
      return false;
    }

    if (await _isTokenExpired(token)) {
      final refreshed = await _refreshTokenIfPossible();
      if (!refreshed) {
        await logout();
        return false;
      }
    }

    return true;
  }

  /// Manual method to update token with new fresh token - for testing
  Future<void> updateWithFreshToken(String newToken) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Save the new token
      await StorageService.saveToken(newToken);

      // Verify it's not expired
      if (await _isTokenExpired(newToken)) {
        throw Exception('The provided token is expired');
      }

      // Test the token by fetching user data
      final userData = await _apiService.getCurrentUser(newToken);
      final user = UserModel.fromJson(userData);

      // Save user data
      await StorageService.saveUser(user);

      // Update state
      state = state.copyWith(
        isAuthenticated: true,
        token: newToken,
        user: user,
        isLoading: false,
        error: null,
      );

      // Update profile
      ref
          .read(profileControllerProvider.notifier)
          .setProfile(user.username, user.email, user.phone);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to update token: $e',
      );
    }
  }

  // Enhanced login method with better debugging
  Future<void> loginEnhanced(String email, String password) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final Map<String, dynamic> response = await _apiService.login(
        email,
        password,
      );

      String? token =
          response['token']?.toString() ??
          response['access']?.toString() ??
          response['key']?.toString();

      if (token == null || token.isEmpty) {
        throw Exception("No token found in response");
      }

      await StorageService.saveToken(token);

      UserModel user;

      if (response.containsKey('user') && response['user'] != null) {
        // 🔧 FIXED: Test the exact JSON structure
        final userData = response['user'] as Map<String, dynamic>;
        debugPrint('📱 USER DATA KEYS: ${userData.keys.toList()}');
        debugPrint('📱 PHONE_NUMBER VALUE: "${userData['phone_number']}"');
        debugPrint('📱 CONTACT_NUMBER VALUE: "${userData['contact_number']}"');

        user = UserModel.fromJson(userData);

        // 🔧 FIXED: If phone is still empty, manually extract it
        if (user.phone.isEmpty) {
          debugPrint('⚠️ Phone is empty after parsing! Manual extraction:');
          String manualPhone = '';

          if (userData['phone_number'] != null) {
            manualPhone = userData['phone_number'].toString().trim();
          } else if (userData['contact_number'] != null) {
            manualPhone = userData['contact_number'].toString().trim();
          }

          if (manualPhone.isNotEmpty && manualPhone != 'null') {
            user = user.copyWith(phone: manualPhone);
          }
        }
      } else {
        try {
          final userData = await _apiService.getCurrentUser(token);
          user = UserModel.fromJson(userData);

          if (user.phone.isEmpty) {
            debugPrint(
              '⚠️ Phone empty from getCurrentUser! Manual extraction:',
            );
            String manualPhone = '';

            if (userData['phone_number'] != null) {
              manualPhone = userData['phone_number'].toString().trim();
            } else if (userData['contact_number'] != null) {
              manualPhone = userData['contact_number'].toString().trim();
            }

            if (manualPhone.isNotEmpty && manualPhone != 'null') {
              user = user.copyWith(phone: manualPhone);
            }
          }
        } catch (apiError) {
          user = UserModel(
            id: 1,
            username: email.split('@').first,
            email: email,
            phone: '',
          );
        }
      }

      await StorageService.saveUser(user);

      state = state.copyWith(
        isAuthenticated: true,
        token: token,
        user: user,
        isLoading: false,
        error: null,
      );

      try {
        ref
            .read(profileControllerProvider.notifier)
            .setProfile(user.username, user.email, user.phone);

        // Verify profile state after setting
      } catch (e) {
        // ignore: avoid_print
        print('⚠️ Profile controller error during login: $e');
      }
    } catch (error) {
      state = state.copyWith(
        isAuthenticated: false,
        error: _mapError(error),
        isLoading: false,
        token: null,
        user: null,
      );
    }
  }

  // Add this method to your AuthNotifier class
  Future<void> clearStorageAndRefresh() async {
    try {
      await StorageService.clearAllAuthData();

      // Get the stored token first
      final token = await StorageService.getToken();

      if (token != null && token.isNotEmpty) {
        // Re-fetch user data from API
        final userData = await _apiService.getCurrentUser(token);

        // Create user model with fresh data
        final user = UserModel.fromJson(userData);

        // Save the corrected user data
        await StorageService.saveUser(user);

        // Update state
        state = state.copyWith(isAuthenticated: true, token: token, user: user);

        // Update profile
        ref
            .read(profileControllerProvider.notifier)
            .setProfile(user.username, user.email, user.phone);
      } else {
        state = AuthState.initial();
      }
    } catch (e) {
      // ignore: avoid_print
      print('❌ Error clearing and refreshing: $e');
      await StorageService.clearAllAuthData();
      state = AuthState.initial();
    }
  }

  // Add this method to your AuthNotifier class
  Future<void> testCurrentUserAPI() async {
    try {
      final token = await StorageService.getToken();
      if (token == null) {
        return;
      }

      final userData = await _apiService.getCurrentUser(token);
    } catch (e) {
      // ignore: avoid_print
      print('❌ API test failed: $e');
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(apiServiceProvider), ref);
});
