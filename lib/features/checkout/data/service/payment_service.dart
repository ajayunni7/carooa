import 'package:caracess/features/checkout/data/model/payment_models.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import 'dart:io';

import 'package:caracess/shared/services/storage_service.dart';

class PaymentService {
  final Dio _dio;
  late final String baseUrl;

  PaymentService(this._dio) {
    // Use the base URL from the Dio instance (which has the interceptor)
    baseUrl = _dio.options.baseUrl;
    print('🔧 PaymentService initialized with baseUrl: $baseUrl');
  }

  Future<CheckoutResponse> createRazorpayOrder({
    required List<CheckoutItem> items,
    required int shippingAddressId,
  }) async {
    try {
      print('🔍 Platform: ${Platform.operatingSystem}');
      print('🔍 Creating Razorpay order at: $baseUrl/api/orders/checkout/');

      final checkoutRequest = CheckoutRequest(
        items: items,
        shippingAddress: shippingAddressId,
        paymentMethod: 'razorpay',
      );

      print('📋 Request data: ${jsonEncode(checkoutRequest.toJson())}');

      final response = await _dio.post(
        '/api/orders/checkout/',
        data: checkoutRequest.toJson(),
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
        ),
      );

      print('🔍 Checkout response status: ${response.statusCode}');

      final checkoutResponse = CheckoutResponse.fromJson(response.data);
      print('✅ Razorpay order created successfully');

      return checkoutResponse;
    } on DioException catch (e) {
      print('❌ DioException creating Razorpay order: ${e.type} - ${e.message}');
      print('❌ Response status: ${e.response?.statusCode}');
      print('❌ Response data: ${e.response?.data}');

      if (e.response?.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else if (e.response?.statusCode == 400) {
        throw Exception(
          'Invalid request. Please check your cart and try again.',
        );
      } else if (e.type == DioExceptionType.connectionTimeout) {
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

      // Remove manual token expiration check - let interceptor handle it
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
        '/api/payment/verify-payment/',
        data: verificationRequest.toJson(),
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('🔍 Payment verification response status: ${response.statusCode}');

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

  // Removed _isTokenExpired method - interceptor handles token expiration
}
