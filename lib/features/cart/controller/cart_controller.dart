import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/cart/data/services/cart_service.dart';
import 'package:caracess/shared/services/storage_service.dart'
    show StorageService;
import 'package:caracess/shared/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cartServiceProvider = Provider<CartService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return CartService(apiService);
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

      // Check if user is authenticated
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        print('❌ No authentication token found');
        state = state.copyWith(
          status: CartStatus.error,
          isLoading: false,
          errorMessage: 'User not authenticated',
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
            CartItemState(
              product: product,
              quantity: item.quantity,
              selectedSize:
                  '15"', // Default size since backend doesn't store this
              selectedWidth:
                  '6.5J', // Default width since backend doesn't store this
            ),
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

      // Check if it's an authentication error
      if (e.toString().contains('401') ||
          e.toString().contains('Authentication')) {
        print('🔐 Authentication error - clearing tokens');
        await StorageService.clearTokens();
        await StorageService.clearUserData();
      }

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

  Future<void> addProductToCart(
    Product product,
    int quantity,
    String selectedSize,
    String selectedWidth,
  ) async {
    try {
      print(
        '🛒 Adding product ${product.name} to cart with quantity $quantity, size: $selectedSize, width: $selectedWidth',
      );

      // Check if product is already in cart
      if (isInCart(product)) {
        print(
          '⚠️ Product ${product.name} is already in cart, skipping duplicate',
        );
        return;
      }

      // Add to backend first
      await _cartService.addCartItem(product.id, quantity);

      // Create cart item state with size and width
      final cartItem = CartItemState(
        product: product,
        quantity: quantity,
        selectedSize: selectedSize,
        selectedWidth: selectedWidth,
      );

      // Add to local state
      addToCart(cartItem);

      print('✅ Product added to cart successfully');
    } catch (e) {
      print('❌ Error adding product to cart: $e');
      // You might want to show an error message to the user here
      rethrow;
    }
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
      print('🗑️ Removing item: ${item.product.name}');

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

  // Check if a product is in the cart
  bool isInCart(Product product) {
    print(
      '🔍 Checking if product ${product.name} (ID: ${product.id}) is in cart',
    );
    print('🔍 Cart status: ${state.status}');
    print('🔍 Cart items count: ${state.items.length}');

    // If cart is still loading or in error state, assume not in cart
    if (state.status == CartStatus.loading ||
        state.status == CartStatus.error) {
      print('🔍 Cart is loading or in error state, returning false');
      return false;
    }

    final isInCart = state.items.any((item) => item.product.id == product.id);
    print('🔍 Product ${product.name} is in cart: $isInCart');
    return isInCart;
  }
}
