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
    try {
      _razorpay = Razorpay();
      _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
      _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
      _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
      print('🔧 RazorpayManager initialized successfully');
    } catch (e) {
      print('❌ Error initializing RazorpayManager: $e');
      rethrow;
    }
  }

  Future<void> openCheckout({
    required String orderId,
    required double amount,
    required String keyId,
    required String currency,
    String? name,
    String? email,
    String? contact,
    String? description,
  }) async {
    print('🚀 Opening Razorpay checkout with order ID: $orderId');
    print('💰 Amount: $amount, Currency: $currency');
    print('🔑 Key ID: $keyId');
    print('📱 Contact: $contact');
    print('📧 Email: $email');
    print('👤 Name: $name');

    // Validate required parameters
    if (orderId.isEmpty) {
      print('❌ Error: Order ID is empty');
      Fluttertoast.showToast(
        msg: 'Error: Order ID is missing',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    if (keyId.isEmpty) {
      print('❌ Error: Razorpay Key ID is empty');
      Fluttertoast.showToast(
        msg: 'Error: Razorpay Key ID is missing',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    if (amount <= 0) {
      print('❌ Error: Invalid amount: $amount');
      Fluttertoast.showToast(
        msg: 'Error: Invalid amount',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    // Simplified options to prevent crashes
    var options = {
      'key': keyId,
      'amount': (amount * 100).toInt(), // Amount in paise for INR
      'currency': currency,
      'order_id': orderId,
      'name': name ?? 'Car Accessories Store',
      'description': description ?? 'Payment for order',
      'prefill': {
        'contact': contact ?? '',
        'email': email ?? 'customer@example.com',
      },
      'theme': {'color': '#3399cc'},
      // Android-specific options to prevent webview issues
      'external': {
        'wallets': ['paytm'],
      },
      'notes': {'order_id': orderId},
      'retry': {'enabled': true, 'max_count': 3},
      // Add timeout for Android
      'timeout': 300, // 5 minutes timeout
    };

    print('📋 Razorpay options: ${options.toString()}');
    final prefill = options['prefill'] as Map<String, dynamic>?;
    print('🔍 Prefill contact: ${prefill?['contact']}');
    print('🔍 Prefill email: ${prefill?['email']}');

    // Validate options before sending to Razorpay
    final optionsAmount = (options['amount'] as int?) ?? 0;
    if (optionsAmount <= 0) {
      print('❌ Error: Invalid amount in options: ${options['amount']}');
      Fluttertoast.showToast(
        msg: 'Error: Invalid payment amount',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    if (options['order_id'].toString().isEmpty) {
      print('❌ Error: Empty order ID in options');
      Fluttertoast.showToast(
        msg: 'Error: Order ID is missing',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    try {
      // Add a small delay to prevent race conditions
      await Future.delayed(const Duration(milliseconds: 100));

      _razorpay.open(options);
      print('✅ Razorpay checkout opened successfully');
    } catch (e) {
      print('❌ Error opening Razorpay: $e');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Error details: $e');

      // Handle specific error types
      if (e.toString().contains('PlatformException')) {
        print('❌ Platform exception occurred');
      } else if (e.toString().contains('MissingPluginException')) {
        print('❌ Razorpay plugin not found');
      } else if (e.toString().contains('NSURLErrorDomain')) {
        print('❌ iOS Simulator webview error detected');
      } else if (e.toString().contains('WebView')) {
        print('❌ Android WebView error detected');
      } else if (e.toString().contains('ActivityNotFoundException')) {
        print('❌ Android activity not found - check Razorpay configuration');
      }

      Fluttertoast.showToast(
        msg: 'Error opening payment: ${e.toString()}',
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
    print('📦 Order ID: ${response.paymentId}');
    print('🔐 Signature: ${response.signature}');

    if (onPaymentSuccess != null) {
      onPaymentSuccess!(response);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print('❌ Payment failed!');
    print('📄 Code: ${response.code}');
    print('📝 Message: ${response.message}');
    print('🔍 Full response: ${response.toString()}');

    // Check if user dismissed the payment modal
    if (response.code == Razorpay.PAYMENT_CANCELLED) {
      print('🚫 Payment cancelled by user');
    } else if (response.code == 0 &&
        (response.message?.contains('NSURLErrorDomain error -999') ?? false)) {
      print('🌐 Webview error detected - this is common on iOS simulator');
      print('💡 Try on a real device or use a different payment method');
    } else if (response.message?.contains('Webview error') ?? false) {
      print('🌐 Webview error - network or simulator issue');
    } else if (response.message?.contains('Payment could not be completed') ??
        false) {
      print('💳 Razorpay payment completion error - possible causes:');
      print('   - Amount mismatch between order and payment');
      print('   - Invalid Razorpay key ID');
      print('   - Order ID mismatch');
      print('   - Currency mismatch');
      print('   - Server-side Razorpay configuration issue');
    } else {
      print('❌ Other payment error: ${response.message}');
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
