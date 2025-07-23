import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'cart_state.dart';

class CartController extends StateNotifier<CartState> {
  CartController() : super(const CartState());

  void addToCart(CartItem item) {
    state = state.copyWith(items: [...state.items, item]);
  }

  void clearCart() {
    state = const CartState();
  }

  void increaseQuantity(CartItem item) {
    final index = state.items.indexOf(item);
    if (index != -1) {
      final updatedItems = [...state.items];
      updatedItems[index] = updatedItems[index].copyWith(
        quantity: updatedItems[index].quantity + 1,
      );
      state = state.copyWith(items: updatedItems);
    }
  } // ✅ ADD THIS: Decrease quantity of a cart item

  void decreaseQuantity(CartItem item) {
    final index = state.items.indexOf(item);
    if (index != -1 && state.items[index].quantity > 1) {
      final updatedItems = [...state.items];
      updatedItems[index] = updatedItems[index].copyWith(
        quantity: updatedItems[index].quantity - 1,
      );
      state = state.copyWith(items: updatedItems);
    }
  }
}

final cartControllerProvider = StateNotifierProvider<CartController, CartState>(
  (ref) {
    return CartController();
  },
);
