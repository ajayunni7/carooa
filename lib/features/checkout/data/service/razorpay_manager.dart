import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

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
    } catch (error) {
      Fluttertoast.showToast(
        msg: 'Unable to initialize payment gateway. Please try again later.',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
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
    // Validate required parameters - allow empty order ID for direct payment
    if (keyId.isEmpty) {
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
      Fluttertoast.showToast(
        msg: 'Error: Invalid amount',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    // Check Razorpay payment limits
    const double maxTestAmount = 100000.0; // ₹1,00,000 for test mode
    double finalAmount = amount;

    if (amount > maxTestAmount) {
      // For testing purposes, cap the amount to test limit
      finalAmount = maxTestAmount;

      Fluttertoast.showToast(
        msg:
            'Amount capped to ₹$maxTestAmount for test payment (original: ₹${amount.toStringAsFixed(2)})',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.blue,
        textColor: Colors.white,
      );
    }

    // Simplified options to prevent crashes
    var options = {
      'key': keyId,
      'amount': (finalAmount * 100).toInt(), // Amount in paise for INR
      'currency': currency,
      'name': name ?? 'Car Accessories Store',
      'description': description ?? 'Payment for order',
      'prefill': {
        'contact': contact ?? '',
        'email': email ?? 'customer@example.com',
      },
      'theme': {'color': '#3399cc'},
      'retry': {'enabled': true, 'max_count': 3},
      // Add timeout for Android
      'timeout': 300, // 5 minutes timeout
    };

    // Only add order_id if it's not empty (for direct payment)
    if (orderId.isNotEmpty) {
      options['order_id'] = orderId;
      options['notes'] = {'order_id': orderId};
    }

    // Validate options before sending to Razorpay
    final optionsAmount = (options['amount'] as int?) ?? 0;
    if (optionsAmount <= 0) {
      Fluttertoast.showToast(
        msg: 'Error: Invalid payment amount',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    // Skip order ID validation for direct payment mode
    if (orderId.isNotEmpty && options['order_id'].toString().isEmpty) {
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
      // Check if running on web platform
      if (kIsWeb) {
        _openRazorpayWebCheckout(options);
        return;
      }

      // Add a small delay to prevent race conditions
      await Future.delayed(const Duration(milliseconds: 100));

      _razorpay.open(options);
    } catch (error) {
      final errorMessage = _mapRazorpayError(error);
      Fluttertoast.showToast(
        msg: errorMessage,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    if (onPaymentSuccess != null) {
      onPaymentSuccess!(response);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    final failureMessage = _mapPaymentFailureMessage(response);
    final isCancellation = response.code == Razorpay.PAYMENT_CANCELLED;
    Fluttertoast.showToast(
      msg: failureMessage,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: isCancellation ? Colors.orange : Colors.red,
      textColor: Colors.white,
    );

    if (onPaymentError != null) {
      onPaymentError!(response);
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (onExternalWallet != null) {
      onExternalWallet!(response);
    }
  }

  void _openRazorpayWebCheckout(Map<String, dynamic> options) {
    // For web platform, show a message that web checkout is not fully supported
    // and suggest using mobile app or reducing cart items
    Fluttertoast.showToast(
      msg:
          'Web payment not fully supported. Please use mobile app or reduce cart items.',
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.orange,
      textColor: Colors.white,
    );
  }

  String _mapRazorpayError(Object error) {
    final message = error.toString();
    if (message.contains('PlatformException')) {
      return 'Platform error occurred while opening payment. Please try again.';
    }
    if (message.contains('MissingPluginException')) {
      return 'Payment plugin is missing. Ensure Razorpay is configured correctly.';
    }
    if (message.contains('NSURLErrorDomain')) {
      return 'Network issue detected while opening payment. Please check your connection.';
    }
    if (message.contains('WebView') || message.contains('ActivityNotFoundException')) {
      return 'Device is unable to launch payment webview. Please try with a different device.';
    }
    return 'Error opening payment: $message';
  }

  String _mapPaymentFailureMessage(PaymentFailureResponse response) {
    if (response.code == Razorpay.PAYMENT_CANCELLED) {
      return 'Payment cancelled by user.';
    }
    final message = response.message ?? '';
    if (message.contains('NSURLErrorDomain error -999')) {
      return 'Payment cancelled or interrupted. Please try again.';
    }
    if (message.contains('Webview error')) {
      return 'Webview error occurred. Check your internet connection and try again.';
    }
    if (message.contains('Payment could not be completed')) {
      return 'Payment could not be completed. Verify your payment details and try again.';
    }
    return message.isNotEmpty ? message : 'Payment failed. Please try again.';
  }

  void dispose() {
    _razorpay.clear();
  }
}
