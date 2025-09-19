import 'package:caracess/features/search/controller/search_state.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/services/search_service.dart';

final searchControllerProvider =
    StateNotifierProvider<SearchController, SearchState>(
      (ref) => SearchController(),
    );

class SearchController extends StateNotifier<SearchState> {
  final SearchApiService _apiService = SearchApiService();
  List<Product> _allResults = []; // Store all results for filtering

  SearchController() : super(const SearchState());

  Future<void> search(String query) async {
    if (query.isEmpty) return;

    state = state.copyWith(isLoading: true, query: query);

    try {
      final results = await _apiService.searchProducts(query);
      _allResults = results; // Store all results

      // Reset filters to default when doing a new search
      state = state.copyWith(
        priceRange: const RangeValues(0, 100000),
        sortBy: 'Recommended',
        onSale: false,
      );

      // Show all results initially without filtering
      state = state.copyWith(
        isLoading: false,
        results: results,
        showFilters: true,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false, results: []);
      _allResults = [];
    }
  }

  void updatePriceRange(RangeValues newRange) {
    state = state.copyWith(priceRange: newRange);
    _applyFiltersAndUpdate();
  }

  void updateSort(String sortBy) {
    state = state.copyWith(sortBy: sortBy);
    _applyFiltersAndUpdate();
  }

  void toggleOnSale() {
    state = state.copyWith(onSale: !state.onSale);
    _applyFiltersAndUpdate();
  }

  void selectCar(String carName) {
    state = state.copyWith(selectedCar: carName);
    _applyFiltersAndUpdate();
  }

  void selectCategory(int? categoryId) {
    print('🔍 SearchController: selectCategory called with: $categoryId');
    print(
      '🔍 SearchController: Previous selectedCategoryId: ${state.selectedCategoryId}',
    );
    state = state.copyWith(
      selectedCategoryId: categoryId,
      clearSelectedCategoryId: categoryId == null,
    );
    print(
      '🔍 SearchController: New selectedCategoryId: ${state.selectedCategoryId}',
    );
    _applyFiltersAndUpdate();
  }

  void clearFilters() {
    state = state.copyWith(
      selectedCar: '',
      priceRange: const RangeValues(0, 100000),
      sortBy: 'Recommended',
      onSale: false,
      clearSelectedCategoryId: true,
    );
    _applyFiltersAndUpdate();
  }

  void clearResults() {
    state = state.copyWith(results: []);
    _allResults = [];
  }

  Future<void> refreshSearch() async {
    if (state.query.isNotEmpty) {
      await search(state.query);
    }
  }

  void _applyFiltersAndUpdate() {
    if (_allResults.isNotEmpty) {
      final filteredResults = _applyFilters(_allResults);
      state = state.copyWith(results: filteredResults);
    }
  }

  List<Product> _applyFilters(List<Product> products) {
    List<Product> filteredProducts = List.from(products);

    print('🔍 _applyFilters: Starting with ${products.length} products');
    print('🔍 Selected category ID: ${state.selectedCategoryId}');

    // Apply price filter
    filteredProducts =
        filteredProducts.where((product) {
          final price = product.price;
          return price >= state.priceRange.start &&
              price <= state.priceRange.end;
        }).toList();

    print('🔍 After price filter: ${filteredProducts.length} products');

    // Apply on sale filter (if you have a sale/discount field)
    if (state.onSale) {
      // This is a placeholder - you might need to adjust based on your product model
      // For now, we'll assume products with price < 1000 are on sale
      filteredProducts =
          filteredProducts.where((product) {
            final price = product.price;
            return price <
                1000; // Adjust this logic based on your sale criteria
          }).toList();
    }

    // Apply category filter
    if (state.selectedCategoryId != null) {
      print('🔍 Applying category filter for ID: ${state.selectedCategoryId}');
      filteredProducts =
          filteredProducts.where((product) {
            return product.category?.id == state.selectedCategoryId;
          }).toList();
      print('🔍 After category filter: ${filteredProducts.length} products');
    } else {
      print('🔍 No category filter applied (All Categories selected)');
    }

    // Apply sorting
    filteredProducts = _applySorting(filteredProducts);

    print('🔍 Final filtered products: ${filteredProducts.length}');

    return filteredProducts;
  }

  List<Product> _applySorting(List<Product> products) {
    switch (state.sortBy) {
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
