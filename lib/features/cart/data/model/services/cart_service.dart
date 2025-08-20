import 'dart:convert';
import 'dart:io';

import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/cart/data/model/cart_item_model.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:dio/dio.dart';

class CartService {
  final Dio _dio;
  late final String baseUrl;

  CartService(this._dio) {
    baseUrl = _getBaseUrl();
    print('🔧 CartService initialized with baseUrl: $baseUrl');
  }

  String _getBaseUrl() {
    if (Platform.isAndroid) {
      // For Android emulator - use 10.0.2.2 instead of 127.0.0.1
      return 'http://10.0.2.2:8000/api';
      // For physical Android device, replace with your computer's IP address:
      // return 'http://YOUR_COMPUTER_IP:8000/api';
    } else {
      // For iOS simulator/device
      return 'http://127.0.0.1:8000/api';
    }
  }

  Future<List<CartItemModel>> fetchCartItems() async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No authentication token found. Please login first.');
      }
      if (await _isTokenExpired(token)) {
        throw Exception('Token is expired. Please login again.');
      }

      print('🔍 Platform: ${Platform.operatingSystem}');
      print('🔍 Fetching cart items from: $baseUrl/cart-item/');

      final response = await _dio.get(
        '$baseUrl/cart-item/',
        options: Options(
          headers: {'Authorization': 'JWT $token'},
          validateStatus: (status) => true,
          // connectTimeout: Duration(seconds: 10),
          receiveTimeout: Duration(seconds: 10),
        ),
      );

      print('📡 Response status: ${response.statusCode}');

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
    } on DioException catch (e) {
      print('❌ DioException type: ${e.type}');
      print('❌ DioException message: ${e.message}');
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception(
          'Connection timeout. Please check your network connection.',
        );
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception(
          'Connection error. Please check if your server is running and accessible.',
        );
      }
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      print('❌ General exception: $e');
      rethrow;
    }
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

      print(
        '🔍 Fetching product with ID: $productId from: $baseUrl/products/products/',
      );

      final response = await _dio.get(
        '$baseUrl/products/products/',
        options: Options(
          headers: {'Authorization': 'JWT $token'},
          validateStatus: (status) => true,
          //connectTimeout: Duration(seconds: 10),
          receiveTimeout: Duration(seconds: 10),
        ),
      );

      if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch products: ${response.statusCode}');
      }

      // Handle both array and object responses
      dynamic responseData = response.data;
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
    } on DioException catch (e) {
      print(
        '❌ DioException fetching product $productId: ${e.type} - ${e.message}',
      );
      return null;
    } catch (e) {
      print('❌ Error fetching product $productId: $e');
      return null;
    }
  }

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
          '$baseUrl/cart-item/${item.id}/',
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
        '$baseUrl/cart-item/${itemToRemove.id}/',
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
      print(
        '🔍 Found ${cartItems.length} cart items, looking for product $productId',
      );

      final itemToUpdate = cartItems.firstWhere(
        (item) => item.product == productId,
        orElse: () => throw Exception('Cart item not found'),
      );

      print('✅ Found cart item ID: ${itemToUpdate.id} for product: $productId');

      print(
        '📡 Sending PATCH request to: $baseUrl/cart-item/${itemToUpdate.id}/',
      );
      print('📋 Request data: {"quantity": $newQuantity}');

      final response = await _dio.patch(
        '$baseUrl/cart-item/${itemToUpdate.id}/',
        data: {'quantity': newQuantity},
        options: Options(
          headers: {'Authorization': 'JWT $token'},
          validateStatus: (status) => true,
        ),
      );

      print('📡 Response status: ${response.statusCode}');
      print('📋 Response data: ${response.data}');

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

  Future<void> addCartItem(int productId, int quantity) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No authentication token found. Please login again.');
      }

      print('🛒 Adding product $productId to cart with quantity $quantity');
      print('📡 POST request to: $baseUrl/cart-item/');

      final response = await _dio.post(
        '$baseUrl/cart-item/',
        data: {'product': productId, 'quantity': quantity},
        options: Options(
          headers: {'Authorization': 'JWT $token'},
          validateStatus: (status) => true,
        ),
      );

      print('📡 Add to cart response status: ${response.statusCode}');
      print('📋 Add to cart response data: ${response.data}');

      if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Failed to add item to cart: ${response.statusCode}');
      }

      print('✅ Product added to cart successfully');
    } catch (e) {
      print('❌ Error adding product to cart: $e');
      throw Exception('Failed to add product to cart: $e');
    }
  }
}
