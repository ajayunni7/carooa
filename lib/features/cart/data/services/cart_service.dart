// lib/features/cart/data/services/cart_service.dart - Simplified with interceptor handling
import 'dart:convert';
import 'dart:io';

import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/cart/data/model/cart_item_model.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class CartService {
  final ApiService _apiService;
  late final Dio _dio;

  CartService(this._apiService) {
    _dio = _apiService.dio; // Use the main Dio instance with interceptors
    if (kDebugMode) {
      print('🛒 CartService initialized with centralized Dio instance');
    }
  }

  /// Fetch all cart items from the backend
  /// The auth interceptor will automatically handle token refresh if needed
  Future<List<CartItemModel>> fetchCartItems() async {
    try {
      if (kDebugMode) {
        print('🛒 Fetching cart items from: /api/cart-item/');
      }

      final response = await _dio.get(
        '/api/cart-item/',
        options: Options(receiveTimeout: const Duration(seconds: 10)),
      );

      if (kDebugMode) {
        print('🛒 Cart items response status: ${response.statusCode}');
      }

      // No need to check for 401 - interceptor handles it automatically
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch cart: ${response.statusCode}');
      }

      final List<dynamic> responseData = response.data as List<dynamic>;
      final cartItems =
          responseData
              .map((rawItem) => CartItemModel.fromJson(rawItem))
              .toList();

      if (kDebugMode) {
        print('✅ Successfully fetched ${cartItems.length} cart items');
      }

      return cartItems;
    } on DioException catch (e) {
      if (kDebugMode) {
        print('❌ DioException in fetchCartItems: ${e.type} - ${e.message}');
      }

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
      if (kDebugMode) {
        print('❌ General exception in fetchCartItems: $e');
      }
      rethrow;
    }
  }

  /// Fetch product details by ID
  Future<Product?> fetchProductById(int productId) async {
    try {
      if (kDebugMode) {
        print('🛒 Fetching product with ID: $productId');
      }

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
          if (kDebugMode) {
            print(
              '❌ No array found in response keys: ${responseData.keys.toList()}',
            );
          }
          return null;
        }
      } else {
        if (kDebugMode) {
          print('❌ Unexpected response format: ${responseData.runtimeType}');
        }
        return null;
      }

      // Find the product with matching ID
      for (var productJson in productsData) {
        try {
          final product = Product.fromJson(productJson);
          if (product.id == productId) {
            if (kDebugMode) {
              print('✅ Found product: ${product.name}');
            }
            return product;
          }
        } catch (e) {
          if (kDebugMode) {
            print('❌ Error parsing product: $e');
          }
          continue;
        }
      }

      if (kDebugMode) {
        print(
          '⚠️ Product with ID $productId not found in ${productsData.length} products',
        );
      }
      return null;
    } on DioException catch (e) {
      if (kDebugMode) {
        print(
          '❌ DioException fetching product $productId: ${e.type} - ${e.message}',
        );
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error fetching product $productId: $e');
      }
      return null;
    }
  }

  /// Add item to cart
  Future<void> addCartItem(int productId, int quantity) async {
    try {
      if (kDebugMode) {
        print('🛒 Adding product $productId to cart with quantity $quantity');
      }

      final response = await _dio.post(
        '/api/cart-item/',
        data: {'product': productId, 'quantity': quantity},
      );

      if (kDebugMode) {
        print('✅ Add to cart response status: ${response.statusCode}');
      }

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Failed to add item to cart: ${response.statusCode}');
      }

      if (kDebugMode) {
        print('✅ Product added to cart successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error adding product to cart: $e');
      }
      throw Exception('Failed to add product to cart: $e');
    }
  }

  /// Update cart item quantity
  Future<void> updateCartItemQuantity(int productId, int newQuantity) async {
    try {
      if (kDebugMode) {
        print(
          '🛒 Updating cart item quantity: Product $productId -> $newQuantity',
        );
      }

      // First, find the cart item with this product ID
      final cartItems = await fetchCartItems();
      final itemToUpdate = cartItems.firstWhere(
        (item) => item.product == productId,
        orElse: () => throw Exception('Cart item not found'),
      );

      if (kDebugMode) {
        print(
          '🛒 Found cart item ID: ${itemToUpdate.id} for product: $productId',
        );
      }

      final response = await _dio.patch(
        '/api/cart-item/${itemToUpdate.id}/',
        data: {'quantity': newQuantity},
      );

      if (kDebugMode) {
        print('✅ Update quantity response status: ${response.statusCode}');
      }

      if (response.statusCode != 200) {
        throw Exception('Failed to update cart item: ${response.statusCode}');
      }

      if (kDebugMode) {
        print('✅ Cart item quantity updated successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error updating cart item quantity: $e');
      }
      throw Exception('Failed to update cart item quantity: $e');
    }
  }

  /// Remove item from cart
  Future<void> removeCartItem(int productId) async {
    try {
      if (kDebugMode) {
        print('🛒 Removing cart item with product ID: $productId');
      }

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

      if (kDebugMode) {
        print('✅ Cart item removed successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error removing cart item: $e');
      }
      throw Exception('Failed to remove cart item: $e');
    }
  }

  /// Clear all cart items
  Future<void> clearAllCartItems() async {
    try {
      if (kDebugMode) {
        print('🛒 Clearing all cart items from backend...');
      }

      // Get all cart items to delete them one by one
      final cartItems = await fetchCartItems();

      for (var item in cartItems) {
        await _dio.delete('/api/cart-item/${item.id}/');
      }

      if (kDebugMode) {
        print('✅ All cart items cleared from backend');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error clearing cart items: $e');
      }
      throw Exception('Failed to clear cart: $e');
    }
  }

  /// Test method to verify the token refresh flow
  /// This method will fail with 401 if the token is expired, triggering the interceptor
  Future<void> testTokenRefreshFlow() async {
    try {
      if (kDebugMode) {
        print('🧪 Testing token refresh flow...');
      }

      final response = await _dio.get('/api/cart-item/');

      if (kDebugMode) {
        print('🧪 Test successful: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('🧪 Test failed: $e');
      }
      rethrow;
    }
  }
}
