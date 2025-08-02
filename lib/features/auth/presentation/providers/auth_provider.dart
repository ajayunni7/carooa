import 'package:caracess/features/profile/presentation/controller/profile_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/features/auth/data/models/user_model.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:caracess/features/profile/presentation/controller/profile_controller.dart';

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

  Future<void> _checkExistingToken() async {
    try {
      debugPrint('🔍 Checking existing token...');
      final token = await StorageService.getToken();
      final storedUser = await StorageService.getUser();

      if (token != null && token.isNotEmpty && storedUser != null) {
        debugPrint('✅ Found stored token and user: ${storedUser.username}');

        debugPrint('🔍 STORED USER DETAILS:');
        debugPrint('  - ID: ${storedUser.id}');
        debugPrint('  - Username: "${storedUser.username}"');
        debugPrint('  - Email: "${storedUser.email}"');
        debugPrint('  - Phone: "${storedUser.phone}"');
        debugPrint('  - Phone length: ${storedUser.phone.length}');
        debugPrint('  - Phone isEmpty: ${storedUser.phone.isEmpty}');

        // Check raw stored data too
        try {
          final rawUserData = await StorageService.getRawUserData();
          debugPrint('🔍 RAW STORED USER DATA: $rawUserData');
          if (rawUserData != null) {
            debugPrint('🔍 RAW PHONE FIELD: "${rawUserData['phone']}"');
          }
        } catch (e) {
          debugPrint('⚠️ Could not get raw user data: $e');
        }

        state = state.copyWith(
          isAuthenticated: true,
          token: token,
          user: storedUser,
        );

        debugPrint('🏗️ Setting profile from stored data:');
        debugPrint('  - username: "${storedUser.username}"');
        debugPrint('  - email: "${storedUser.email}"');
        debugPrint('  - phone: "${storedUser.phone}"');

        try {
          ref
              .read(profileControllerProvider.notifier)
              .setProfile(
                storedUser.username,
                storedUser.email,
                storedUser.phone,
              );
        } catch (e) {
          debugPrint('⚠️ Profile controller error: $e');
        }
      } else {
        debugPrint('🔍 No valid stored auth data found');
        debugPrint('  - Token: $token');
        debugPrint('  - User: $storedUser');
        await _clearStoredAuthData();
      }
    } catch (error) {
      debugPrint('❌ Error checking existing token: $error');
      await _clearStoredAuthData();
    }
  }

  Future<void> _clearStoredAuthData() async {
    try {
      await StorageService.removeToken();
      state = AuthState.initial();
    } catch (e) {
      debugPrint('Error clearing stored auth data: $e');
    }
  }

  Future<void> login(String email, String password) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      debugPrint('🔐 Attempting login for: $email');

      final Map<String, dynamic> response = await _apiService.login(
        email,
        password,
      );

      debugPrint('🌐 FULL LOGIN API RESPONSE:');
      debugPrint('${response.toString()}');
      debugPrint('🌐 RESPONSE TYPE: ${response.runtimeType}');
      debugPrint('🌐 RESPONSE KEYS: ${response.keys.toList()}');

      // Check if response has user data
      if (response.containsKey('user')) {
        debugPrint('📱 LOGIN RESPONSE HAS USER DATA:');
        debugPrint('  - User data: ${response['user']}');
        debugPrint('  - User data type: ${response['user'].runtimeType}');
        if (response['user'] is Map) {
          final userData = response['user'] as Map<String, dynamic>;
          debugPrint('  - User data keys: ${userData.keys.toList()}');
          debugPrint('  - Raw phone in user data: "${userData['phone']}"');
        }
      } else {
        debugPrint('📱 LOGIN RESPONSE DOES NOT HAVE USER DATA');
      }

      String? token =
          response['token']?.toString() ??
          response['access']?.toString() ??
          response['key']?.toString();

      if (token == null || token.isEmpty) {
        throw Exception("No token found in response");
      }

      debugPrint('🔑 Extracted token: $token');
      await StorageService.saveToken(token);

      UserModel user;

      if (response.containsKey('user') && response['user'] != null) {
        debugPrint('📱 Using user data from login response');
        debugPrint('📱 Raw user data from API: ${response['user']}');
        user = UserModel.fromJson(response['user']);
        debugPrint('📱 Parsed user from login response: $user');
      } else {
        debugPrint('📱 No user data in login response, fetching from API...');
        try {
          final userData = await _apiService.getCurrentUser(token);
          debugPrint('📱 getCurrentUser API response: $userData');
          debugPrint(
            '📱 getCurrentUser response type: ${userData.runtimeType}',
          );
          debugPrint(
            '📱 getCurrentUser response keys: ${userData.keys.toList()}',
          );
          user = UserModel.fromJson(userData);
          debugPrint('📱 Parsed user from getCurrentUser: $user');
        } catch (apiError) {
          debugPrint('⚠️ Could not fetch user data from API: $apiError');
          debugPrint('⚠️ Creating fallback user - THIS WILL HAVE EMPTY PHONE!');
          user = UserModel(
            id: 1,
            username: email.split('@').first,
            email: email,
            phone: '', // ⚠️ THIS IS THE PROBLEM IF WE REACH HERE!
          );
          debugPrint('📱 Created fallback user: $user');
        }
      }

      debugPrint('💾 About to save user: $user');
      await StorageService.saveUser(user);

      state = state.copyWith(
        isAuthenticated: true,
        token: token,
        user: user,
        isLoading: false,
        error: null,
      );

      debugPrint('🏗️ About to set profile with:');
      debugPrint('  - username: "${user.username}"');
      debugPrint('  - email: "${user.email}"');
      debugPrint('  - phone: "${user.phone}"');
      debugPrint('  - phone length: ${user.phone.length}');
      debugPrint('  - phone isEmpty: ${user.phone.isEmpty}');

      try {
        ref
            .read(profileControllerProvider.notifier)
            .setProfile(user.username, user.email, user.phone);
      } catch (e) {
        debugPrint('⚠️ Profile controller error during login: $e');
      }

      debugPrint('✅ Login completed - Final user: $user');
    } catch (error) {
      debugPrint('❌ Login error: $error');
      await _clearStoredAuthData();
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
      debugPrint('📝 Attempting registration for: $email (Phone: $phone)');

      final Map<String, dynamic> response = await _apiService.register(
        username,
        email,
        phone,
        password,
        role,
      );

      debugPrint('🌐 FULL REGISTER API RESPONSE:');
      debugPrint('${response.toString()}');
      debugPrint('🌐 REGISTER RESPONSE KEYS: ${response.keys.toList()}');

      if (response.containsKey('token')) {
        final token = response['token'].toString();
        await StorageService.saveToken(token);

        UserModel user;

        if (response.containsKey('user') && response['user'] != null) {
          debugPrint('📱 Using user data from registration response');
          debugPrint('📱 Raw registration user data: ${response['user']}');
          user = UserModel.fromJson(response['user']);
          debugPrint('📱 Parsed user from registration: $user');
        } else {
          try {
            debugPrint('📱 Fetching user data from API after registration...');
            final userData = await _apiService.getCurrentUser(token);
            debugPrint('📱 Registration getCurrentUser response: $userData');
            user = UserModel.fromJson(userData);
            debugPrint('📱 Parsed user from registration API: $user');
          } catch (apiError) {
            debugPrint('⚠️ Could not fetch user data from API: $apiError');
            debugPrint('📱 Using provided registration data');
            user = UserModel(
              id: 1,
              username: username,
              email: email,
              phone: phone, // Use the phone provided during registration
            );
            debugPrint('📱 Created user from registration data: $user');
          }
        }

        await StorageService.saveUser(user);

        state = state.copyWith(
          isAuthenticated: true,
          token: token,
          user: user,
          isLoading: false,
        );

        debugPrint('🏗️ Setting profile after registration:');
        debugPrint('  - username: "${user.username}"');
        debugPrint('  - email: "${user.email}"');
        debugPrint('  - phone: "${user.phone}"');

        try {
          ref
              .read(profileControllerProvider.notifier)
              .setProfile(user.username, user.email, user.phone);
        } catch (e) {
          debugPrint('⚠️ Profile controller error during registration: $e');
        }

        return true;
      } else {
        debugPrint('✅ Registration successful, now logging in...');
        await login(email, password);
        return state.isAuthenticated;
      }
    } catch (error) {
      debugPrint('❌ Registration error: $error');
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
      debugPrint('🚪 Logging out user');
      await StorageService.clearAllAuthData();
      state = AuthState.initial();

      try {
        ref.read(profileControllerProvider.notifier).logout();
      } catch (e) {
        debugPrint('⚠️ Profile controller error during logout: $e');
      }

      debugPrint('✅ Logout successful');
    } catch (e) {
      debugPrint('❌ Logout error: $e');
      state = AuthState.initial();
    }
  }

  String _mapError(Object error) {
    final errorString = error.toString();
    debugPrint('🔍 Mapping error: $errorString');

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
    return errorString.replaceAll('Exception: ', '');
  }

  /// Debug method to test your specific token
  Future<void> debugUserFetch() async {
    const token =
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ0b2tlbl90eXBlIjoiYWNjZXNzIiwiZXhwIjoxNzU0MTE2NTI2LCJpYXQiOjE3NTQxMTU5MjYsImp0aSI6IjQwYTUzOGE4NTBjOTQ2MjRiNDUzZWQ0ZGZlNDJmZDZiIiwidXNlcl9pZCI6N30.mxsqeMROzIgmbMjif1X1jxMS7jVrHk0H-Qyx7KYzxn4";

    debugPrint('🧪 DEBUGGING USER FETCH WITH YOUR TOKEN');
    debugPrint('🧪 Token: ${token.substring(0, 50)}...');

    try {
      // Test common Django REST Framework endpoints
      final endpoints = [
        '/auth/user/',
        '/auth/users/me/',
        '/user/',
        '/users/me/',
        '/api/user/',
        '/api/auth/user/',
      ];

      for (String endpoint in endpoints) {
        try {
          debugPrint('🧪 Testing endpoint: $endpoint');
          final result = await _apiService.testSpecificEndpoint(
            token,
            endpoint,
          );

          if (result != null) {
            debugPrint('✅ SUCCESS with endpoint: $endpoint');
            debugPrint('📱 User data: $result');

            // Try to create UserModel from this data
            final user = UserModel.fromJson(result);
            debugPrint('👤 Created user: $user');
            break;
          }
        } catch (e) {
          debugPrint('❌ Failed endpoint $endpoint: $e');
        }
      }

      // Also try the generic getCurrentUser method
      debugPrint('🧪 Testing generic getCurrentUser method...');
      final userData = await _apiService.getCurrentUser(token);
      debugPrint('📱 getCurrentUser result: $userData');

      final user = UserModel.fromJson(userData);
      debugPrint('👤 Final user model: $user');
    } catch (e) {
      debugPrint('❌ Debug fetch failed: $e');
    }
  }

  /// Method to manually test with your token and update state
  Future<void> loginWithToken() async {
    const token =
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ0b2tlbl90eXBlIjoiYWNjZXNzIiwiZXhwIjoxNzU0MTE2NTI2LCJpYXQiOjE3NTQxMTU5MjYsImp0aSI6IjQwYTUzOGE4NTBjOTQ2MjRiNDUzZWQ0ZGZlNDJmZDZiIiwidXNlcl9pZCI6N30.mxsqeMROzIgmbMjif1X1jxMS7jVrHk0H-Qyx7KYzxn4";

    try {
      state = state.copyWith(isLoading: true, error: null);
      debugPrint('🔐 Testing login with your JWT token');

      // Save the token
      await StorageService.saveToken(token);

      // Fetch user data
      final userData = await _apiService.getCurrentUser(token);
      debugPrint('📱 Fetched user data: $userData');

      // Create user model
      final user = UserModel.fromJson(userData);
      debugPrint('👤 Created user model: $user');

      // Save user
      await StorageService.saveUser(user);

      // Update state
      state = state.copyWith(
        isAuthenticated: true,
        token: token,
        user: user,
        isLoading: false,
      );

      // Update profile
      ref
          .read(profileControllerProvider.notifier)
          .setProfile(user.username, user.email, user.phone);

      debugPrint('✅ Token login successful');
    } catch (e) {
      debugPrint('❌ Token login failed: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Check if your token is still valid
  Future<bool> validateCurrentToken() async {
    const token =
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ0b2tlbl90eXBlIjoiYWNjZXNzIiwiZXhwIjoxNzU0MTE2NTI2LCJpYXQiOjE3NTQxMTU5MjYsImp0aSI6IjQwYTUzOGE4NTBjOTQ2MjRiNDUzZWQ0ZGZlNDJmZDZiIiwidXNlcl9pZCI6N30.mxsqeMROzIgmbMjif1X1jxMS7jVrHk0H-Qyx7KYzxn4";

    // Check if token is expired
    final exp = 1754116526; // From your token payload
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    debugPrint('🕐 Token expiry: $exp');
    debugPrint('🕐 Current time: $now');
    debugPrint('🕐 Token expired: ${now > exp}');

    if (now > exp) {
      debugPrint('❌ Token is expired');
      return false;
    }

    // Test if token works with API
    try {
      await _apiService.getCurrentUser(token);
      debugPrint('✅ Token is valid');
      return true;
    } catch (e) {
      debugPrint('❌ Token validation failed: $e');
      return false;
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(apiServiceProvider), ref);
});
