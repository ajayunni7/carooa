// lib/shared/services/api_service.dart - Enhanced with centralized auth management
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:caracess/routing/app_router.dart';

class ApiService {
  final Ref? _ref;
  late final Dio _dio;
  Dio get dio => _dio;

  ApiService([this._ref]) {
    final String baseUrl;
    if (Platform.isIOS) {
      baseUrl = 'http://127.0.0.1:8000';
    } else {
      baseUrl = 'http://10.0.2.2:8000';
    }

    Future<void> handleForcedLogout() async {
      try {
        await StorageService.clearAllAuthData();

        if (_ref != null) {
          Future.microtask(() {
            try {
              _ref!.read(authProvider.notifier).logout();
            } catch (e) {
              if (kDebugMode) {
                print(
                  '⚠️ Error notifying auth provider during forced logout: $e',
                );
              }
            }

            try {
              _ref!.read(routerProvider).go('/login');
            } catch (e) {
              if (kDebugMode) {
                print('⚠️ Error navigating to login during forced logout: $e');
              }
            }
          });
        }
      } catch (e) {
        if (kDebugMode) {
          print('⚠️ Error during forced logout: $e');
        }
      }
    }

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add the simple interceptor FIRST to catch 401 errors immediately
    print('🔧 Adding simple interceptor...');
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException err, ErrorInterceptorHandler handler) async {
          print(
            '🚨 SIMPLE INTERCEPTOR CALLED! Status: ${err.response?.statusCode}',
          );
          if (kDebugMode) {
            print(
              '🚨 Simple interceptor caught error: ${err.response?.statusCode} for ${err.requestOptions.path}',
            );
          }

          if (err.response?.statusCode == 401) {
            if (kDebugMode) {
              print(
                '🔐 401 error caught by simple interceptor - attempting token refresh',
              );
            }

            // Try to refresh token
            bool refreshSuccess = false;
            try {
              final refreshToken = await StorageService.getRefreshToken();
              if (refreshToken != null && refreshToken.isNotEmpty) {
                if (kDebugMode) {
                  print('🔄 Attempting token refresh...');
                }

                // Create a separate Dio instance for refresh
                final refreshDio = Dio(BaseOptions(baseUrl: baseUrl));

                final response = await refreshDio.post(
                  '/api/token/refresh/',
                  data: {'refresh': refreshToken},
                  options: Options(
                    headers: {
                      'Content-Type': 'application/json',
                      'Accept': 'application/json',
                    },
                  ),
                );

                if (response.statusCode == 200) {
                  final data = response.data as Map<String, dynamic>;
                  if (data.containsKey('access')) {
                    final newToken = data['access'] as String;
                    await StorageService.saveToken(newToken);

                    if (kDebugMode) {
                      print('✅ Token refreshed successfully');
                    }

                    // Retry the original request
                    final newRequest = err.requestOptions.copyWith(
                      headers: {
                        ...err.requestOptions.headers,
                        'Authorization': 'JWT $newToken',
                      },
                    );

                    try {
                      refreshSuccess = true;
                      final retryResponse = await _dio.fetch(newRequest);
                      handler.resolve(retryResponse);
                      return;
                    } catch (retryError) {
                      if (kDebugMode) {
                        print('❌ Retry failed: $retryError');
                      }
                    }
                  }
                }
              }
            } catch (refreshError) {
              if (kDebugMode) {
                print('❌ Token refresh failed: $refreshError');
              }
            }

            if (!refreshSuccess) {
              await handleForcedLogout();
            }

            handler.next(err);
            return;
          } else if (err.response?.statusCode == 405) {
            if (kDebugMode) {
              print(
                '🚫 405 Method Not Allowed error - endpoint may not support POST',
              );
            }
          }

          handler.next(err);
        },
      ),
    );

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: true,
          responseHeader: false,
          logPrint: (object) {
            print('🌐 API: $object');
          },
        ),
      );
    }

    if (kDebugMode) {
      print('🔧 ApiService initialized with baseUrl: $baseUrl');
      print('🔧 Total interceptors: ${_dio.interceptors.length}');
      for (int i = 0; i < _dio.interceptors.length; i++) {
        print('🔧 Interceptor $i: ${_dio.interceptors[i].runtimeType}');
      }
    }
  }

  /// Setup auth interceptor with WidgetRef - MUST be called after provider initialization
  void setupAuthInterceptor(WidgetRef ref) {
    if (kDebugMode) {
      print('🔐 ApiService: Auth interceptor already set up in constructor');
    }
    // Auth interceptor is already set up in constructor
  }

  /// Enhanced login method that tries multiple endpoints to get refresh tokens
  Future<Map<String, dynamic>> login(
    String email,
    String password, {
    String? fcmToken,
  }) async {
    if (kDebugMode) {
      print('🔑 Attempting login for: $email');
    }

    // Try different login endpoints that might return refresh tokens
    final loginEndpoints = [
      {
        'url': '/api/auth/user/login/',
        'data': {'email_or_username': email, 'password': password},
      },
      {
        'url': '/api/token/',
        'data': {
          'username': email,
          'password': password,
        }, // JWT typically uses username
      },
      {
        'url': '/api/auth/token/',
        'data': {'username': email, 'password': password},
      },
      {
        'url': '/api/auth/login/',
        'data': {'email': email, 'password': password},
      },
    ];

    Exception? lastException;

    for (var endpoint in loginEndpoints) {
      try {
        if (kDebugMode) {
          print('🔍 Trying login endpoint: ${endpoint['url']}');
        }

        final requestData = Map<String, dynamic>.from(
          endpoint['data'] as Map<String, dynamic>,
        );

        if (endpoint['url'] == '/api/auth/user/login/' &&
            fcmToken != null &&
            fcmToken.isNotEmpty) {
          requestData['fcm_token'] = fcmToken;
          if (kDebugMode) {
            print('📲 Attaching FCM token to login request');
          }
        }

        final response = await _dio.post(
          endpoint['url'] as String,
          data: requestData,
        );

        if (kDebugMode) {
          print('✅ Login response from ${endpoint['url']}: ${response.data}');
          print('📋 Response keys: ${(response.data as Map).keys.toList()}');
        }

        final data = response.data as Map<String, dynamic>;

        // Check if this response has both access and refresh tokens
        if (data.containsKey('access') && data.containsKey('refresh')) {
          if (kDebugMode) {
            print('🎉 Found endpoint with both tokens: ${endpoint['url']}');
          }
          return data;
        }

        // If this is the JWT token endpoint, try to get refresh token separately
        if (endpoint['url'] == '/api/token/' && data.containsKey('access')) {
          if (kDebugMode) {
            print('🔄 JWT endpoint found, checking for refresh capability...');
          }
          return data; // Return what we have, refresh might be handled differently
        }

        // For other endpoints, try to use the response if it has a token
        if (data.containsKey('token') ||
            data.containsKey('access') ||
            data.containsKey('key')) {
          if (kDebugMode) {
            print('✅ Found working endpoint: ${endpoint['url']}');
          }
          return data;
        }
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        if (kDebugMode) {
          print('❌ Login failed for ${endpoint['url']}: $e');
        }
        continue;
      }
    }

    // If all endpoints fail, throw the last error
    throw lastException ?? Exception('All login endpoints failed');
  }

  /// Register method - Updated to match new API endpoint structure
  Future<Map<String, dynamic>> register(
    String username,
    String email,
    String phone,
    String password, {
    String? deviceToken,
  }) async {
    if (kDebugMode) {
      print('📝 ===== REGISTRATION START =====');
      print('📝 Username: $username');
      print('📝 Email: $email');
      print('📝 Phone: $phone');
      print('📝 Password: ${password.length} characters');
      print('📝 Endpoint: /api/auth/user/register/');
      print(
        '📝 Request data: {"username": "$username", "email": "$email", "phone": "$phone", "password": "${password.length} chars"}',
      );
    }

    final response = await _dio.post(
      '/api/auth/user/register/',
      data: {
        "username": username,
        "email": email,
        "phone": phone,
        "password": password,
        if (deviceToken != null && deviceToken.isNotEmpty)
          "device_token": deviceToken,
      },
    );

    if (kDebugMode) {
      print('✅ Registration response: ${response.data}');
    }

    return response.data as Map<String, dynamic>;
  }

  /// Logout current session, optionally unregistering the device FCM token
  Future<void> logout({String? fcmToken}) async {
    final authToken = await StorageService.getToken();
    final refreshToken = await StorageService.getRefreshToken();

    if (kDebugMode) {
      if (refreshToken == null || refreshToken.isEmpty) {
        print('⚠️ Logout invoked without stored refresh token.');
      }
    }

    try {
      await _dio.post(
        '/api/auth/user/logout/',
        data: {
          if (fcmToken != null && fcmToken.isNotEmpty) 'fcm_token': fcmToken,
          'refresh': refreshToken ?? '',
        },
        options: Options(
          headers: {
            if (authToken != null && authToken.isNotEmpty)
              'Authorization': 'JWT $authToken',
          },
        ),
      );
    } on DioException {
      rethrow;
    } catch (e) {
      throw DioException(
        requestOptions: RequestOptions(path: '/api/auth/user/logout/'),
        error: e,
      );
    }
  }

  /// Verify email with OTP
  Future<Map<String, dynamic>> verifyEmail(String email, String otp) async {
    if (kDebugMode) {
      print('📧 Verifying email: $email with OTP');
    }

    final response = await _dio.post(
      '/api/auth/user/Verify/',
      data: {"email_or_username": email, "otp": otp},
    );

    if (kDebugMode) {
      print('✅ Email verification response: ${response.data}');
    }

    return response.data as Map<String, dynamic>;
  }

  /// Get current user from the /me endpoint
  Future<Map<String, dynamic>> getCurrentUserFromMeEndpoint(
    String token,
  ) async {
    if (kDebugMode) {
      print('👤 Fetching user from /me endpoint');
    }

    // The interceptor will automatically add the JWT token
    final response = await _dio.get('/api/auth/user/me/');

    if (kDebugMode) {
      print('👤 User data received: ${response.data}');
    }

    return response.data as Map<String, dynamic>;
  }

  /// Get current user (fallback method)
  Future<Map<String, dynamic>> getCurrentUser(String token) async {
    if (kDebugMode) {
      print('👤 Fetching user with fallback method');
    }

    // Try different user endpoints
    final endpoints = [
      '/api/auth/user/me/',
      '/api/auth/user/',
      '/auth/user/',
      '/api/user/',
      '/user/profile/',
      '/profile/',
    ];

    Exception? lastException;

    for (String endpoint in endpoints) {
      try {
        final response = await _dio.get(endpoint);

        if (response.statusCode == 200 && response.data != null) {
          final data = response.data as Map<String, dynamic>;

          // If user object is nested, extract it
          if (data.containsKey('user') &&
              data['user'] is Map<String, dynamic>) {
            return data['user'] as Map<String, dynamic>;
          }

          // If the response itself looks like a user object, return it
          if (data.containsKey('email') || data.containsKey('username')) {
            return data;
          }
        }
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        if (kDebugMode) {
          print('❌ Failed to get user from $endpoint: $e');
        }
        continue;
      }
    }

    throw lastException ?? Exception('All user endpoints failed');
  }

  /// Refresh JWT token using refresh token - Called by interceptor
  Future<Map<String, dynamic>?> refreshToken(String refreshToken) async {
    if (kDebugMode) {
      print('🔄 Refreshing token...');
    }

    // Create a separate Dio instance to avoid interceptor loops
    final refreshDio = Dio(
      BaseOptions(
        baseUrl: _dio.options.baseUrl,
        connectTimeout: _dio.options.connectTimeout,
        receiveTimeout: _dio.options.receiveTimeout,
      ),
    );

    final refreshEndpoints = [
      '/api/token/refresh/',
      '/api/auth/token/refresh/',
      '/api/token/refresh',
      '/api/auth/refresh/',
    ];

    for (String endpoint in refreshEndpoints) {
      try {
        final response = await refreshDio.post(
          endpoint,
          data: {'refresh': refreshToken},
          options: Options(
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );

        if (response.statusCode == 200) {
          if (kDebugMode) {
            print('✅ Token refresh successful from $endpoint');
          }
          return response.data as Map<String, dynamic>;
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Refresh failed for $endpoint: $e');
        }
        continue;
      }
    }

    if (kDebugMode) {
      print('❌ All refresh endpoints failed');
    }
    return null;
  }

  /// Test endpoint for debugging
  Future<Map<String, dynamic>?> testEndpoint(String endpoint) async {
    try {
      final response = await _dio.get(endpoint);
      return response.data as Map<String, dynamic>?;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Test endpoint $endpoint failed: $e');
      }
      return null;
    }
  }

  /// Get refresh token for existing access token (if supported by backend)
  Future<Map<String, dynamic>?> getRefreshToken(String accessToken) async {
    try {
      // This is uncommon, but some backends support converting access tokens to refresh tokens
      final response = await _dio.post(
        '/api/token/obtain_refresh/',
        data: {'access': accessToken},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Get refresh token failed: $e');
      }
    }
    return null;
  }

  /// Send OTP for email verification
  Future<Map<String, dynamic>> sendOtp(String email) async {
    if (kDebugMode) {
      print('📧 ===== SEND OTP START =====');
      print('📧 Email: $email');
      print('📧 Endpoint: /api/auth/otp/send_otp/');
      print('📧 Request data: {"email": "$email"}');
    }

    try {
      final response = await _dio.post(
        '/api/auth/otp/send_otp/',
        data: {"email": email},
      );

      if (kDebugMode) {
        print('✅ Send OTP SUCCESS!');
        print('✅ Response status: ${response.statusCode}');
        print('✅ Response data: ${response.data}');
        print('📧 ===== SEND OTP END =====');
      }

      return response.data as Map<String, dynamic>;
    } catch (error) {
      if (kDebugMode) {
        print('❌ Send OTP FAILED!');
        print('❌ Error: $error');
        if (error is DioException) {
          print('❌ Status code: ${error.response?.statusCode}');
          print('❌ Response data: ${error.response?.data}');
        }
        print('📧 ===== SEND OTP END =====');
      }
      rethrow;
    }
  }

  /// Verify OTP for email verification
  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    if (kDebugMode) {
      print('🔐 ===== VERIFY OTP START =====');
      print('🔐 Email: $email');
      print('🔐 OTP Code: $otp');
      print('🔐 Endpoint: /api/auth/otp/verify_otp/');
      print('🔐 Request data: {"email": "$email", "otp": "$otp"}');
    }

    try {
      final response = await _dio.post(
        '/api/auth/otp/verify_otp/',
        data: {"email": email, "otp": otp},
      );

      if (kDebugMode) {
        print('✅ Verify OTP SUCCESS!');
        print('✅ Response status: ${response.statusCode}');
        print('✅ Response data: ${response.data}');
        print('🔐 ===== VERIFY OTP END =====');
      }

      return response.data as Map<String, dynamic>;
    } catch (error) {
      if (kDebugMode) {
        print('❌ Verify OTP FAILED!');
        print('❌ Error: $error');
        if (error is DioException) {
          print('❌ Status code: ${error.response?.statusCode}');
          print('❌ Response data: ${error.response?.data}');
        }
        print('🔐 ===== VERIFY OTP END =====');
      }
      rethrow;
    }
  }
}

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(ref);
});
