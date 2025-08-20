// wishlist_state.dart
import 'package:caracess/data/models/product_model.dart';

enum WishlistStatus { initial, loading, loaded, error }

class WishlistState {
  final List<Product> items;
  final WishlistStatus status;
  final String? errorMessage;
  final bool isLoading;

  const WishlistState({
    this.items = const [],
    this.status = WishlistStatus.initial,
    this.errorMessage,
    this.isLoading = false,
  });

  WishlistState copyWith({
    List<Product>? items,
    WishlistStatus? status,
    String? errorMessage,
    bool? isLoading,
  }) {
    return WishlistState(
      items: items ?? this.items,
      status: status ?? this.status,
      errorMessage: errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  String toString() {
    return 'WishlistState(items: ${items.length}, status: $status, isLoading: $isLoading, errorMessage: $errorMessage)';
  }
}
