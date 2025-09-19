// order_models.dart

class Order {
  final int id;
  final int user;
  final double totalPrice;
  final double tax;
  final double shippingCost;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<OrderItem> items;
  final int shippingAddress;
  final String paymentMethod;

  Order({
    required this.id,
    required this.user,
    required this.totalPrice,
    required this.tax,
    required this.shippingCost,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
    required this.shippingAddress,
    required this.paymentMethod,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    try {
      // Handle both regular order format and checkout response format
      final orderId = json['id'] ?? json['order_id'];
      final userId = json['user'] ?? 0; // Default to 0 if not present
      final totalPrice =
          json['total_price'] ?? json['amount'] ?? json['total_amount'] ?? 0.0;
      final tax = json['tax'] ?? 0.0;
      final shippingCost = json['shipping_cost'] ?? 0.0;
      final status =
          json['status']?.toString() ?? 'paid'; // Default to paid for checkout
      final createdAt =
          json['created_at'] != null
              ? DateTime.parse(json['created_at'] as String)
              : DateTime.now();
      final updatedAt =
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'] as String)
              : DateTime.now();
      final items =
          (json['items'] as List<dynamic>?)
              ?.map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [];
      final shippingAddress = json['shipping_address'] as int? ?? 0;
      final paymentMethod = json['payment_method']?.toString() ?? 'razorpay';

      return Order(
        id: orderId as int,
        user: userId as int,
        totalPrice: double.parse(totalPrice.toString()),
        tax: double.parse(tax.toString()),
        shippingCost: double.parse(shippingCost.toString()),
        status: status,
        createdAt: createdAt,
        updatedAt: updatedAt,
        items: items,
        shippingAddress: shippingAddress,
        paymentMethod: paymentMethod,
      );
    } catch (e) {
      print('❌ Error parsing Order from JSON: $e');
      print('❌ JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user,
      'total_price': totalPrice.toString(),
      'tax': tax.toString(),
      'shipping_cost': shippingCost.toString(),
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'shipping_address': shippingAddress,
      'payment_method': paymentMethod,
    };
  }

  // Helper methods for UI
  String get formattedTotalPrice => '₹${totalPrice.toStringAsFixed(2)}';
  String get formattedDate =>
      '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  String get statusDisplayName {
    switch (status.toLowerCase()) {
      case 'paid':
        return 'Paid';
      case 'pending':
        return 'Pending';
      case 'shipped':
        return 'Shipped';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status.toUpperCase();
    }
  }
}

class OrderItem {
  final int product;
  final int quantity;
  final String? productName;
  final String? productImage;
  final double? productPrice;

  OrderItem({
    required this.product,
    required this.quantity,
    this.productName,
    this.productImage,
    this.productPrice,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    try {
      return OrderItem(
        product: json['product'] as int? ?? 0,
        quantity: json['quantity'] as int? ?? 0,
        productName: json['product_name'] as String?,
        productImage: json['product_image'] as String?,
        productPrice:
            json['product_price'] != null
                ? double.tryParse(json['product_price'].toString())
                : null,
      );
    } catch (e) {
      print('❌ Error parsing OrderItem from JSON: $e');
      print('❌ JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product,
      'quantity': quantity,
      if (productName != null) 'product_name': productName,
      if (productImage != null) 'product_image': productImage,
      if (productPrice != null) 'product_price': productPrice,
    };
  }
}

class OrderResponse {
  final List<Order> orders;
  final int total;
  final int skip;
  final int limit;

  OrderResponse({
    required this.orders,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    // Handle different response formats
    if (json.containsKey('results')) {
      // Django REST Framework pagination format
      final results = json['results'] as List<dynamic>;
      return OrderResponse(
        orders: results.map((orderJson) => Order.fromJson(orderJson)).toList(),
        total: json['count'] as int? ?? results.length,
        skip: 0,
        limit: results.length,
      );
    } else if (json is List) {
      // Direct array format
      final orderList = json as List<dynamic>;
      return OrderResponse(
        orders:
            orderList.map((orderJson) => Order.fromJson(orderJson)).toList(),
        total: orderList.length,
        skip: 0,
        limit: orderList.length,
      );
    } else {
      // Fallback
      return OrderResponse(orders: [], total: 0, skip: 0, limit: 0);
    }
  }

  factory OrderResponse.fromArray(List<dynamic> array) {
    return OrderResponse(
      orders: array.map((item) => Order.fromJson(item)).toList(),
      total: array.length,
      skip: 0,
      limit: array.length,
    );
  }
}
