import 'dart:io'; // Add this import for Platform
import 'package:caracess/features/profile/data/model/Vehicle_Model.dart';
import 'package:caracess/features/profile/data/model/saved_vehicles.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:dio/dio.dart';

class VehicleService {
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

    // Changed from "Bearer" to "JWT" to match your working requests
    return {"Authorization": "JWT $token"};
  }

  Future<void> removeSavedVehicle(int vehicleId) async {
    try {
      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot remove vehicle");
      }

      print(
        '🗑️ Removing saved vehicle: $vehicleId from: $baseUrl/vehicles/saved-vehicles/$vehicleId/',
      );

      final res = await _dio.delete(
        '$baseUrl/vehicles/saved-vehicles/$vehicleId/',
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
          // connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Remove vehicle response status: ${res.statusCode}');

      if (res.statusCode != 200 && res.statusCode != 204) {
        throw Exception('Failed to remove vehicle: ${res.statusCode}');
      }

      print('✅ Vehicle removed successfully');
    } on DioException catch (e) {
      print('❌ DioException removing vehicle: ${e.type} - ${e.message}');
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
      print('❌ Error removing vehicle: $e');
      rethrow;
    }
  }

  Future<List<CompatibleVehicle>> fetchCompatibleVehicles() async {
    try {
      print('🔍 Platform: ${Platform.operatingSystem}');
      print(
        '🔍 Fetching compatible vehicles from: $baseUrl/vehicles/compatible-year/',
      );

      final res = await _dio.get(
        '$baseUrl/vehicles/compatible-year/',
        options: Options(
          validateStatus: (status) => true,
          //  connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Compatible vehicles response status: ${res.statusCode}');

      if (res.statusCode != 200) {
        throw Exception(
          'Failed to fetch compatible vehicles: ${res.statusCode}',
        );
      }

      final List<CompatibleVehicle> vehicles =
          (res.data as List).map((e) => CompatibleVehicle.fromJson(e)).toList();

      print('✅ Successfully fetched ${vehicles.length} compatible vehicles');
      return vehicles;
    } on DioException catch (e) {
      print(
        '❌ DioException fetching compatible vehicles: ${e.type} - ${e.message}',
      );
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
      print('❌ Error fetching compatible vehicles: $e');
      rethrow;
    }
  }

  Future<void> saveVehicle(int variantId) async {
    try {
      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot save vehicle");
      }

      print(
        '🚗 Saving vehicle variant: $variantId to: $baseUrl/vehicles/saved-vehicles/',
      );

      final res = await _dio.post(
        '$baseUrl/vehicles/saved-vehicles/',
        data: {"vehicle_variant_id": variantId},
        options: Options(
          headers: {...headers, 'Content-Type': 'application/json'},
          validateStatus: (status) => true,
          //connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Save vehicle response status: ${res.statusCode}');
      print('📋 Save vehicle response data: ${res.data}');

      if (res.statusCode != 200 && res.statusCode != 201) {
        throw Exception('Failed to save vehicle: ${res.statusCode}');
      }

      print('✅ Vehicle saved successfully');
    } on DioException catch (e) {
      print('❌ DioException saving vehicle: ${e.type} - ${e.message}');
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
      print('❌ Error saving vehicle: $e');
      rethrow;
    }
  }

  Future<List<SavedVehicle>> fetchSavedVehicles() async {
    try {
      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot fetch saved vehicles");
      }

      print('🔍 Platform: ${Platform.operatingSystem}');
      print(
        '🔍 Fetching saved vehicles from: $baseUrl/vehicles/saved-vehicles/',
      );

      final res = await _dio.get(
        '$baseUrl/vehicles/saved-vehicles/',
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
          //connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Saved vehicles response status: ${res.statusCode}');

      if (res.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (res.statusCode != 200) {
        throw Exception('Failed to fetch saved vehicles: ${res.statusCode}');
      }

      final List<SavedVehicle> vehicles =
          (res.data as List).map((e) => SavedVehicle.fromJson(e)).toList();

      print('✅ Successfully fetched ${vehicles.length} saved vehicles');
      return vehicles;
    } on DioException catch (e) {
      print('❌ DioException fetching saved vehicles: ${e.type} - ${e.message}');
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
      print('❌ Error fetching saved vehicles: $e');
      rethrow;
    }
  }
}
