// lib/features/cart/data/services/cart_service.dart - Simplified with interceptor handling

import 'package:caracess/features/cart/data/model/cart_item_model.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:dio/dio.dart';

class CartService {
  final ApiService _apiService;
  late final Dio _dio;

  CartService(this._apiService) {
    _dio = _apiService.dio; // Use the main Dio instance with interceptors
  }

  /// Fetch all cart items from the backend
  /// The auth interceptor will automatically handle token refresh if needed
  Future<List<CartItemModel>> fetchCartItems() async {
    try {
      final response = await _dio.get(
        '/api/cart-item/',
        options: Options(receiveTimeout: const Duration(seconds: 10)),
      );

      // No need to check for 401 - interceptor handles it automatically
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch cart: ${response.statusCode}');
      }

      final List<dynamic> responseData = response.data as List<dynamic>;
      final cartItems =
          responseData
              .map((rawItem) => CartItemModel.fromJson(rawItem))
              .toList();

      return cartItems;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception(
          'Connection timeout. Please check your network connection.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception(
          'Connection error. Please check if your server is running.',
        );
      }
      // Remove 401 handling - let interceptor handle it
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      rethrow;
    }
  }

  /// Fetch product details by ID
  Future<Product?> fetchProductById(int productId) async {
    try {
      final response = await _dio.get(
        '/api/products/products/',
        options: Options(receiveTimeout: const Duration(seconds: 10)),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch products: ${response.statusCode}');
      }

      // Handle different response formats
      dynamic responseData = response.data;
      List<dynamic> productsData;

      if (responseData is Map && responseData.containsKey('results')) {
        productsData = responseData['results'] as List<dynamic>;
      } else if (responseData is Map && responseData.containsKey('data')) {
        productsData = responseData['data'] as List<dynamic>;
      } else if (responseData is List) {
        productsData = responseData;
      } else if (responseData is Map) {
        // Find any array in the response
        String? arrayKey;
        for (var key in responseData.keys) {
          if (responseData[key] is List) {
            arrayKey = key;
            break;
          }
        }
        if (arrayKey != null) {
          productsData = responseData[arrayKey] as List<dynamic>;
        } else {
          return null;
        }
      } else {
        return null;
      }

      // Find the product with matching ID
      for (var productJson in productsData) {
        try {
          final product = Product.fromJson(productJson);
          if (product.id == productId) {
            return product;
          }
        } catch (e) {
          continue;
        }
      }
      return null;
    } on DioException {
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Add item to cart
  Future<void> addCartItem(int productId, int quantity) async {
    try {
      final response = await _dio.post(
        '/api/cart-item/',
        data: {'product': productId, 'quantity': quantity},
      );

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Failed to add item to cart: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to add product to cart: $e');
    }
  }

  /// Update cart item quantity
  Future<void> updateCartItemQuantity(int productId, int newQuantity) async {
    try {
      // First, find the cart item with this product ID
      final cartItems = await fetchCartItems();
      final itemToUpdate = cartItems.firstWhere(
        (item) => item.product == productId,
        orElse: () => throw Exception('Cart item not found'),
      );

      final response = await _dio.patch(
        '/api/cart-item/${itemToUpdate.id}/',
        data: {'quantity': newQuantity},
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update cart item: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to update cart item quantity: $e');
    }
  }

  /// Remove item from cart
  Future<void> removeCartItem(int productId) async {
    try {
      // First, find the cart item with this product ID
      final cartItems = await fetchCartItems();
      final itemToRemove = cartItems.firstWhere(
        (item) => item.product == productId,
        orElse: () => throw Exception('Cart item not found'),
      );

      final response = await _dio.delete('/api/cart-item/${itemToRemove.id}/');

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to remove cart item: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to remove cart item: $e');
    }
  }

  /// Clear all cart items
  Future<void> clearAllCartItems() async {
    try {
      // Get all cart items to delete them one by one
      final cartItems = await fetchCartItems();

      for (var item in cartItems) {
        await _dio.delete('/api/cart-item/${item.id}/');
      }
    } catch (e) {
      throw Exception('Failed to clear cart: $e');
    }
  }

  /// Test method to verify the token refresh flow
  /// This method will fail with 401 if the token is expired, triggering the interceptor
  Future<void> testTokenRefreshFlow() async {
    try {
      await _dio.get('/api/cart-item/');
    } catch (e) {
      rethrow;
    }
  }
}
