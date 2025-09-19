// lib/features/auth/presentation/providers/auth_provider.dart - Enhanced with interceptor integration
import 'package:caracess/features/auth/data/services/google_auth_service.dart';
import 'package:flutter/foundation.dart';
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
  final bool isOtpSent;
  final String? pendingEmail;

  AuthState({
    this.isAuthenticated = false,
    this.error,
    this.token,
    this.user,
    this.isLoading = false,
    this.isOtpSent = false,
    this.pendingEmail,
  });

  factory AuthState.initial() => AuthState(
    isAuthenticated: false,
    token: null,
    error: null,
    user: null,
    isLoading: false,
    isOtpSent: false,
    pendingEmail: null,
  );

  AuthState copyWith({
    bool? isAuthenticated,
    String? token,
    String? error,
    UserModel? user,
    bool? isLoading,
    bool? isOtpSent,
    String? pendingEmail,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      token: token ?? this.token,
      error: error ?? this.error,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isOtpSent: isOtpSent ?? this.isOtpSent,
      pendingEmail: pendingEmail ?? this.pendingEmail,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref ref;
  final ApiService _apiService;

  AuthNotifier(this._apiService, this.ref) : super(AuthState.initial()) {
    // Check for existing token on app startup
    _checkExistingToken();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Enhanced login method with better token handling
  Future<void> login(String email, String password) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final Map<String, dynamic> response = await _apiService.login(
        email,
        password,
      );

      if (kDebugMode) {
        print('🔍 Login response keys: ${response.keys.toList()}');
      }

      // Extract tokens from response
      final tokens = _extractTokensFromResponse(response);

      if (tokens['access'] == null) {
        throw Exception("No access token found in response");
      }

      // Save tokens
      await StorageService.saveToken(tokens['access']!);

      if (tokens['refresh'] != null) {
        await StorageService.saveRefreshToken(tokens['refresh']!);
        if (kDebugMode) {
          print('✅ Refresh token saved during login');
        }
      } else {
        if (kDebugMode) {
          print('⚠️ No refresh token in login response');
        }
      }

      // Get user data
      UserModel user;
      if (response.containsKey('user') && response['user'] != null) {
        user = UserModel.fromJson(response['user']);
      } else {
        try {
          final userData = await _apiService.getCurrentUserFromMeEndpoint(
            tokens['access']!,
          );
          user = UserModel.fromJson(userData);
        } catch (apiError) {
          // Fallback user creation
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
        token: tokens['access'],
        user: user,
        isLoading: false,
        error: null,
      );

      try {
        ref
            .read(profileControllerProvider.notifier)
            .setProfile(user.username, user.email, user.phone);
      } catch (e) {
        if (kDebugMode) {
          print('⚠️ Profile controller error during login: $e');
        }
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

  /// Google Sign-In
  Future<void> loginWithGoogle() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final googleAuthService = GoogleAuthService(_apiService.dio);
      final tokens = await googleAuthService.signInWithGoogle();

      final accessToken = tokens['access']!;
      final refreshToken = tokens['refresh'] ?? '';

      await StorageService.saveToken(accessToken);
      if (refreshToken.isNotEmpty) {
        await StorageService.saveRefreshToken(refreshToken);
      }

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

  /// Register - Updated to match new API endpoint structure
  Future<bool> register(
    String username,
    String email,
    String phone,
    String password,
  ) async {
    try {
      if (kDebugMode) {
        print('🚀 ===== AUTH PROVIDER REGISTER START =====');
        print('🚀 Username: $username');
        print('🚀 Email: $email');
        print('🚀 Phone: $phone');
        print('🚀 Password length: ${password.length}');
      }

      state = state.copyWith(isLoading: true, error: null);

      final Map<String, dynamic> response = await _apiService.register(
        username,
        email,
        phone,
        password,
      );

      if (kDebugMode) {
        print('🚀 API Service register completed');
        print('🚀 Response: $response');
      }

      if (response.containsKey('token') || response.containsKey('access')) {
        final tokens = _extractTokensFromResponse(response);

        if (tokens['access'] != null) {
          await StorageService.saveToken(tokens['access']!);

          if (tokens['refresh'] != null) {
            await StorageService.saveRefreshToken(tokens['refresh']!);
          }

          UserModel user;
          if (response.containsKey('user') && response['user'] != null) {
            user = UserModel.fromJson(response['user']);
          } else {
            try {
              final userData = await _apiService.getCurrentUser(
                tokens['access']!,
              );
              user = UserModel.fromJson(userData);
            } catch (apiError) {
              user = UserModel(
                id: 1,
                username: username,
                email: email,
                phone: '', // Phone not provided in new API structure
              );
            }
          }

          await StorageService.saveUser(user);

          state = state.copyWith(
            isAuthenticated: true,
            token: tokens['access'],
            user: user,
            isLoading: false,
          );

          try {
            ref
                .read(profileControllerProvider.notifier)
                .setProfile(user.username, user.email, user.phone);
          } catch (e) {
            if (kDebugMode) {
              print('⚠️ Profile controller error during registration: $e');
            }
          }

          return true;
        }
      } else {
        // Fallback: try to login with the registered credentials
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
    return false;
  }

  /// Send OTP for email verification
  Future<bool> sendOtp(String email) async {
    try {
      if (kDebugMode) {
        print('📧 ===== AUTH PROVIDER SEND OTP START =====');
        print('📧 Email: $email');
      }

      state = state.copyWith(isLoading: true, error: null);

      final response = await _apiService.sendOtp(email);

      if (kDebugMode) {
        print('📧 API Service sendOtp completed');
        print('📧 Response: $response');
      }

      if (response['status'] == 'success' || response['message'] != null) {
        state = state.copyWith(
          isOtpSent: true,
          pendingEmail: email,
          isLoading: false,
          error: null,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response['message'] ?? 'Failed to send OTP',
        );
        return false;
      }
    } catch (error) {
      state = state.copyWith(isLoading: false, error: _mapError(error));
      return false;
    }
  }

  /// Verify OTP for email verification
  Future<bool> verifyOtp(String email, String otp) async {
    try {
      if (kDebugMode) {
        print('🔐 ===== AUTH PROVIDER VERIFY OTP START =====');
        print('🔐 Email: $email');
        print('🔐 OTP: $otp');
      }

      state = state.copyWith(isLoading: true, error: null);

      final response = await _apiService.verifyOtp(email, otp);

      if (kDebugMode) {
        print('🔐 API Service verifyOtp completed');
        print('🔐 Response: $response');
      }

      if (response['status'] == 'success' || response['verified'] == true) {
        state = state.copyWith(
          isOtpSent: false,
          pendingEmail: null,
          isLoading: false,
          error: null,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response['message'] ?? 'Invalid OTP',
        );
        return false;
      }
    } catch (error) {
      state = state.copyWith(isLoading: false, error: _mapError(error));
      return false;
    }
  }

  /// Clear OTP state
  void clearOtpState() {
    state = state.copyWith(isOtpSent: false, pendingEmail: null, error: null);
  }

  /// Logout
  Future<void> logout() async {
    try {
      await StorageService.clearAllAuthData();
      state = AuthState.initial();

      try {
        ref.read(profileControllerProvider.notifier).logout();
      } catch (e) {
        if (kDebugMode) {
          print('⚠️ Profile controller error during logout: $e');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Logout error: $e');
      }
      state = AuthState.initial();
    }
  }

  /// Update the current token in the state (called by interceptor)
  void updateToken(String newToken) {
    print('🔄 AuthProvider.updateToken called with new token');
    print('  - Previous isAuthenticated: ${state.isAuthenticated}');
    print('  - Previous token: ${state.token?.substring(0, 20)}...');
    print('  - New token: ${newToken.substring(0, 20)}...');

    state = state.copyWith(
      token: newToken,
      isAuthenticated:
          true, // Ensure user is marked as authenticated after token refresh
    );

    print('  - New isAuthenticated: ${state.isAuthenticated}');
    print('✅ Token updated successfully in auth provider');
  }

  /// Refresh user data from the backend
  Future<void> refreshUserData() async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        return;
      }

      final userData = await _apiService.getCurrentUserFromMeEndpoint(token);
      final user = UserModel.fromJson(userData);

      await StorageService.saveUser(user);
      state = state.copyWith(user: user);

      ref
          .read(profileControllerProvider.notifier)
          .setProfile(user.username, user.email, user.phone);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error refreshing user data: $e');
      }
    }
  }

  /// Extract tokens from login/register response
  Map<String, String?> _extractTokensFromResponse(
    Map<String, dynamic> response,
  ) {
    String? accessToken;
    String? refreshToken;

    // Try different token keys for access token
    if (response.containsKey('access')) {
      accessToken = response['access']?.toString();
    } else if (response.containsKey('token')) {
      accessToken = response['token']?.toString();
    } else if (response.containsKey('key')) {
      accessToken = response['key']?.toString();
    }

    // Try to get refresh token
    if (response.containsKey('refresh')) {
      refreshToken = response['refresh']?.toString();
    }

    return {'access': accessToken, 'refresh': refreshToken};
  }

  /// Check if JWT token is expired
  bool _isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return true;
      }

      final payload = parts[1];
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

      if (kDebugMode) {
        final expirationTime = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
        print('🕒 Token expires at: $expirationTime, Is expired: $isExpired');
      }

      return isExpired;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error checking token expiration: $e');
      }
      return false; // If we can't decode, assume it's valid and let the server decide
    }
  }

  String _mapError(Object error) {
    final errorString = error.toString();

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

    // Don't check expiration here - let the interceptor handle it
    return true;
  }

  /// Check existing token on app startup
  Future<void> _checkExistingToken() async {
    try {
      final token = await StorageService.getToken();
      final refreshToken = await StorageService.getRefreshToken();
      final storedUser = await StorageService.getUser();

      print('🔍 AuthNotifier: Checking existing token on startup');
      print('  - Token exists: ${token != null && token.isNotEmpty}');
      print(
        '  - Refresh token exists: ${refreshToken != null && refreshToken.isNotEmpty}',
      );
      print('  - Stored user exists: ${storedUser != null}');

      if (token != null && token.isNotEmpty && storedUser != null) {
        // Check if token is expired
        if (_isTokenExpired(token)) {
          if (kDebugMode) {
            print('🔄 Access token expired, checking refresh token...');
          }

          // If we have a refresh token, let the interceptor handle the refresh
          if (refreshToken != null && refreshToken.isNotEmpty) {
            if (kDebugMode) {
              print(
                '✅ Refresh token available, will be used by interceptor if needed',
              );
            }

            // Set authenticated state - interceptor will handle token refresh on first API call
            print(
              '✅ AuthNotifier: Setting user as authenticated (expired token, but refresh available)',
            );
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
              if (kDebugMode) {
                print('⚠️ Profile controller error: $e');
              }
            }
            return;
          } else {
            // No refresh token, clear auth data
            await _clearStoredAuthData();
            return;
          }
        }

        // Token is still valid
        print('✅ AuthNotifier: Setting user as authenticated (valid token)');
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
          if (kDebugMode) {
            print('⚠️ Profile controller error: $e');
          }
        }
      } else {
        print(
          '❌ AuthNotifier: No valid token or user data found, clearing auth data',
        );
        await _clearStoredAuthData();
      }
    } catch (error) {
      if (kDebugMode) {
        print('❌ Error checking existing token: $error');
      }
      print('❌ AuthNotifier: Error during token check, clearing auth data');
      await _clearStoredAuthData();
    }
  }

  Future<void> _clearStoredAuthData() async {
    try {
      await StorageService.clearAllAuthData();
      state = AuthState.initial();
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing stored auth data: $e');
      }
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(apiServiceProvider), ref);
});
