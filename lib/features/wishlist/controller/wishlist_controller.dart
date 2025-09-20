import 'package:caracess/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'wishlist_state.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/features/wishlist/data/services/wishlist_service.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:caracess/shared/themes/colors.dart';

final wishlistServiceProvider = Provider<WishlistService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return WishlistService(apiService.dio);
});

final wishlistControllerProvider =
    StateNotifierProvider<WishlistController, WishlistState>((ref) {
      final wishlistService = ref.watch(wishlistServiceProvider);
      return WishlistController(wishlistService);
    });

class WishlistController extends StateNotifier<WishlistState> {
  final WishlistService _wishlistService;

  WishlistController(this._wishlistService) : super(const WishlistState());

  /// Toggle product in wishlist (add if not present, remove if present)
  Future<void> toggleWishlist(Product product) async {
    final isCurrentlyInWishlist = isInWishlist(product);

    if (isCurrentlyInWishlist) {
      await removeFromWishlist(product);
    } else {
      await addToWishlist(product);
    }
  }

  /// Add product to wishlist
  Future<void> addToWishlist(Product product) async {
    try {
      state = state.copyWith(isLoading: true);

      await _wishlistService.addToWishlist(product.id);

      // Update local state immediately for better UX
      final updatedItems = [...state.items, product];
      state = state.copyWith(
        items: updatedItems,
        status: WishlistStatus.loaded,
        isLoading: false,
        errorMessage: null,
      );

      showSnack('${product.name} added to wishlist');

      // Refresh from server to ensure consistency
      await fetchWishlistData();
    } catch (e) {
      state = state.copyWith(
        status: WishlistStatus.error,
        errorMessage: e.toString(),
        isLoading: false,
      );
      showSnack('Failed to add ${product.name}: $e', isError: true);
    }
  }

  /// Remove product from wishlist
  Future<void> removeFromWishlist(Product product) async {
    try {
      state = state.copyWith(isLoading: true);

      await _wishlistService.removeFromWishlist(product.id);

      // Update local state immediately for better UX
      final updatedItems =
          state.items.where((item) => item.id != product.id).toList();
      state = state.copyWith(
        items: updatedItems,
        status: WishlistStatus.loaded,
        isLoading: false,
        errorMessage: null,
      );

      showSnack('${product.name} removed from wishlist');

      // Refresh from server to ensure consistency
      await fetchWishlistData();
    } catch (e) {
      state = state.copyWith(
        status: WishlistStatus.error,
        errorMessage: e.toString(),
        isLoading: false,
      );
      showSnack('Failed to remove ${product.name}: $e', isError: true);
    }
  }

  /// Fetch wishlist data from API and match with products
  Future<void> fetchWishlistData() async {
    try {
      final token = await StorageService.getToken();

      if (token == null) {
        state = state.copyWith(
          status: WishlistStatus.error,
          errorMessage: 'No authentication token found. Please login first.',
          isLoading: false,
        );
        return;
      }

      state = state.copyWith(
        status: WishlistStatus.loading,
        isLoading: true,
        errorMessage: null,
      );

      final wishlistItems = await _wishlistService.fetchWishlist();

      if (wishlistItems.isEmpty) {
        state = state.copyWith(
          items: [],
          status: WishlistStatus.loaded,
          isLoading: false,
        );
        return;
      }

      final Set<int> wishlistProductIds = {
        for (var item in wishlistItems) ...item.products,
      };

      if (wishlistProductIds.isEmpty) {
        state = state.copyWith(
          items: [],
          status: WishlistStatus.loaded,
          isLoading: false,
        );
        return;
      }

      final List<Product> wishlistProducts = [];
      for (final id in wishlistProductIds) {
        final product = await _wishlistService.fetchProductById(id);
        if (product != null) {
          wishlistProducts.add(product);
        }
      }

      state = state.copyWith(
        items: wishlistProducts,
        status: WishlistStatus.loaded,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        status: WishlistStatus.error,
        errorMessage: e.toString(),
        isLoading: false,
      );
    }
  }

  void showSnack(String message, {bool isError = false}) {
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: isError ? Colors.red : AppColors.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  bool isInWishlist(Product product) =>
      state.items.any((item) => item.id == product.id);

  void clearError() => state = state.copyWith(errorMessage: null);

  void clearWishlist() => state = const WishlistState();

  /// Clear all items from wishlist
  Future<void> clearAllWishlist() async {
    try {
      state = state.copyWith(isLoading: true);

      // Remove all items from wishlist
      for (final product in state.items) {
        await _wishlistService.removeFromWishlist(product.id);
      }

      // Update state to empty
      state = state.copyWith(
        items: [],
        status: WishlistStatus.loaded,
        isLoading: false,
        errorMessage: null,
      );

      showSnack('Wishlist cleared successfully');
    } catch (e) {
      state = state.copyWith(
        status: WishlistStatus.error,
        errorMessage: e.toString(),
        isLoading: false,
      );
      showSnack('Failed to clear wishlist: $e', isError: true);
    }
  }
}
