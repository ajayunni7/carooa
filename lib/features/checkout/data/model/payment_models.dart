class CheckoutRequest {
  final List<CheckoutItem> items;
  final int shippingAddress;
  final String paymentMethod;

  CheckoutRequest({
    required this.items,
    required this.shippingAddress,
    required this.paymentMethod,
  });

  Map<String, dynamic> toJson() => {
    'items': items.map((item) => item.toJson()).toList(),
    'shipping_address': shippingAddress,
    'payment_method': paymentMethod,
  };
}

class CheckoutItem {
  final int product;
  final int quantity;
  final double price;

  CheckoutItem({
    required this.product,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toJson() => {
    'product': product,
    'quantity': quantity,
    'price': price,
  };

  factory CheckoutItem.fromJson(Map<String, dynamic> json) => CheckoutItem(
    product: json['product'] as int,
    quantity: json['quantity'] as int,
    price: (json['price'] ?? 0.0).toDouble(),
  );
}

class CheckoutResponse {
  final double amount;
  final PaymentGatewayResponse paymentGatewayResponse;
  final int orderId;

  CheckoutResponse({
    required this.amount,
    required this.paymentGatewayResponse,
    required this.orderId,
  });

  factory CheckoutResponse.fromJson(Map<String, dynamic> json) {
    return CheckoutResponse(
      amount: (json['amount'] as num).toDouble(),
      paymentGatewayResponse: PaymentGatewayResponse.fromJson(
        json['payment_gateway_response'] as Map<String, dynamic>,
      ),
      orderId: json['order_id'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'payment_gateway_response': paymentGatewayResponse.toJson(),
    'order_id': orderId,
  };
}

class PaymentGatewayResponse {
  final String orderId;
  final int amount;
  final String currency;
  final String keyId;

  PaymentGatewayResponse({
    required this.orderId,
    required this.amount,
    required this.currency,
    required this.keyId,
  });

  factory PaymentGatewayResponse.fromJson(Map<String, dynamic> json) {
    return PaymentGatewayResponse(
      orderId: json['order_id'] as String,
      amount: json['amount'] as int,
      currency: json['currency'] as String,
      keyId: json['key_id'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'order_id': orderId,
    'amount': amount,
    'currency': currency,
    'key_id': keyId,
  };
}

class PaymentVerificationRequest {
  final String razorpayPaymentId;
  final String razorpayOrderId;
  final String razorpaySignature;
  final int internal_order_id;
  final String payment_method;

  PaymentVerificationRequest({
    required this.razorpayPaymentId,
    required this.razorpayOrderId,
    required this.razorpaySignature,
    required this.internal_order_id,
    required this.payment_method,
  });

  Map<String, dynamic> toJson() => {
    'razorpay_payment_id': razorpayPaymentId,
    'razorpay_order_id': razorpayOrderId,
    'razorpay_signature': razorpaySignature,
    'internal_order_id': internal_order_id,
    'payment_method': payment_method,
  };
}

// Update your PaymentVerificationResponse class in payment_models.dart

class PaymentVerificationResponse {
  final bool success;
  final String? message;
  final Map<String, dynamic>? data;

  PaymentVerificationResponse({required this.success, this.message, this.data});

  factory PaymentVerificationResponse.fromJson(Map<String, dynamic> json) {
    // Handle both possible response formats
    bool success = false;
    String? message;

    // Check if the response has 'status' field (your server's format)
    if (json.containsKey('status')) {
      success = json['status'] == 'success';
      message =
          json['message'] ??
          (success
              ? 'Payment verified successfully'
              : 'Payment verification failed');
    }
    // Fallback to 'success' field format
    else if (json.containsKey('success')) {
      success = json['success'] == true;
      message = json['message'];
    }

    return PaymentVerificationResponse(
      success: success,
      message: message,
      data: json,
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data};
  }
}
