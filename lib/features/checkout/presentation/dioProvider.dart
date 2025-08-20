import 'package:caracess/features/checkout/data/service/payment_service.dart';
import 'package:caracess/features/checkout/data/service/razorpay_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'dart:io';

// Dio instance provider
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();

  // Configure base options
  dio.options = BaseOptions(
    baseUrl: _getBaseUrl(),
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  );

  // Add interceptors for logging (optional)
  dio.interceptors.add(
    LogInterceptor(
      requestBody: true,
      responseBody: true,
      requestHeader: true,
      responseHeader: false,
      error: true,
      logPrint: (obj) => print(obj), // Custom log function for compact output
    ),
  );

  return dio;
});

// Payment Service Provider
final paymentServiceProvider = Provider<PaymentService>((ref) {
  final dio = ref.watch(dioProvider);
  return PaymentService(dio);
});

// Razorpay Manager Provider
final razorpayManagerProvider = Provider<RazorpayManager>((ref) {
  return RazorpayManager();
});

String _getBaseUrl() {
  if (Platform.isAndroid) {
    // For Android emulator - use 10.0.2.2 instead of 127.0.0.1
    return 'http://10.0.2.2:8000';
  } else {
    // For iOS simulator/device
    return 'http://127.0.0.1:8000';
  }
}
