import 'package:caracess/features/cart/data/model/services/cart_service.dart';
import 'package:caracess/features/search/data/models/product_model.dart';
import 'package:caracess/features/cart/data/model/cart_item_model.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'cart_state.dart';

final cartServiceProvider = Provider<CartService>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'http://127.0.0.1:8000',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );
  return CartService(dio);
});

final cartControllerProvider = StateNotifierProvider<CartController, CartState>(
  (ref) {
    final cartService = ref.watch(cartServiceProvider);
    return CartController(cartService);
  },
);

class CartController extends StateNotifier<CartState> {
  final CartService _cartService;

  CartController(this._cartService) : super(const CartState());

  Future<void> fetchCartData() async {
    try {
      print('🔄 Starting fetchCartData...');
      final token = await StorageService.getToken();
      if (token == null) {
        print('❌ No token found');
        state = state.copyWith(
          status: CartStatus.error,
          errorMessage: 'No authentication token found. Please login first.',
          isLoading: false,
        );
        return;
      }

      state = state.copyWith(status: CartStatus.loading, isLoading: true);

      final cartItems = await _cartService.fetchCartItems();
      print('✅ Cart items fetched: ${cartItems.length} items');

      if (cartItems.isEmpty) {
        state = state.copyWith(
          items: [],
          status: CartStatus.loaded,
          isLoading: false,
        );
        return;
      }

      final List<CartItemState> fetchedItems = [];
      for (var item in cartItems) {
        final product = await _cartService.fetchProductById(item.product);
        if (product != null) {
          fetchedItems.add(
            CartItemState(product: product, quantity: item.quantity),
          );
        }
      }

      state = state.copyWith(
        items: fetchedItems,
        status: CartStatus.loaded,
        isLoading: false,
      );
    } catch (e) {
      print('❌ Error in fetchCartData: $e');
      state = state.copyWith(
        status: CartStatus.error,
        errorMessage: e.toString(),
        isLoading: false,
      );
    }
  }

  void addToCart(CartItemState item) {
    state = state.copyWith(items: [...state.items, item]);
  }

  // Updated clearCart method to clear both backend and local state
  Future<void> clearCart() async {
    try {
      print('🗑️ Clearing all cart items...');

      // Show loading state
      state = state.copyWith(isLoading: true);

      // Clear cart on backend
      await _cartService.clearAllCartItems();

      // Clear local state
      state = state.copyWith(
        items: [],
        isLoading: false,
        status: CartStatus.loaded,
      );

      print('✅ Cart cleared successfully');
    } catch (e) {
      print('❌ Error clearing cart: $e');
      state = state.copyWith(
        isLoading: false,
        status: CartStatus.error,
        errorMessage: 'Failed to clear cart: $e',
      );

      // Still clear local state as fallback
      state = state.copyWith(items: []);
    }
  }

  // Remove individual item from cart
  Future<void> removeFromCart(CartItemState item) async {
    try {
      print('🗑️ Removing item: ${item.product.title}');

      state = state.copyWith(isLoading: true);

      // Remove from backend (you'll need to implement this in CartService)
      await _cartService.removeCartItem(item.product.id);

      // Remove from local state
      final updatedItems =
          state.items
              .where((cartItem) => cartItem.product.id != item.product.id)
              .toList();

      state = state.copyWith(items: updatedItems, isLoading: false);

      print('✅ Item removed successfully');
    } catch (e) {
      print('❌ Error removing item: $e');
      state = state.copyWith(
        isLoading: false,
        status: CartStatus.error,
        errorMessage: 'Failed to remove item: $e',
      );
    }
  }

  void increaseQuantity(CartItemState item) {
    final index = state.items.indexOf(item);
    if (index != -1) {
      final updatedItems = [...state.items];
      updatedItems[index] = updatedItems[index].copyWith(
        quantity: updatedItems[index].quantity + 1,
      );
      state = state.copyWith(items: updatedItems);

      // Optionally update backend quantity
      _updateQuantityOnBackend(item.product.id, updatedItems[index].quantity);
    }
  }

  void decreaseQuantity(CartItemState item) {
    final index = state.items.indexOf(item);
    if (index != -1 && state.items[index].quantity > 1) {
      final updatedItems = [...state.items];
      updatedItems[index] = updatedItems[index].copyWith(
        quantity: updatedItems[index].quantity - 1,
      );
      state = state.copyWith(items: updatedItems);

      // Optionally update backend quantity
      _updateQuantityOnBackend(item.product.id, updatedItems[index].quantity);
    }
  }

  // Helper method to update quantity on backend
  Future<void> _updateQuantityOnBackend(int productId, int newQuantity) async {
    try {
      await _cartService.updateCartItemQuantity(productId, newQuantity);
      print('✅ Updated quantity on backend: $productId -> $newQuantity');
    } catch (e) {
      print('⚠️ Failed to update quantity on backend: $e');
    }
  }
}
