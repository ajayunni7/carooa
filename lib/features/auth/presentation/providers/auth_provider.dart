// lib/features/auth/presentation/providers/auth_provider.dart - Enhanced with interceptor integration
import 'dart:convert';
import 'dart:math';

import 'package:caracess/features/auth/data/models/user_model.dart';
import 'package:caracess/features/auth/data/services/google_auth_service.dart';
import 'package:caracess/features/profile/presentation/controller/profile_controller.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

      final String? fcmToken = await _fetchFcmToken(debugContext: 'login');
      String? fcmTokenToSend = fcmToken;

      if (fcmToken != null && fcmToken.isNotEmpty) {
        try {
          final storedFcmToken = await StorageService.getFcmToken();
          if (storedFcmToken != null && storedFcmToken == fcmToken) {
            fcmTokenToSend = null;
            if (kDebugMode) {
              debugPrint('📦 Skipping FCM token upload; unchanged from stored value');
            }
          }
        } catch (_) {
          // Ignore storage read issues; fallback to sending token.
        }
      }

      final Map<String, dynamic> response = await _apiService.login(
        email,
        password,
        fcmToken: fcmTokenToSend,
      );

      // Extract tokens from response
      final tokens = _extractTokensFromResponse(response);

      if (tokens['access'] == null) {
        throw Exception("No access token found in response");
      }

      // Save tokens
      await StorageService.saveToken(tokens['access']!);

      if (tokens['refresh'] != null) {
        await StorageService.saveRefreshToken(tokens['refresh']!);
      }

      if (fcmToken != null && fcmToken.isNotEmpty) {
        await StorageService.saveFcmToken(fcmToken);
      } else {
        await StorageService.removeFcmToken();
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

      final normalizedUser = user.copyWith(
        profileImage: _resolveProfileImageUrl(user.profileImage),
      );

      await StorageService.saveUser(normalizedUser);

      state = state.copyWith(
        isAuthenticated: true,
        token: tokens['access'],
        user: normalizedUser,
        isLoading: false,
        error: null,
      );

      try {
        ref.read(profileControllerProvider.notifier).setProfile(
              normalizedUser.username,
              normalizedUser.email,
              normalizedUser.phone,
              profileImageUrl: normalizedUser.profileImage,
            );
      } catch (_) {
        // Ignore profile initialization failures; authentication succeeded.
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
      final String? fcmToken = await _fetchFcmToken(debugContext: 'google_login');

      final accessToken = tokens['access']!;
      final refreshToken = tokens['refresh'] ?? '';

      await StorageService.saveToken(accessToken);
      if (refreshToken.isNotEmpty) {
        await StorageService.saveRefreshToken(refreshToken);
      }

      if (fcmToken != null && fcmToken.isNotEmpty) {
        await StorageService.saveFcmToken(fcmToken);
      } else {
        await StorageService.removeFcmToken();
      }

      final userData = await _apiService.getCurrentUserFromMeEndpoint(
        accessToken,
      );
      final user = UserModel.fromJson(userData);
      final normalizedUser = user.copyWith(
        profileImage: _resolveProfileImageUrl(user.profileImage),
      );

      await StorageService.saveUser(normalizedUser);

      state = state.copyWith(
        isAuthenticated: true,
        token: accessToken,
        user: normalizedUser,
        isLoading: false,
      );

      ref.read(profileControllerProvider.notifier).setProfile(
            normalizedUser.username,
            normalizedUser.email,
            normalizedUser.phone,
            profileImageUrl: normalizedUser.profileImage,
          );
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
      state = state.copyWith(isLoading: true, error: null);

      // Try to include device token but don't fail if unavailable
      String? deviceToken;
      try {
        // Defer import to avoid platform issues; dynamic via Firebase Messaging
        // ignore: avoid_dynamic_calls
        final messaging = await Future.sync(() => FirebaseMessaging.instance);
        String? apns = await messaging.getAPNSToken();
        if (apns == null) {
          // Simulator often has none; still attempt FCM which may work on Android
          deviceToken = await messaging.getToken();
        } else {
          deviceToken = await messaging.getToken();
        }
      } catch (_) {
        // As a last resort, use a stable placeholder so backend field is present
        deviceToken = null;
      }

      // If still unavailable, generate a deterministic fallback for simulator/testing
      if (deviceToken == null || deviceToken.isEmpty) {
        final random = Random();
        deviceToken =
            'sim-${DateTime.now().millisecondsSinceEpoch}-${random.nextInt(1 << 32)}';
      }

      await _apiService.register(
        username,
        email,
        phone,
        password,
        deviceToken: deviceToken,
      );

      // On successful registration, do not log in, just stop loading
      state = state.copyWith(isLoading: false);
      return true; // Indicate success
    } catch (error) {
      state = state.copyWith(
        isAuthenticated: false,
        error: _mapError(error),
        isLoading: false,
      );
      return false;
    }
  }

  /// Verify Email
  Future<bool> verifyEmail(String email, String otp) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _apiService.verifyEmail(email, otp);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (error) {
      state = state.copyWith(error: _mapError(error), isLoading: false);
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    state = state.copyWith(isLoading: true, error: null);

    final String? fcmToken =
        await _fetchFcmToken(fallbackToStored: true, debugContext: 'logout');

    String? errorMessage;

    try {
      await _apiService.logout(fcmToken: fcmToken);
    } catch (apiError) {
      if (kDebugMode) {
        debugPrint('❌ Logout API failed: $apiError');
      }

      String message = 'Logout failed. Please try again.';
      if (apiError is DioException) {
        final data = apiError.response?.data;
        if (data is Map<String, dynamic>) {
          message = data['detail']?.toString() ??
              data['message']?.toString() ??
              message;
        } else if (apiError.message != null) {
          message = apiError.message!;
        }
      }

      errorMessage = message;
    }

    try {
      await StorageService.clearAllAuthData();
    } catch (storageError) {
      if (kDebugMode) {
        debugPrint('⚠️ Failed to clear auth storage during logout: $storageError');
      }
    }

    state = AuthState.initial();

    try {
      ref.read(profileControllerProvider.notifier).logout();
    } catch (_) {
      // No additional action required if profile controller logout fails.
    }

    if (errorMessage != null) {
      state = state.copyWith(error: errorMessage);
    }
  }

  /// Update the current token in the state (called by interceptor)
  void updateToken(String newToken) {
    state = state.copyWith(
      token: newToken,
      isAuthenticated:
          true, // Ensure user is marked as authenticated after token refresh
    );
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
      final normalizedUser = user.copyWith(
        profileImage: _resolveProfileImageUrl(user.profileImage),
      );

      await StorageService.saveUser(normalizedUser);
      state = state.copyWith(user: normalizedUser);

      ref.read(profileControllerProvider.notifier).setProfile(
            normalizedUser.username,
            normalizedUser.email,
            normalizedUser.phone,
            profileImageUrl: normalizedUser.profileImage,
          );
    } catch (_) {
      // Silently ignore profile refresh errors; core auth state is already updated.
    }
  }

  Future<String?> _fetchFcmToken({
    bool fallbackToStored = false,
    String debugContext = 'login',
  }) async {
    String? fcmToken;

    try {
      final messaging = await Future.sync(() => FirebaseMessaging.instance);
      fcmToken = await messaging.getToken();

      if ((fcmToken == null || fcmToken.isEmpty)) {
        final apns = await messaging.getAPNSToken();
        if (apns != null && apns.isNotEmpty) {
          fcmToken = await messaging.getToken();
        }
      }

      if (fcmToken != null && fcmToken.isNotEmpty) {
        if (kDebugMode) {
          debugPrint('📲 Retrieved FCM token for $debugContext');
        }
        return fcmToken;
      }
    } catch (fcmError) {
      if (kDebugMode) {
        debugPrint('⚠️ Failed to fetch FCM token for $debugContext: $fcmError');
      }
    }

    if (fallbackToStored) {
      final cachedToken = await StorageService.getFcmToken();
      if (cachedToken != null && cachedToken.isNotEmpty) {
        if (kDebugMode) {
          debugPrint('📦 Using cached FCM token for $debugContext');
        }
        return cachedToken;
      }
    }

    if (kDebugMode) {
      debugPrint(
        '⚠️ FCM token unavailable for $debugContext${fallbackToStored ? ' (including cache)' : ''}',
      );
    }
    return null;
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

      return isExpired;
    } catch (_) {
      return false; // If we can't decode, assume it's valid and let the server decide
    }
  }

  String? _resolveProfileImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return null;
    }

    final parsedUri = Uri.tryParse(imagePath);
    if (parsedUri != null && parsedUri.hasScheme) {
      return imagePath;
    }

    final baseUrl = _apiService.dio.options.baseUrl;
    final baseUri = Uri.tryParse(
      baseUrl.endsWith('/') ? baseUrl : '$baseUrl/',
    );

    if (baseUri == null) {
      return imagePath;
    }

    final sanitizedPath = imagePath.startsWith('/')
        ? imagePath.substring(1)
        : imagePath;

    return baseUri.resolve(sanitizedPath).toString();
  }

  String _mapError(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      final requestPath = error.requestOptions.path.toLowerCase();
      final statusCode = error.response?.statusCode;

      if (statusCode == 400 && requestPath.contains('verify')) {
        return 'Invalid OTP. Please try again.';
      }

      String? backendMessage = _extractFirstErrorMessage(data);

      if (backendMessage != null && backendMessage.isNotEmpty) {
        final normalized = backendMessage.toLowerCase();
        if (normalized.contains('otp') || normalized.contains('verification code')) {
          return 'Invalid OTP. Please try again.';
        }
        if (normalized.contains('username')) {
          // Some backends return "Invalid username" when OTP is wrong.
          return 'Invalid OTP. Please try again.';
        }
        return backendMessage;
      }
    }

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
    } else if (errorString.toLowerCase().contains('otp')) {
      return 'Invalid OTP. Please try again.';
    } else if (errorString.toLowerCase().contains('username')) {
      return 'Invalid OTP. Please try again.';
    } else if (errorString.contains('network') ||
        errorString.contains('connection')) {
      return 'Network error. Please check your internet connection.';
    } else if (errorString.contains('timeout')) {
      return 'Request timeout. Please try again.';
    }
    return 'An unexpected error occurred. Please try again.';
  }

  String? _extractFirstErrorMessage(dynamic data) {
    if (data == null) {
      return null;
    }

    if (data is String) {
      final trimmed = data.trim();
      return trimmed.isNotEmpty ? trimmed : null;
    }

    if (data is Map) {
      for (final entry in data.entries) {
        final key = entry.key?.toString().toLowerCase() ?? '';
        final value = entry.value;

        if (key == 'detail' || key == 'message') {
          final message = _extractFirstErrorMessage(value);
          if (message != null) {
            return message;
          }
        }

        if (key.contains('otp') || key.contains('code')) {
          final message = _extractFirstErrorMessage(value);
          if (message != null) {
            return message;
          }
        }

        final nested = _extractFirstErrorMessage(value);
        if (nested != null) {
          return nested;
        }
      }
    }

    if (data is Iterable) {
      for (final element in data) {
        final nested = _extractFirstErrorMessage(element);
        if (nested != null) {
          return nested;
        }
      }
    }

    return null;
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

      if (token != null && token.isNotEmpty && storedUser != null) {
        final normalizedUser = storedUser.copyWith(
          profileImage: _resolveProfileImageUrl(storedUser.profileImage),
        );

        await StorageService.saveUser(normalizedUser);

        // Check if token is expired
        if (_isTokenExpired(token)) {
          // If we have a refresh token, let the interceptor handle the refresh
          if (refreshToken != null && refreshToken.isNotEmpty) {
            // Set authenticated state - interceptor will handle token refresh on first API call
            state = state.copyWith(
              isAuthenticated: true,
              token: token,
              user: normalizedUser,
            );

            try {
              ref.read(profileControllerProvider.notifier).setProfile(
                    normalizedUser.username,
                    normalizedUser.email,
                    normalizedUser.phone,
                    profileImageUrl: normalizedUser.profileImage,
                  );
            } catch (_) {
              // Ignore profile initialization failures during refresh.
            }
            return;
          } else {
            // No refresh token, clear auth data
            await _clearStoredAuthData();
            return;
          }
        }

        // Token is still valid
        state = state.copyWith(
          isAuthenticated: true,
          token: token,
          user: normalizedUser,
        );

        try {
          ref.read(profileControllerProvider.notifier).setProfile(
                normalizedUser.username,
                normalizedUser.email,
                normalizedUser.phone,
                profileImageUrl: normalizedUser.profileImage,
              );
        } catch (_) {
          // Ignore profile initialization failures during startup.
        }
      } else {
        await _clearStoredAuthData();
      }
    } catch (_) {
      await _clearStoredAuthData();
    }
  }

  Future<void> _clearStoredAuthData() async {
    try {
      await StorageService.clearAllAuthData();
      state = AuthState.initial();
    } catch (_) {
      // Ignore local storage clearing errors; nothing additional to do.
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(apiServiceProvider), ref);
});
