import 'dart:io';
import 'dart:math' as Math;
import 'package:caracess/features/profile/data/model/adress_model.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:dio/dio.dart';

class AddressApiService {
  final Dio _dio;
  late final String baseUrl;

  AddressApiService(this._dio) {
    // Use the base URL from the Dio instance (which has the interceptor)
    baseUrl = _dio.options.baseUrl;
    print('🔧 AddressApiService initialized with baseUrl: $baseUrl');
    print('🔧 AddressApiService Dio instance: ${_dio.hashCode}');
    print('🔧 AddressApiService interceptors: ${_dio.interceptors.length}');
  }

  Future<List<AdressModel>> fetchAddresses() async {
    try {
      print('🔍 Platform: ${Platform.operatingSystem}');
      print('🔍 Fetching addresses from: $baseUrl/api/auth/addresses/');

      // Debug: Check current tokens before making request
      final currentToken = await StorageService.getToken();
      final refreshToken = await StorageService.getRefreshToken();
      print(
        '🔑 Current access token exists: ${currentToken != null && currentToken.isNotEmpty}',
      );
      print(
        '🔑 Current refresh token exists: ${refreshToken != null && refreshToken.isNotEmpty}',
      );

      if (currentToken != null && currentToken.isNotEmpty) {
        print(
          '🔑 Access token preview: ${currentToken.substring(0, Math.min(50, currentToken.length))}...',
        );
      }

      if (refreshToken != null && refreshToken.isNotEmpty) {
        print(
          '🔑 Refresh token preview: ${refreshToken.substring(0, Math.min(50, refreshToken.length))}...',
        );
      }

      final res = await _dio.get(
        '/api/auth/addresses/',
        options: Options(receiveTimeout: const Duration(seconds: 30)),
      );

      print('📡 Fetch addresses response status: ${res.statusCode}');

      final List<AdressModel> addresses =
          (res.data as List).map((json) => AdressModel.fromJson(json)).toList();

      print('✅ Successfully fetched ${addresses.length} addresses');
      return addresses;
    } on DioException catch (e) {
      print('❌ DioException fetching addresses: ${e.type} - ${e.message}');
      print('❌ DioException response: ${e.response?.data}');
      print('❌ DioException status: ${e.response?.statusCode}');

      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception(
          'Connection timeout. Please check your network connection.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception(
          'Connection error. Please check if your server is running and accessible.',
        );
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      print('❌ Error fetching addresses: $e');
      rethrow;
    }
  }

  Future<AdressModel> addAdress(AdressModel adresse) async {
    try {
      print('🏠 Adding address to: $baseUrl/api/auth/addresses/');

      // Debug tokens before request
      final currentToken = await StorageService.getToken();
      print(
        '🔑 Token before add request: ${currentToken != null ? currentToken.substring(0, Math.min(50, currentToken.length)) : 'null'}...',
      );

      final res = await _dio.post(
        '/api/auth/addresses/',
        data: adresse.toJson(),
        options: Options(receiveTimeout: const Duration(seconds: 30)),
      );

      print('📡 Add address response status: ${res.statusCode}');

      print('✅ Address added successfully');
      return AdressModel.fromJson(res.data);
    } on DioException catch (e) {
      print('❌ DioException adding address: ${e.type} - ${e.message}');
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception(
          'Connection timeout. Please check your network connection.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception(
          'Connection error. Please check if your server is running and accessible.',
        );
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      print('❌ Error adding address: $e');
      rethrow;
    }
  }

  Future<void> deleteAddress(int addressId) async {
    try {
      print(
        '🗑️ Deleting address: $addressId from: $baseUrl/api/auth/addresses/$addressId/',
      );

      final res = await _dio.delete(
        '/api/auth/addresses/$addressId/',
        options: Options(receiveTimeout: const Duration(seconds: 30)),
      );

      print('📡 Delete address response status: ${res.statusCode}');

      print('✅ Address deleted successfully');
    } on DioException catch (e) {
      print('❌ DioException deleting address: ${e.type} - ${e.message}');
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception(
          'Connection timeout. Please check your network connection.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception(
          'Connection error. Please check if your server is running and accessible.',
        );
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      print('❌ Error deleting address: $e');
      rethrow;
    }
  }

  Future<AdressModel> updateAddress(AdressModel address) async {
    try {
      print(
        '✏️ Updating address: ${address.id} to: $baseUrl/api/auth/addresses/${address.id}/',
      );

      final res = await _dio.put(
        '/api/auth/addresses/${address.id}/',
        data: address.toJson(),
        options: Options(receiveTimeout: const Duration(seconds: 30)),
      );

      print('📡 Update address response status: ${res.statusCode}');

      print('✅ Address updated successfully');
      return AdressModel.fromJson(res.data);
    } on DioException catch (e) {
      print('❌ DioException updating address: ${e.type} - ${e.message}');
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception(
          'Connection timeout. Please check your network connection.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception(
          'Connection error. Please check if your server is running and accessible.',
        );
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      print('❌ Error updating address: $e');
      rethrow;
    }
  }
}
