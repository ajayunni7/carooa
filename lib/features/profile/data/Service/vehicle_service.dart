import 'dart:io'; // Add this import for Platform
import 'package:caracess/features/profile/data/model/Vehicle_Model.dart';
import 'package:caracess/features/profile/data/model/saved_vehicles.dart';
import 'package:dio/dio.dart';

class VehicleAlreadyAddedException implements Exception {
  final String message;

  const VehicleAlreadyAddedException([
    this.message = 'This vehicle is already added.',
  ]);

  @override
  String toString() => message;
}

class VehicleService {
  final Dio _dio;

  VehicleService(this._dio) {
    print(
      '🔧 VehicleService initialized with Dio baseUrl: ${_dio.options.baseUrl}',
    );
  }

  // AuthInterceptor handles token automatically, no need for manual headers

  Future<void> removeSavedVehicle(int vehicleId) async {
    try {
      print(
        '🗑️ Removing saved vehicle: $vehicleId from: /api/vehicles/saved-vehicles/$vehicleId/',
      );

      final res = await _dio.delete(
        '/api/vehicles/saved-vehicles/$vehicleId/',
        options: Options(receiveTimeout: const Duration(seconds: 30)),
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
        '🔍 Fetching compatible vehicles from: /api/vehicles/compatible-year/',
      );

      final res = await _dio.get(
        '/api/vehicles/compatible-year/',
        options: Options(receiveTimeout: const Duration(seconds: 30)),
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
      print(
        '🚗 Saving vehicle variant: $variantId to: /api/vehicles/saved-vehicles/',
      );

      final res = await _dio.post(
        '/api/vehicles/saved-vehicles/',
        data: {"vehicle_variant_id": variantId},
        options: Options(receiveTimeout: const Duration(seconds: 30)),
      );

      print('📡 Save vehicle response status: ${res.statusCode}');
      print('📋 Save vehicle response data: ${res.data}');

      if (res.statusCode != 200 && res.statusCode != 201) {
        throw Exception('Failed to save vehicle: ${res.statusCode}');
      }

      print('✅ Vehicle saved successfully');
    } on DioException catch (e) {
      print('❌ DioException saving vehicle: ${e.type} - ${e.message}');

      final statusCode = e.response?.statusCode;
      final serverMessage = _extractErrorMessage(e.response?.data);

      if (_isAlreadyAddedError(statusCode, serverMessage)) {
        throw VehicleAlreadyAddedException(
          serverMessage ?? 'This vehicle is already added.',
        );
      }

      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception(
          'Connection timeout. Please check your network connection.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception(
          'Connection error. Please check if your server is running and accessible.',
        );
      }

      throw Exception(
        serverMessage ??
            'Network error: ${e.message ?? 'Unable to add vehicle. Please try again.'}',
      );
    } catch (e) {
      print('❌ Error saving vehicle: $e');
      rethrow;
    }
  }

  String? _extractErrorMessage(dynamic data) {
    if (data == null) {
      return null;
    }

    if (data is String) {
      return data;
    }

    if (data is Map<String, dynamic>) {
      final detail = data['detail'];
      if (detail is String && detail.isNotEmpty) {
        return detail;
      }

      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }

      final error = data['error'];
      if (error is String && error.isNotEmpty) {
        return error;
      }

      for (final entry in data.entries) {
        final value = entry.value;
        if (value is String && value.isNotEmpty) {
          return value;
        }
        if (value is List && value.isNotEmpty) {
          final first = value.first;
          if (first is String && first.isNotEmpty) {
            return first;
          }
        }
      }
    }

    if (data is List && data.isNotEmpty) {
      final first = data.first;
      if (first is String && first.isNotEmpty) {
        return first;
      }
    }

    return null;
  }

  bool _isAlreadyAddedError(int? statusCode, String? message) {
    if (message != null) {
      final normalized = message.toLowerCase();
      if (normalized.contains('already added') ||
          normalized.contains('already saved') ||
          normalized.contains('already exists') ||
          normalized.contains('duplicate')) {
        return true;
      }
    }

    return statusCode == 400 || statusCode == 409;
  }

  Future<List<SavedVehicle>> fetchSavedVehicles() async {
    try {
      print('🔍 Platform: ${Platform.operatingSystem}');
      print('🔍 Fetching saved vehicles from: /api/vehicles/saved-vehicles/');

      final res = await _dio.get(
        '/api/vehicles/saved-vehicles/',
        options: Options(receiveTimeout: const Duration(seconds: 30)),
      );

      print('📡 Saved vehicles response status: ${res.statusCode}');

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
