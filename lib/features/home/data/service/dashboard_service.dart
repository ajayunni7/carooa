import 'package:caracess/features/home/data/model/dashboard_model.dart';
import 'package:dio/dio.dart';

class DashboardService {
  final Dio _dio;

  DashboardService(this._dio);

  Future<DashboardSections> fetchDashboard() async {
    try {
      final response = await _dio.get('/api/products/dashboard/');
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return DashboardSections.fromJson(data);
      }
      throw const DashboardServiceException('Unexpected dashboard response');
    } on DioException catch (error) {
      final message = error.response?.data is Map<String, dynamic>
          ? (error.response!.data['detail']?.toString() ?? 'Failed to load dashboard')
          : error.message ?? 'Failed to load dashboard';
      throw DashboardServiceException(message, statusCode: error.response?.statusCode);
    } catch (error) {
      throw DashboardServiceException(error.toString());
    }
  }
}

class DashboardServiceException implements Exception {
  final String message;
  final int? statusCode;

  const DashboardServiceException(this.message, {this.statusCode});

  @override
  String toString() => 'DashboardServiceException($statusCode): $message';
}
