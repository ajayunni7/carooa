import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/shared/services/product_service.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final productListControllerProvider =
    StateNotifierProvider<ProductListController, AsyncValue<List<Product>>>(
      (ref) => ProductListController()..loadProducts(),
    );

class ProductListController extends StateNotifier<AsyncValue<List<Product>>> {
  ProductListController() : super(const AsyncLoading()) {
    loadProducts();
  }

  final _service = ProductService();

  Future<void> loadProducts() async {
    try {
      final products = await _service.fetchProducts();
      state = AsyncValue.data(products);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
