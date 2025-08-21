import 'package:caracess/features/checkout/data/service/payment_service.dart';
import 'package:caracess/features/checkout/data/service/razorpay_manager.dart';
import 'package:caracess/features/checkout/presentation/dioProvider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Import your Dio instance provider

final paymentServiceProvider = Provider<PaymentService>((ref) {
  // Replace with your actual Dio instance provider
  final dio = ref.watch(dioProvider); // Your Dio provider
  return PaymentService(dio);
});

final razorpayManagerProvider = Provider<RazorpayManager>((ref) {
  return RazorpayManager();
});
//payment
//Razorpay added