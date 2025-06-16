import 'package:caracess/shared/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthState {
  final bool isAuthenticated;
  final String? token;
  final String? error;

  AuthState({this.isAuthenticated = false, this.error, this.token});

  // An initial state with not authenticated
  factory AuthState.initial() =>
      AuthState(isAuthenticated: false, token: null, error: null);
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

  Future<void> register(
    String username,
    String email,
    String phone,
    String password,
    String role,
  ) async {
    try {
      state = AuthState.initial();
      await _apiService.register(username, email, phone, password, role);
      // You can subsequently perform a login here if you'd wish
      // or just show a "Registration successful" message
    } catch (error) {
      state = AuthState(isAuthenticated: false, error: error.toString());
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(apiServiceProvider));
});
