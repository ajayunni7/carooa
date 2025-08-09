import 'dart:convert';

import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/cart/data/model/cart_item_model.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:dio/dio.dart';

class CartService {
  final Dio _dio;
  CartService(this._dio);

  Future<List<CartItemModel>> fetchCartItems() async {
    final token = await StorageService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('No authentication token found. Please login first.');
    }
    if (await _isTokenExpired(token)) {
      throw Exception('Token is expired. Please login again.');
    }

    final response = await _dio.get(
      'http://10.0.2.2:8000/api/cart-item/',
      options: Options(
        headers: {'Authorization': 'JWT $token'},
        validateStatus: (status) => true,
      ),
    );

    if (response.statusCode == 401) {
      throw Exception('Authentication failed. Please login again.');
    }
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch cart: ${response.statusCode}');
    }

    final List<dynamic> responseData = response.data as List<dynamic>;
    return responseData
        .map((rawItem) => CartItemModel.fromJson(rawItem))
        .toList();
  }

  Future<bool> _isTokenExpired(String token) async {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return false;
      }

      final payload = parts[1];
      final normalized = payload.padRight(
        payload.length + (4 - payload.length % 4) % 4,
        '=',
      );
      final decoded = utf8.decode(base64Url.decode(normalized));
      final claims = json.decode(decoded);

      final exp = claims['exp'] as int?;
      if (exp == null) return false;

      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      return now > exp;
    } catch (_) {
      return false;
    }
  }

  Future<Product?> fetchProductById(int productId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) return null;

      print('🔍 Fetching product with ID: $productId');

      // Use the correct endpoint - try individual product endpoint first
      try {
        final response = await _dio.get(
          'http://10.0.2.2:8000/api/products/products/$productId/', // Try individual product endpoint
          options: Options(
            headers: {'Authorization': 'JWT $token'},
            validateStatus: (status) => true,
          ),
        );

        print('📡 Individual product response status: ${response.statusCode}');

        if (response.statusCode == 200) {
          print('✅ Found product via individual endpoint');
          print('📋 Product data: ${response.data}');
          return Product.fromJson(response.data);
        }
      } catch (e) {
        print('⚠️ Individual product endpoint failed: $e');
      }

      // Try alternative individual endpoint
      try {
        final response = await _dio.get(
          'http://10.0.2.2:8000/api/products/$productId/', // Alternative individual product endpoint
          options: Options(
            headers: {'Authorization': 'JWT $token'},
            validateStatus: (status) => true,
          ),
        );

        print('📡 Alternative product response status: ${response.statusCode}');

        if (response.statusCode == 200) {
          print('✅ Found product via alternative endpoint');
          print('📋 Product data: ${response.data}');
          return Product.fromJson(response.data);
        }
      } catch (e) {
        print('⚠️ Alternative product endpoint failed: $e');
      }

      // Fallback to list endpoint
      final listResponse = await _dio.get(
        'http://10.0.2.2:8000/api/products/', // Simplified endpoint path
        options: Options(
          headers: {'Authorization': 'JWT $token'},
          validateStatus: (status) => true,
        ),
      );

      if (listResponse.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (listResponse.statusCode != 200) {
        throw Exception('Failed to fetch products: ${listResponse.statusCode}');
      }

      // Handle both array and object responses
      dynamic responseData = listResponse.data;
      List<dynamic> productsData;

      print('📋 Response type: ${responseData.runtimeType}');
      print(
        '📋 Response keys: ${responseData is Map ? responseData.keys.toList() : 'Not a Map'}',
      );

      if (responseData is Map && responseData.containsKey('results')) {
        // Paginated response (DRF pagination)
        productsData = responseData['results'] as List<dynamic>;
        print('📋 Using paginated results: ${productsData.length} items');
      } else if (responseData is Map && responseData.containsKey('data')) {
        // Response wrapped in 'data' key
        productsData = responseData['data'] as List<dynamic>;
        print('📋 Using data key: ${productsData.length} items');
      } else if (responseData is List) {
        // Direct array response
        productsData = responseData;
        print('📋 Using direct array: ${productsData.length} items');
      } else if (responseData is Map) {
        // Try to find any array in the response
        String? arrayKey;
        for (var key in responseData.keys) {
          if (responseData[key] is List) {
            arrayKey = key;
            break;
          }
        }
        if (arrayKey != null) {
          productsData = responseData[arrayKey] as List<dynamic>;
          print(
            '📋 Using array from key "$arrayKey": ${productsData.length} items',
          );
        } else {
          print(
            '❌ No array found in response keys: ${responseData.keys.toList()}',
          );
          return null;
        }
      } else {
        print('❌ Unexpected response format: ${responseData.runtimeType}');
        return null;
      }

      // Find the product with matching ID
      for (var productJson in productsData) {
        try {
          final product = Product.fromJson(productJson);
          if (product.id == productId) {
            print('✅ Found product: ${product.name}');
            return product;
          }
        } catch (e) {
          print('⚠️ Error parsing product: $e');
          continue;
        }
      }

      print(
        '❌ Product with ID $productId not found in ${productsData.length} products',
      );
      return null;
    } catch (e) {
      print('❌ Error fetching product $productId: $e');
      return null;
    }
  }
  // Add these methods to your existing CartService class

  Future<void> clearAllCartItems() async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No authentication token found. Please login first.');
      }

      print('🗑️ Clearing all cart items from backend...');

      // First, get all cart items to delete them one by one
      final cartItems = await fetchCartItems();

      for (var item in cartItems) {
        await _dio.delete(
          'http://10.0.2.2:8000/api/cart-item/${item.id}/',
          options: Options(
            headers: {'Authorization': 'JWT $token'},
            validateStatus: (status) => true,
          ),
        );
      }

      print('✅ All cart items cleared from backend');
    } catch (e) {
      print('❌ Error clearing cart items: $e');
      throw Exception('Failed to clear cart: $e');
    }
  }

  Future<void> removeCartItem(int productId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No authentication token found. Please login first.');
      }

      print('🗑️ Removing cart item with product ID: $productId');

      // First, find the cart item with this product ID
      final cartItems = await fetchCartItems();
      final itemToRemove = cartItems.firstWhere(
        (item) => item.product == productId,
        orElse: () => throw Exception('Cart item not found'),
      );

      final response = await _dio.delete(
        'http://10.0.2.2:8000/api/cart-item/${itemToRemove.id}/',
        options: Options(
          headers: {'Authorization': 'JWT $token'},
          validateStatus: (status) => true,
        ),
      );

      if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to remove cart item: ${response.statusCode}');
      }

      print('✅ Cart item removed successfully');
    } catch (e) {
      print('❌ Error removing cart item: $e');
      throw Exception('Failed to remove cart item: $e');
    }
  }

  Future<void> updateCartItemQuantity(int productId, int newQuantity) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No authentication token found. Please login first.');
      }

      print(
        '📝 Updating cart item quantity: Product $productId -> $newQuantity',
      );

      // First, find the cart item with this product ID
      final cartItems = await fetchCartItems();
      final itemToUpdate = cartItems.firstWhere(
        (item) => item.product == productId,
        orElse: () => throw Exception('Cart item not found'),
      );

      final response = await _dio.patch(
        'http://10.0.2.2:8000/api/cart-item/${itemToUpdate.id}/',
        data: {'quantity': newQuantity},
        options: Options(
          headers: {'Authorization': 'JWT $token'},
          validateStatus: (status) => true,
        ),
      );

      if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (response.statusCode != 200) {
        throw Exception('Failed to update cart item: ${response.statusCode}');
      }

      print('✅ Cart item quantity updated successfully');
    } catch (e) {
      print('❌ Error updating cart item quantity: $e');
      throw Exception('Failed to update cart item quantity: $e');
    }
  }
}
