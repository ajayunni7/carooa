import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'wishlist_state.dart';
import 'package:caracess/features/search/data/models/product_model.dart';

final wishlistControllerProvider =
    StateNotifierProvider<WishlistController, WishlistState>((ref) {
      return WishlistController();
    });

class WishlistController extends StateNotifier<WishlistState> {
  WishlistController() : super(const WishlistState());

  void toggleWishlist(Product product) {
    final isInWishlist = state.items.contains(product);
    if (isInWishlist) {
      state = state.copyWith(
        items: state.items.where((item) => item.id != product.id).toList(),
      );
    } else {
      state = state.copyWith(items: [...state.items, product]);
    }
  }

  bool isInWishlist(Product product) {
    return state.items.any((item) => item.id == product.id);
  }
}
