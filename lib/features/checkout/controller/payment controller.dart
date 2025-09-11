import 'package:caracess/features/checkout/data/service/payment_service.dart';
import 'package:caracess/features/checkout/data/service/razorpay_manager.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Payment Service Provider
final paymentServiceProvider = Provider<PaymentService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return PaymentService(apiService.dio);
});

// Razorpay Manager Provider
final razorpayManagerProvider = Provider<RazorpayManager>((ref) {
  return RazorpayManager();
});
//payment
//Razorpay added