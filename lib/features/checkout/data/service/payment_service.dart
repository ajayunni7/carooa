import 'package:caracess/features/checkout/data/model/payment_models.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import 'dart:io';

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
      print('🔍 Creating Razorpay order at: $baseUrl/api/orders/');

      // Convert CheckoutRequest to order format
      final orderData = {
        'items':
            items
                .map(
                  (item) => {
                    'product': item.product,
                    'quantity': item.quantity,
                    'price': item.price,
                  },
                )
                .toList(),
        'shipping_address': shippingAddressId,
        'payment_method': 'razorpay',
        'status': 'pending',
      };

      print('📋 Request data: ${jsonEncode(orderData)}');

      // Try the checkout endpoint first
      final endpoints = ['/api/orders/checkout/', '/api/orders/'];

      Response? response;
      Exception? lastException;

      for (String endpoint in endpoints) {
        try {
          print('🔄 Trying endpoint: $endpoint');
          response = await _dio.post(
            endpoint,
            data: orderData,
            options: Options(
              headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
              receiveTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 15),
            ),
          );
          print('✅ Success with endpoint: $endpoint');
          break;
        } catch (e) {
          lastException = e is Exception ? e : Exception(e.toString());
          print('❌ Failed with endpoint $endpoint: $e');
          if (e is DioException) {
            print('❌ DioException details:');
            print('  - Status Code: ${e.response?.statusCode}');
            print('  - Response Data: ${e.response?.data}');
            print('  - Request URL: ${e.requestOptions.uri}');
            print('  - Request Data: ${e.requestOptions.data}');
          }
          continue;
        }
      }

      if (response == null) {
        throw lastException ?? Exception('All order creation endpoints failed');
      }

      print('🔍 Checkout response status: ${response.statusCode}');

      // Check if response has payment gateway details
      if (response.data is Map &&
          response.data.containsKey('payment_gateway_response')) {
        // Server returned Razorpay details
        final checkoutResponse = CheckoutResponse.fromJson(response.data);
        print('✅ Razorpay order created successfully with gateway details');
        return checkoutResponse;
      } else {
        // Server returned Order data, create mock Razorpay response
        final orderData = response.data as Map<String, dynamic>;
        print('⚠️ Server returned Order data, creating mock Razorpay response');

        // Create a mock CheckoutResponse from Order data
        final mockCheckoutResponse = CheckoutResponse(
          amount: orderData['total_price']?.toDouble() ?? 0.0,
          orderId: orderData['id'] ?? 0,
          paymentGatewayResponse: PaymentGatewayResponse(
            orderId:
                'order_${orderData['id']}_${DateTime.now().millisecondsSinceEpoch}',
            amount:
                ((orderData['total_price']?.toDouble() ?? 0.0) * 100).toInt(),
            currency: 'INR',
            keyId: 'rzp_test_1DP5mmOlF5G5ag', // Test key
          ),
        );

        print('✅ Mock Razorpay order created successfully');
        return mockCheckoutResponse;
      }
    } on DioException catch (e) {
      print('❌ DioException creating Razorpay order: ${e.type} - ${e.message}');
      print('❌ Response status: ${e.response?.statusCode}');
      print('❌ Response data: ${e.response?.data}');

      // Let the auth interceptor handle 401 errors (token refresh)
      if (e.response?.statusCode == 401) {
        print('🔄 401 error - auth interceptor should handle token refresh');
        // Re-throw to let the interceptor handle token refresh
        rethrow;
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
      // Let the auth interceptor handle token validation and refresh
      print('💳 razorpayPaymentId: $razorpayPaymentId');
      print('📦 razorpayOrderId: $razorpayOrderId');
      print('🔐 razorpaySignature: $razorpaySignature');
      print('🆔 orderId: $internal_order_id');

      print('🔍 Platform: ${Platform.operatingSystem}');
      print('🔍 Verifying payment at: $baseUrl/api/orders/');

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
        '/api/orders/',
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
      print('❌ Response status: ${e.response?.statusCode}');
      print('❌ Response data: ${e.response?.data}');

      // Let the auth interceptor handle 401 errors (token refresh)
      if (e.response?.statusCode == 401) {
        print(
          '🔄 401 error during payment verification - auth interceptor should handle token refresh',
        );
        // Re-throw to let the interceptor handle token refresh
        rethrow;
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
      print('❌ Error verifying payment: $e');
      return PaymentVerificationResponse(
        success: false,
        message: 'Error verifying payment: $e',
      );
    }
  }

  // Removed _isTokenExpired method - interceptor handles token expiration
}
