import 'package:caracess/features/checkout/data/model/shipping_option.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ShippingOptionsException implements Exception {
  final String message;

  ShippingOptionsException(this.message);

  @override
  String toString() => 'ShippingOptionsException: $message';
}

class ShippingService {
  final Dio _dio;

  ShippingService(this._dio);

  Future<ShippingOptionsResponse> fetchShippingOptions({
    required String pickupPostcode,
    required String deliveryPostcode,
    required double weight,
    required int cod,
    required double declaredValue,
  }) async {
    try {
      final response = await _dio.post(
        '/api/orders/shiping-options',
        data: {
          'pickup_postcode': pickupPostcode,
          'delivery_postcode': deliveryPostcode,
          'weight': weight,
          'cod': cod,
          'declared_value': declaredValue,
        },
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return ShippingOptionsResponse.fromJson(data);
      }

      if (data is List) {
        return ShippingOptionsResponse.fromJson({'options': data});
      }

      throw ShippingOptionsException('Unexpected response from courier service.');
    } on DioException catch (e) {
      String message = 'Failed to fetch shipping options. Please try again later.';

      final responseData = e.response?.data;
      if (responseData is Map<String, dynamic>) {
        final possibleKeys = [
          'message',
          'error',
          'detail',
          'errors',
        ];

        for (final key in possibleKeys) {
          final value = responseData[key];
          if (value != null) {
            message = value.toString();
            break;
          }
        }
      } else if (responseData is List && responseData.isNotEmpty) {
        message = responseData.first.toString();
      } else if (e.message != null && e.message!.isNotEmpty) {
        message = e.message!;
      }

      throw ShippingOptionsException(message);
    } catch (e) {
      throw ShippingOptionsException('Unable to fetch shipping options at this time.');
    }
  }
}

final shippingServiceProvider = Provider<ShippingService>((ref) {
  final apiService = ref.read(apiServiceProvider);
  return ShippingService(apiService.dio);
});
