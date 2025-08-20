import 'package:caracess/features/checkout/data/model/payment_models.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import 'dart:io';

import 'package:caracess/shared/services/storage_service.dart';

class PaymentService {
  final Dio _dio;
  late final String baseUrl;

  PaymentService(this._dio) {
    baseUrl = _getBaseUrl();
    print('🔧 PaymentService initialized with baseUrl: $baseUrl');
  }

  String _getBaseUrl() {
    if (Platform.isAndroid) {
      // For Android emulator - use 10.0.2.2 instead of 127.0.0.1
      return 'http://10.0.2.2:8000';
    } else {
      // For iOS simulator/device
      return 'http://127.0.0.1:8000';
    }
  }

  Future<CheckoutResponse> createRazorpayOrder({
    required List<CheckoutItem> items,
    required int shippingAddressId,
  }) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No authentication token found. Please login first.');
      }

      if (await _isTokenExpired(token)) {
        throw Exception('Token is expired. Please login again.');
      }

      print('🔍 Platform: ${Platform.operatingSystem}');
      print('🔍 Creating Razorpay order at: $baseUrl/api/orders/checkout/');

      final checkoutRequest = CheckoutRequest(
        items: items,
        shippingAddress: shippingAddressId,
        paymentMethod: 'razorpay',
      );

      print('📋 Request data: ${jsonEncode(checkoutRequest.toJson())}');

      final response = await _dio.post(
        '$baseUrl/api/orders/checkout/',
        data: checkoutRequest.toJson(),
        options: Options(
          headers: {
            'Authorization': 'JWT $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('🔍 Checkout response status: ${response.statusCode}');
      print('🔍 Checkout response data: ${response.data}');

      if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
          'Failed to create order: ${response.statusCode} - ${response.data}',
        );
      }

      final checkoutResponse = CheckoutResponse.fromJson(response.data);
      print('✅ Razorpay order created successfully');

      return checkoutResponse;
    } on DioException catch (e) {
      print('❌ DioException creating Razorpay order: ${e.type} - ${e.message}');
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
      print('❌ Error creating Razorpay order: $e');
      rethrow;
    }
  }

  Future<PaymentVerificationResponse> verifyPayment({
    required String razorpayPaymentId,
    required String razorpayOrderId,
    required String razorpaySignature,
    required int internal_order_id,
    required String payment_method,
  }) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No authentication token found. Please login first.');
      }

      if (await _isTokenExpired(token)) {
        throw Exception('Token is expired. Please login again.');
      }
      print('💳 razorpayPaymentId: $razorpayPaymentId');
      print('📦 razorpayOrderId: $razorpayOrderId');
      print('🔐 razorpaySignature: $razorpaySignature');
      print('🆔 orderId: $internal_order_id');

      print('🔍 Platform: ${Platform.operatingSystem}');
      print('🔍 Verifying payment at: $baseUrl/api/payment/verify-payment/');

      final verificationRequest = PaymentVerificationRequest(
        razorpayPaymentId: razorpayPaymentId,
        razorpayOrderId: razorpayOrderId,
        razorpaySignature: razorpaySignature,
        internal_order_id: internal_order_id,
        payment_method: payment_method,
      );

      print(
        '📋 Verification data: ${jsonEncode(verificationRequest.toJson())}',
      );

      final response = await _dio.post(
        '$baseUrl/api/payment/verify-payment/',
        data: verificationRequest.toJson(),
        options: Options(
          headers: {
            'Authorization': 'JWT $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('🔍 Payment verification response status: ${response.statusCode}');
      print('🔍 Payment verification response data: ${response.data}');

      if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (response.statusCode == 200) {
        // Handle the server's response format manually
        final responseData = response.data as Map<String, dynamic>;

        // Check if server returned {"status":"success"}
        bool isSuccess = false;
        String message = 'Payment verification failed';

        if (responseData['status'] == 'success') {
          isSuccess = true;
          message = responseData['message'] ?? 'Payment verified successfully';
        } else if (responseData['status'] == 'failed') {
          isSuccess = false;
          message = responseData['message'] ?? 'Payment verification failed';
        }

        // Create the response object with the correct values
        final verificationResponse = PaymentVerificationResponse(
          success: isSuccess,
          message: message,
          data: responseData,
        );

        print('✅ Payment verification successful');
        return verificationResponse;
      } else {
        print(
          '❌ Payment verification failed with status: ${response.statusCode}',
        );
        return PaymentVerificationResponse(
          success: false,
          message: 'Payment verification failed: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print('❌ DioException verifying payment: ${e.type} - ${e.message}');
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
      print('❌ Error verifying payment: $e');
      return PaymentVerificationResponse(
        success: false,
        message: 'Error verifying payment: $e',
      );
    }
  }

  Future<bool> _isTokenExpired(String token) async {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return false;
      }

      final payload = parts[1];
      final normalized = payload.padRight(
        payload.length + (4 - payload.length % 4) % 4,
        '=',
      );
      final decoded = utf8.decode(base64Url.decode(normalized));
      final claims = json.decode(decoded);

      final exp = claims['exp'] as int?;
      if (exp == null) return false;

      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      return now > exp;
    } catch (_) {
      return false;
    }
  }
}
