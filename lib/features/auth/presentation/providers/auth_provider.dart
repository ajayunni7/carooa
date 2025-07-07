import 'package:caracess/features/auth/data/models/user_model.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  final bool isAuthenticated;
  final String? token;
  final String? error;
  final UserModel? user;

  AuthState({this.isAuthenticated = false, this.error, this.token, this.user});

  factory AuthState.initial() =>
      AuthState(isAuthenticated: false, token: null, error: null, user: null);

  AuthState copyWith({
    bool? isAuthenticated,
    String? token,
    String? error,
    UserModel? user,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      token: token ?? this.token,
      error: error ?? this.error,
      user: user ?? this.user,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._apiService) : super(AuthState.initial()) {
    // You can perform some initial checks here if needed
  }

  final ApiService _apiService;

  Future<void> login(String email, String password) async {
    try {
      state = AuthState.initial();
      final token = await _apiService.login(email, password);
      state = AuthState(isAuthenticated: true, token: token);
    } catch (error) {
      state = AuthState(isAuthenticated: false, error: error.toString());
    }
  }

  // Inside AuthNotifier
  // Inside AuthNotifier
  Future<bool> register(
    String username,
    String email,
    String phone,
    String password,
    String role,
  ) async {
    try {
      state = AuthState.initial().copyWith(error: '');
      final response = await _apiService.register(
        username,
        email,
        phone,
        password,
        role,
      );

      // If we reach here without error, we consider it a success.
      return true;
    } catch (error) {
      state = AuthState(isAuthenticated: false, error: error.toString());
      return false;
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(apiServiceProvider));
});
