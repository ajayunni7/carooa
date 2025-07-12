import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'product_details_state.dart';

class ProductDetailsController extends StateNotifier<ProductDetailsState> {
  ProductDetailsController() : super(ProductDetailsState());

  void selectSize(String size) {
    state = state.copyWith(selectedSize: size);
  }

  void selectWidth(String width) {
    state = state.copyWith(selectedWidth: width);
  }

  void increaseQuantity() {
    state = state.copyWith(quantity: state.quantity + 1);
  }

  void decreaseQuantity() {
    if (state.quantity > 1) {
      state = state.copyWith(quantity: state.quantity - 1);
    }
  }
}

// Riverpod provider
final productDetailsProvider =
    StateNotifierProvider<ProductDetailsController, ProductDetailsState>(
      (ref) => ProductDetailsController(),
    );
