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
      return Order(
        id: json['id'] as int,
        user: json['user'] as int,
        totalPrice: double.parse((json['total_price'] ?? 0).toString()),
        tax: double.parse((json['tax'] ?? 0).toString()),
        shippingCost: double.parse((json['shipping_cost'] ?? 0).toString()),
        status: json['status']?.toString() ?? 'unknown',
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
        items:
            (json['items'] as List<dynamic>?)
                ?.map(
                  (item) => OrderItem.fromJson(item as Map<String, dynamic>),
                )
                .toList() ??
            [],
        shippingAddress: json['shipping_address'] as int? ?? 0,
        paymentMethod: json['payment_method']?.toString() ?? 'unknown',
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

  OrderItem({required this.product, required this.quantity});

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    try {
      return OrderItem(
        product: json['product'] as int? ?? 0,
        quantity: json['quantity'] as int? ?? 0,
      );
    } catch (e) {
      print('❌ Error parsing OrderItem from JSON: $e');
      print('❌ JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {'product': product, 'quantity': quantity};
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
