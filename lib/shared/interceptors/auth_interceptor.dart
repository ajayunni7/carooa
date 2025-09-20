// lib/shared/interceptors/auth_interceptor.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart'
    as auth;

class AuthInterceptor extends QueuedInterceptorsWrapper {
  final WidgetRef ref;
  final Dio dio;
  bool _isRefreshing = false;
  final List<({RequestOptions request, ErrorInterceptorHandler handler})>
  _queuedRequests = [];

  AuthInterceptor(this.ref, this.dio);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (kDebugMode) {
      print('🔑 AuthInterceptor onRequest called for: ${options.path}');
    }

    // Add token to all requests (except refresh token requests)
    if (!options.path.contains('/token/refresh/')) {
      final token = await StorageService.getToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'JWT $token';
        if (kDebugMode) {
          print(
            '🔑 AuthInterceptor: Added JWT token to request: ${options.path}',
          );
          print('🔑 Token preview: ${token.substring(0, 20)}...');
        }
      } else {
        if (kDebugMode) {
          print(
            '❌ AuthInterceptor: No token available for request: ${options.path}',
          );
        }
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (kDebugMode) {
      print(
        '🚨 AuthInterceptor onError called: ${err.response?.statusCode} for ${err.requestOptions.path}',
      );
      print('🚨 Error details: ${err.message}');
      print('🚨 Error type: ${err.type}');
      print('🚨 Error response: ${err.response?.data}');
    }

    // Check if this is a 401 error and not a refresh token request
    if (err.response?.statusCode == 401 &&
        !err.requestOptions.path.contains('/token/refresh/') &&
        !err.requestOptions.path.contains('/api/token/refresh/')) {
      if (kDebugMode) {
        print('🔐 401 Unauthorized detected - attempting token refresh');
        print('🔐 Request path: ${err.requestOptions.path}');
      }

      // If we're already refreshing, queue this request
      if (_isRefreshing) {
        if (kDebugMode) {
          print('🔄 Token refresh in progress, queueing request');
        }
        _queuedRequests.add((request: err.requestOptions, handler: handler));
        return; // Don't call handler.next() or handler.reject() yet
      }

      _isRefreshing = true;

      try {
        final refreshSuccess = await _refreshToken();

        if (refreshSuccess) {
          if (kDebugMode) {
            print('✅ Token refresh successful - retrying original request');
          }

          // Retry the original failed request
          try {
            final retryResponse = await _retryRequest(err.requestOptions);
            handler.resolve(retryResponse);
          } catch (retryError) {
            if (kDebugMode) {
              print('❌ Failed to retry original request: $retryError');
            }
            handler.reject(err);
          }

          // Retry all queued requests
          await _retryQueuedRequests();
        } else {
          if (kDebugMode) {
            print('❌ Token refresh failed - logging out user');
          }

          // Refresh failed - logout user
          await _handleRefreshFailure();
          handler.reject(err);

          // Reject all queued requests
          _rejectQueuedRequests(err);
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Exception during token refresh: $e');
        }
        await _handleRefreshFailure();
        handler.reject(err);
        _rejectQueuedRequests(err);
      } finally {
        _isRefreshing = false;
        _queuedRequests.clear();
      }
    } else {
      if (kDebugMode) {
        print(
          '🚨 AuthInterceptor: Not a 401 error or refresh request, passing through',
        );
      }
      handler.next(err);
    }
  }

  /// Refresh the access token using the stored refresh token
  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await StorageService.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        if (kDebugMode) {
          print('❌ No refresh token available');
        }
        return false;
      }

      if (kDebugMode) {
        print('🔄 Attempting to refresh token with refresh token');
        print('🔄 Refresh token preview: ${refreshToken.substring(0, 20)}...');
      }

      // Create a separate Dio instance for refresh to avoid interceptor loops
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: dio.options.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      if (kDebugMode) {
        print('🔄 Refresh Dio base URL: ${dio.options.baseUrl}');
      }

      // Try different refresh endpoints
      final refreshEndpoints = [
        '/api/token/refresh/',
        '/api/auth/token/refresh/',
        '/api/token/refresh',
        '/api/auth/refresh/',
      ];

      for (String endpoint in refreshEndpoints) {
        try {
          if (kDebugMode) {
            print('🔄 Trying refresh endpoint: $endpoint');
          }

          final response = await refreshDio.post(
            endpoint,
            data: {'refresh': refreshToken},
            options: Options(
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
              validateStatus: (status) => status != null && status < 500,
            ),
          );

          if (kDebugMode) {
            print('🔄 Refresh response status: ${response.statusCode}');
            print('🔄 Refresh response data: ${response.data}');
          }

          if (response.statusCode == 200) {
            final data = response.data as Map<String, dynamic>;

            // Extract new access token
            String? newAccessToken;
            if (data.containsKey('access')) {
              newAccessToken = data['access'] as String;
            } else if (data.containsKey('token')) {
              newAccessToken = data['token'] as String;
            }

            if (newAccessToken != null && newAccessToken.isNotEmpty) {
              // Save the new access token
              await StorageService.saveToken(newAccessToken);

              // Update refresh token if provided
              if (data.containsKey('refresh')) {
                await StorageService.saveRefreshToken(
                  data['refresh'] as String,
                );
              }

              // Update auth provider state
              ref.read(auth.authProvider.notifier).updateToken(newAccessToken);

              if (kDebugMode) {
                print('✅ Token refresh successful from $endpoint');
                print(
                  '✅ New token preview: ${newAccessToken.substring(0, 20)}...',
                );
              }
              return true;
            } else {
              if (kDebugMode) {
                print('❌ No access token in refresh response');
              }
            }
          } else {
            if (kDebugMode) {
              print(
                '❌ Refresh endpoint $endpoint returned status ${response.statusCode}',
              );
            }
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
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Exception in _refreshToken: $e');
      }
      return false;
    }
  }

  /// Retry the original request with the new token
  Future<Response> _retryRequest(RequestOptions requestOptions) async {
    final newToken = await StorageService.getToken();
    if (newToken != null) {
      requestOptions.headers['Authorization'] = 'JWT $newToken';
      if (kDebugMode) {
        print('🔄 Retrying request with new token: ${requestOptions.path}');
      }
    }

    // Clone the request options to avoid modifying the original
    final clonedOptions = requestOptions.copyWith(
      extra: {...requestOptions.extra},
      headers: {...requestOptions.headers},
    );

    return dio.fetch(clonedOptions);
  }

  /// Retry all queued requests with the new token
  Future<void> _retryQueuedRequests() async {
    final newToken = await StorageService.getToken();
    if (newToken == null) {
      if (kDebugMode) {
        print('❌ No new token available for queued requests');
      }
      return;
    }

    final queuedCopy = List.from(_queuedRequests);

    for (var queuedItem in queuedCopy) {
      try {
        queuedItem.request.headers['Authorization'] = 'JWT $newToken';

        if (kDebugMode) {
          print('🔄 Retrying queued request: ${queuedItem.request.path}');
        }

        final response = await dio.fetch(queuedItem.request);
        queuedItem.handler.resolve(response);
      } catch (e) {
        if (kDebugMode) {
          print(
            '❌ Failed to retry queued request ${queuedItem.request.path}: $e',
          );
        }
        queuedItem.handler.reject(
          DioException(
            requestOptions: queuedItem.request,
            error: e,
            type: DioExceptionType.unknown,
          ),
        );
      }
    }
  }

  /// Reject all queued requests
  void _rejectQueuedRequests(DioException originalError) {
    final queuedCopy = List.from(_queuedRequests);

    for (var queuedItem in queuedCopy) {
      if (kDebugMode) {
        print('❌ Rejecting queued request to ${queuedItem.request.path}');
      }
      queuedItem.handler.reject(
        DioException(
          requestOptions: queuedItem.request,
          error: 'Authentication failed',
          type: DioExceptionType.unknown,
          response: originalError.response,
        ),
      );
    }
  }

  /// Handle refresh token failure - logout user
  Future<void> _handleRefreshFailure() async {
    try {
      if (kDebugMode) {
        print('🔓 Handling refresh failure - logging out user');
      }

      // Clear all stored auth data
      await StorageService.clearAllAuthData();

      // Logout user through auth provider
      ref.read(auth.authProvider.notifier).logout();

      if (kDebugMode) {
        print('🔓 User logged out due to refresh token failure');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error during refresh failure handling: $e');
      }
    }
  }

  /// Setup auth interceptor for a Dio instance
  static void setupAuthInterceptor(Dio dio, WidgetRef ref) {
    if (kDebugMode) {
      print('🔐 Setting up Auth interceptor...');
      print('🔐 Current interceptors count: ${dio.interceptors.length}');
    }

    // Remove any existing auth interceptors to avoid duplicates
    final removedCount = dio.interceptors.length;
    dio.interceptors.removeWhere(
      (interceptor) => interceptor is AuthInterceptor,
    );
    final removed = removedCount - dio.interceptors.length;

    if (kDebugMode && removed > 0) {
      print('🔐 Removed $removed existing auth interceptors');
    }

    // Add the new auth interceptor
    final authInterceptor = AuthInterceptor(ref, dio);
    dio.interceptors.add(authInterceptor);

    if (kDebugMode) {
      print(
        '🔐 Auth interceptor setup complete. Total interceptors: ${dio.interceptors.length}',
      );
      print(
        '🔐 Interceptor types: ${dio.interceptors.map((i) => i.runtimeType).toList()}',
      );
    }
  }
}
