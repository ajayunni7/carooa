import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:fluttertoast/fluttertoast.dart';

// Make sure to export the class
export 'package:razorpay_flutter/razorpay_flutter.dart'
    show PaymentSuccessResponse, PaymentFailureResponse, ExternalWalletResponse;

class RazorpayManager {
  late Razorpay _razorpay;
  Function(PaymentSuccessResponse)? onPaymentSuccess;
  Function(PaymentFailureResponse)? onPaymentError;
  Function(ExternalWalletResponse)? onExternalWallet;

  RazorpayManager() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    print('🔧 RazorpayManager initialized');
  }

  void openCheckout({
    required String orderId,
    required double amount,
    required String keyId,
    required String currency,
    String? name,
    String? email,
    String? contact,
    String? description,
  }) {
    print('🚀 Opening Razorpay checkout with order ID: $orderId');
    print('💰 Amount: $amount, Currency: $currency');

    var options = {
      'key': keyId,
      'amount': (amount * 100).toInt(), // Amount in paise for INR
      'currency': currency,
      'order_id': orderId,
      'name': name ?? 'Your App Name',
      'description': description ?? 'Payment for order',
      'prefill': {'contact': contact ?? '', 'email': email ?? ''},
      'theme': {'color': '#3399cc'},
      // Remove the modal section with ondismiss callback
      // Razorpay will handle dismiss events internally
    };

    print('📋 Razorpay options: ${options.toString()}');

    try {
      _razorpay.open(options);
      print('✅ Razorpay checkout opened successfully');
    } catch (e) {
      print('❌ Error opening Razorpay: $e');
      Fluttertoast.showToast(
        msg: 'Error: $e',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    print('✅ Payment successful!');
    print('💳 Payment ID: ${response.paymentId}');
    print('📦 Order ID: ${response.internal_order_id}');
    print('🔐 Signature: ${response.signature}');

    if (onPaymentSuccess != null) {
      onPaymentSuccess!(response);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print('❌ Payment failed!');
    print('📄 Code: ${response.code}');
    print('📝 Message: ${response.message}');

    // Check if user dismissed the payment modal
    if (response.code == Razorpay.PAYMENT_CANCELLED) {
      print('🚫 Payment cancelled by user');
    }

    if (onPaymentError != null) {
      onPaymentError!(response);
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print('💳 External wallet selected: ${response.walletName}');

    if (onExternalWallet != null) {
      onExternalWallet!(response);
    }
  }

  void dispose() {
    print('🗑️ Disposing RazorpayManager');
    _razorpay.clear();
  }
}
