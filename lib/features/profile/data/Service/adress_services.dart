import 'dart:convert';
import 'dart:io';
import 'package:caracess/features/profile/data/model/adress_model.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class AddressApiService {
  final Dio _dio = Dio();

  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000/api';
    } else if (Platform.isIOS) {
      return 'http://127.0.0.1:8000/api';
    } else {
      throw UnsupportedError("Unsupported platform");
    }
  }

  /// Retrieves token from storage with correct JWT format
  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await StorageService.getToken();
    if (token == null || token.isEmpty) {
      return {};
    }

    // Using JWT format to match your working VehicleService
    return {"Authorization": "JWT $token"};
  }

  Future<List<AdressModel>> fetchAddresses() async {
    try {
      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot fetch addresses");
      }

      print('🔍 Platform: ${Platform.operatingSystem}');
      print('🔍 Fetching addresses from: $baseUrl/auth/addresses/');

      final res = await _dio.get(
        '$baseUrl/auth/addresses/',
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Fetch addresses response status: ${res.statusCode}');

      if (res.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (res.statusCode != 200) {
        throw Exception('Failed to fetch addresses: ${res.statusCode}');
      }

      final List<AdressModel> addresses =
          (res.data as List).map((json) => AdressModel.fromJson(json)).toList();

      print('✅ Successfully fetched ${addresses.length} addresses');
      return addresses;
    } on DioException catch (e) {
      print('❌ DioException fetching addresses: ${e.type} - ${e.message}');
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
      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot add address");
      }

      print('🏠 Adding address to: $baseUrl/auth/addresses/');

      final res = await _dio.post(
        '$baseUrl/auth/addresses/',
        data: adresse.toJson(),
        options: Options(
          headers: {...headers, 'Content-Type': 'application/json'},
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Add address response status: ${res.statusCode}');
      print('📋 Add address response data: ${res.data}');

      if (res.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (res.statusCode != 201 && res.statusCode != 200) {
        throw Exception('Failed to add address: ${res.statusCode}');
      }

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
      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot delete address");
      }

      print(
        '🗑️ Deleting address: $addressId from: $baseUrl/auth/addresses/$addressId/',
      );

      final res = await _dio.delete(
        '$baseUrl/auth/addresses/$addressId/',
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Delete address response status: ${res.statusCode}');

      if (res.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (res.statusCode != 200 && res.statusCode != 204) {
        throw Exception('Failed to delete address: ${res.statusCode}');
      }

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
      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot update address");
      }

      print(
        '✏️ Updating address: ${address.id} to: $baseUrl/auth/addresses/${address.id}/',
      );

      final res = await _dio.put(
        '$baseUrl/auth/addresses/${address.id}/',
        data: address.toJson(),
        options: Options(
          headers: {...headers, 'Content-Type': 'application/json'},
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Update address response status: ${res.statusCode}');
      print('📋 Update address response data: ${res.data}');

      if (res.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (res.statusCode != 200) {
        throw Exception('Failed to update address: ${res.statusCode}');
      }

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
