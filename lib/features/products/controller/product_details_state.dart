// STEP 1: ProductDetailsState (lib/features/products/controller/product_details_state.dart)

class ProductDetailsState {
  final String selectedSize;
  final String selectedWidth;
  final int quantity;

  ProductDetailsState({
    this.selectedSize = '',
    this.selectedWidth = '',
    this.quantity = 1,
  });

  ProductDetailsState copyWith({
    String? selectedSize,
    String? selectedWidth,
    int? quantity,
  }) {
    return ProductDetailsState(
      selectedSize: selectedSize ?? this.selectedSize,
      selectedWidth: selectedWidth ?? this.selectedWidth,
      quantity: quantity ?? this.quantity,
    );
  }
}
