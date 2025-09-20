import 'package:caracess/data/models/product_model.dart';

/// A data class to represent an item in the checkout process,
/// holding full product details for display.
class CheckoutItem {
  final Product product;
  final int quantity;
  final String selectedSize;
  final String selectedWidth;

  CheckoutItem({
    required this.product,
    required this.quantity,
    required this.selectedSize,
    required this.selectedWidth,
  });

  double get totalPrice => product.price * quantity;
}
