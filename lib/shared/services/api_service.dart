import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://10.0.2.2:8000/api',
    ), // baseURL from your backend
  );

  Future<String> login(String email, String password) async {
    try {
      final response = await _dio.post(
        'http://10.0.2.2:8000/api/auth/user/login/',
        data: {'email_or_username': email, 'password': password},
      );

      // Assuming the API response looks like:
      // {
      //   "token": "<your-token>"
      // }
      return response.data['token'].toString();
    } on DioException catch (error) {
      debugPrint(error.toString());
      throw Exception(error.response?.data['error'] ?? 'Login failed');
    }
  } // Inside your API service class

  Future<void> register(
    String username,
    String email,
    String phone,
    String password,
    String role,
  ) async {
    try {
      await _dio.post(
        'http://10.0.2.2:8000/api/auth/user/register/',
        data: {
          "username": username,
          "email": email,
          "phone": phone,
          "password": password,
          "role": role,
        },
      );
    } on DioException catch (error) {
      debugPrint(error.toString());
      debugPrint(error.response.toString());
      throw Exception(error.response?.data['error'] ?? 'Registration failed');
    }
  }
}

final apiServiceProvider = Provider((ref) => ApiService());
