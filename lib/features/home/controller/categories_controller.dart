// controllers/category_controller.dart
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/features/home/data/model/categorie_model.dart';
// Import your existing product model instead
// import 'package:caracess/path_to_your_product_model.dart';
import 'package:caracess/features/home/data/service/categories_services.dart';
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

  CategoriesState({
    this.categories = const [],
    this.isLoading = false,
    this.error,
    this.categoryProducts = const [],
    this.isLoadingProducts = false,
    this.selectedCategoryId,
  });

  CategoriesState copyWith({
    List<CategoryModel>? categories,
    bool? isLoading,
    String? error,
    List<Product>? categoryProducts,
    bool? isLoadingProducts,
    int? selectedCategoryId,
  }) {
    return CategoriesState(
      categories: categories ?? this.categories,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      categoryProducts: categoryProducts ?? this.categoryProducts,
      isLoadingProducts: isLoadingProducts ?? this.isLoadingProducts,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
    );
  }
}

// Categories Controller
class CategoriesController extends StateNotifier<CategoriesState> {
  final CategoriesServices _categoryService;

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
    state = state.copyWith(
      isLoadingProducts: true,
      error: null,
      selectedCategoryId: categoryId,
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
        throw Exception('Unexpected response format');
      }

      state = state.copyWith(
        categoryProducts: productResponse.products,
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
