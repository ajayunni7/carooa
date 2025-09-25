import 'package:caracess/features/products/controller/product_list_controller.dart';
import 'package:caracess/features/search/presentation/widgets/product_tile.dart';
import 'package:caracess/features/search/presentation/widgets/filter_bar.dart';
import 'package:caracess/features/search/controller/search_controller.dart';
import 'package:caracess/features/search/controller/search_state.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/shared/widgets/optimized_list_view.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductListScreen extends ConsumerWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productListState = ref.watch(productListControllerProvider);
    final searchState = ref.watch(searchControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: productListState.when(
        data: (allProducts) {
          // Apply filters to products
          final filteredProducts = _applyFilters(allProducts, searchState);

          return SafeArea(
            child: Column(
              children: [
                // Filter Bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: AppColors.bgColor,
                  child: const FilterBar(),
                ),

                // Products Grid
                Expanded(
                  child: OptimizedGridView(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.75,
                        ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      return ProductTile(product: product);
                    },
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  List<Product> _applyFilters(List<Product> products, SearchState state) {
    List<Product> filteredProducts = List.from(products);

    print(
      '🔍 ProductList _applyFilters: Starting with ${products.length} products',
    );
    print('🔍 Selected category ID: ${state.selectedCategoryId}');

    // Apply price filter
    filteredProducts =
        filteredProducts.where((product) {
          final price = product.price;
          return price >= state.priceRange.start &&
              price <= state.priceRange.end;
        }).toList();

    print('🔍 After price filter: ${filteredProducts.length} products');

    // Apply on sale filter
    if (state.onSale) {
      // Assuming products with price < 1000 are on sale
      // You can adjust this logic based on your actual sale criteria
      filteredProducts =
          filteredProducts.where((product) {
            return product.price < 1000;
          }).toList();
    }

    // Apply car filter (if you have car compatibility in your product model)
    if (state.selectedCar.isNotEmpty) {
      // This is a placeholder - you might need to adjust based on your product model
      // For now, we'll filter by name containing the car name
      filteredProducts =
          filteredProducts.where((product) {
            return product.name.toLowerCase().contains(
              state.selectedCar.toLowerCase(),
            );
          }).toList();
    }

    // Apply category filter
    if (state.selectedCategoryId != null) {
      print(
        '🔍 ProductList: Applying category filter for ID: ${state.selectedCategoryId}',
      );
      filteredProducts =
          filteredProducts.where((product) {
            return product.category?.id == state.selectedCategoryId;
          }).toList();
      print(
        '🔍 ProductList: After category filter: ${filteredProducts.length} products',
      );
    } else {
      print(
        '🔍 ProductList: No category filter applied (All Categories selected)',
      );
    }

    // Apply sorting
    filteredProducts = _applySorting(filteredProducts, state.sortBy);

    print(
      '🔍 ProductList: Final filtered products: ${filteredProducts.length}',
    );

    return filteredProducts;
  }

  List<Product> _applySorting(List<Product> products, String sortBy) {
    switch (sortBy) {
      case 'Newest':
        return products..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case 'Lowest - Highest Price':
        return products..sort((a, b) => a.price.compareTo(b.price));
      case 'Highest - Lowest Price':
        return products..sort((a, b) => b.price.compareTo(a.price));
      case 'Recommended':
      default:
        return products; // Keep original order for recommended
    }
  }
}
