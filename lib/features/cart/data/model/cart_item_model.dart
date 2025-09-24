class CartItemModel {
  final int id;
  final int cart;
  final int product;
  final int quantity;

  CartItemModel({
    required this.id,
    required this.cart,
    required this.product,
    required this.quantity,
  });
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    try {
      final id = json['id'] as int;
      final cart = json['cart'] as int;
      final product = json['product'] as int;
      final quantity = json['quantity'] as int;

      return CartItemModel(
        id: id,
        cart: cart,
        product: product,
        quantity: quantity,
      );
    } catch (error, stackTrace) {
      final exception = FormatException(
        'Failed to parse CartItemModel: $error. Data: $json',
      );
      Error.throwWithStackTrace(exception, stackTrace);
    }
  }
}

class Cartitemresponce {
  final List<CartItemModel> items;
  Cartitemresponce({required this.items});
  factory Cartitemresponce.fromJson(List<dynamic> json) {
    return Cartitemresponce(
      items: json.map((item) => CartItemModel.fromJson(item)).toList(),
    );
  }
}
