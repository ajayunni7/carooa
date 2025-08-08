import 'package:caracess/features/search/data/models/product_model.dart';

import 'package:caracess/features/search/data/models/product_model.dart';

enum CartStatus { initial, loading, loaded, error }

class CartItemState {
  final Product product;
  final String selectedSize;
  final String selectedWidth;
  final int quantity;

  CartItemState({
    required this.product,
    this.selectedSize = '',
    this.selectedWidth = '',
    this.quantity = 1,
  });

  CartItemState copyWith({
    Product? product,
    String? selectedSize,
    String? selectedWidth,
    int? quantity,
  }) {
    return CartItemState(
      product: product ?? this.product,
      selectedSize: selectedSize ?? this.selectedSize,
      selectedWidth: selectedWidth ?? this.selectedWidth,
      quantity: quantity ?? this.quantity,
    );
  }
}

class CartState {
  final List<CartItemState> items;
  final CartStatus status;
  final String? errorMessage;
  final bool isLoading;

  const CartState({
    this.items = const [],
    this.status = CartStatus.initial,
    this.errorMessage,
    this.isLoading = false,
  });

  CartState copyWith({
    List<CartItemState>? items,
    CartStatus? status,
    String? errorMessage,
    bool? isLoading,
  }) {
    return CartState(
      items: items ?? this.items,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class CartStateUpdate {
  final List<CartItemState> items;

  const CartStateUpdate({this.items = const []});

  CartStateUpdate copyWith({List<CartItemState>? items}) {
    return CartStateUpdate(items: items ?? this.items);
  }
}
