import 'package:caracess/features/search/data/models/product_model.dart';

class CartItem {
  final Product product;
  final String selectedSize;
  final String selectedWidth;
  final int quantity;

  CartItem({
    required this.product,
    required this.selectedSize,
    required this.selectedWidth,
    required this.quantity,
  });

  CartItem copyWith({
    Product? product,
    String? selectedSize,
    String? selectedWidth,
    int? quantity,
  }) {
    return CartItem(
      product: product ?? this.product,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedWidth: selectedWidth ?? this.selectedWidth,
      quantity: quantity ?? this.quantity,
    );
  }
}

class CartState {
  final List<CartItem> items;

  const CartState({this.items = const []});

  CartState copyWith({List<CartItem>? items}) {
    return CartState(items: items ?? this.items);
  }
}
