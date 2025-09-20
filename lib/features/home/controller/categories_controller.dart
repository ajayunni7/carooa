// controllers/category_controller.dart
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/features/home/data/model/categorie_model.dart';
// Import your existing product model instead
// import 'package:caracess/path_to_your_product_model.dart';
import 'package:caracess/features/home/data/service/categories_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Service Provider
final categoryServiceProvider = Provider((ref) {
  return CategoriesServices();
});

// Categories State
class CategoriesState {
  final List<CategoryModel> categories;
  final bool isLoading;
  final String? error;
  final List<Product>
  categoryProducts; // 🔥 UPDATED: Use your existing Product model
  final bool isLoadingProducts;
  final int? selectedCategoryId; // Track selected category

  // Filtering properties
  final RangeValues priceRange;
  final String sortBy;
  final bool onSale;

  CategoriesState({
    this.categories = const [],
    this.isLoading = false,
    this.error,
    this.categoryProducts = const [],
    this.isLoadingProducts = false,
    this.selectedCategoryId,
    this.priceRange = const RangeValues(0, 100000),
    this.sortBy = 'Recommended',
    this.onSale = false,
  });

  CategoriesState copyWith({
    List<CategoryModel>? categories,
    bool? isLoading,
    String? error,
    List<Product>? categoryProducts,
    bool? isLoadingProducts,
    int? selectedCategoryId,
    RangeValues? priceRange,
    String? sortBy,
    bool? onSale,
  }) {
    return CategoriesState(
      categories: categories ?? this.categories,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      categoryProducts: categoryProducts ?? this.categoryProducts,
      isLoadingProducts: isLoadingProducts ?? this.isLoadingProducts,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      priceRange: priceRange ?? this.priceRange,
      sortBy: sortBy ?? this.sortBy,
      onSale: onSale ?? this.onSale,
    );
  }
}

// Categories Controller
class CategoriesController extends StateNotifier<CategoriesState> {
  final CategoriesServices _categoryService;
  List<Product> _allCategoryProducts = []; // Store all products for filtering

  CategoriesController(this._categoryService) : super(CategoriesState());

  Future<void> getCategories() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final categories = await _categoryService.getCategorie();
      state = state.copyWith(categories: categories, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // 🔥 UPDATED: Use your existing Product model and ProductResponse
  Future<void> getProductsByCategory(int categoryId) async {
    // Reset filters when loading a new category
    state = state.copyWith(
      isLoadingProducts: true,
      error: null,
      selectedCategoryId: categoryId,
      priceRange: const RangeValues(0, 100000), // Increase max range
      sortBy: 'Recommended',
      onSale: false,
    );

    try {
      final response = await _categoryService.getProductsByCategory(categoryId);

      // Handle the response using your ProductResponse class
      ProductResponse productResponse;
      if (response is List) {
        // Direct array response
        productResponse = ProductResponse.fromArray(response);
      } else if (response is Map<String, dynamic>) {
        // Object response
        productResponse = ProductResponse.fromJson(response);
      } else {
        throw Exception('Unexpected response format: ${response.runtimeType}');
      }

      // Filter products by category if we got all products
      List<Product> categoryProducts = productResponse.products;
      if (productResponse.products.isNotEmpty &&
          productResponse.products.first.category != null) {
        categoryProducts =
            productResponse.products
                .where((product) => product.category?.id == categoryId)
                .toList();
      }

      _allCategoryProducts = categoryProducts; // Store filtered products

      // Don't apply filters initially - show all products
      state = state.copyWith(
        categoryProducts: categoryProducts,
        isLoadingProducts: false,
      );
    } catch (e) {
      state = state.copyWith(isLoadingProducts: false, error: e.toString());
    }
  }

  Future<void> refreshCategories() async {
    await getCategories();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void clearCategoryProducts() {
    state = state.copyWith(categoryProducts: [], selectedCategoryId: null);
    _allCategoryProducts = [];
  }

  // Filtering methods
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

  void clearFilters() {
    state = state.copyWith(
      priceRange: const RangeValues(0, 100000),
      sortBy: 'Recommended',
      onSale: false,
    );
    _applyFiltersAndUpdate();
  }

  void _applyFiltersAndUpdate() {
    if (_allCategoryProducts.isNotEmpty) {
      final filteredProducts = _applyFilters(_allCategoryProducts);
      state = state.copyWith(categoryProducts: filteredProducts);
    }
  }

  List<Product> _applyFilters(List<Product> products) {
    List<Product> filteredProducts = List.from(products);

    // Apply price filter
    filteredProducts =
        filteredProducts.where((product) {
          return product.price >= state.priceRange.start &&
              product.price <= state.priceRange.end;
        }).toList();

    // Apply on sale filter (placeholder logic)
    if (state.onSale) {
      filteredProducts =
          filteredProducts.where((product) {
            return product.price <
                1000; // Adjust this logic based on your sale criteria
          }).toList();
    }

    // Apply sorting
    filteredProducts = _applySorting(filteredProducts);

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

  List<CategoryModel> getAvailableCategories() {
    return state.categories.where((category) => category.available).toList();
  }

  List<CategoryModel> getParentCategories() {
    return state.categories
        .where((category) => category.parent == null)
        .toList();
  }

  // Get category by ID
  CategoryModel? getCategoryById(int id) {
    try {
      return state.categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }
}

// Controller Provider
final categoriesControllerProvider =
    StateNotifierProvider<CategoriesController, CategoriesState>((ref) {
      final categoryService = ref.read(categoryServiceProvider);
      return CategoriesController(categoryService);
    });
