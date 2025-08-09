import 'package:dio/dio.dart';
import 'dart:convert';
import 'package:caracess/features/wishlist/data/models/wishlist_model.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/shared/services/storage_service.dart';

class WishlistService {
  final Dio _dio;

  WishlistService(this._dio);

  Future<void> removeFromWishlist(int productId) async {
    final token = await StorageService.getToken();
    if (token == null || token.isEmpty)
      throw Exception('Authentication required.');

    final wishlistItems = await fetchWishlist();

    WishlistItem? targetWishlistItem;
    for (var item in wishlistItems) {
      if (item.products.contains(productId)) {
        targetWishlistItem = item;
        break;
      }
    }

    if (targetWishlistItem == null)
      throw Exception('Product not found in wishlist');

    final wishlistItemId = targetWishlistItem.id;
    final updatedProducts = List<int>.from(targetWishlistItem.products)
      ..remove(productId);

    final url = 'http://10.0.2.2:8000/api/wishlist/$wishlistItemId/';
    try {
      final response = await _dio.patch(
        url,
        data: jsonEncode({'products': updatedProducts}),
        options: Options(
          headers: {
            'Authorization': 'JWT $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          validateStatus:
              (status) => status != null && (status >= 200 && status < 300),
        ),
      );
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to update wishlist: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to remove product from wishlist: $e');
    }
  }

  Future<List<WishlistItem>> fetchWishlist() async {
    final token = await StorageService.getToken();
    if (token == null || token.isEmpty)
      throw Exception('No authentication token found. Please login first.');
    if (await _isTokenExpired(token))
      throw Exception('Token is expired. Please login again.');

    final response = await _dio.get(
      'http://10.0.2.2:8000/api/wishlist/',
      options: Options(
        headers: {'Authorization': 'JWT $token'},
        validateStatus: (status) => true,
      ),
    );

    if (response.statusCode == 401)
      throw Exception('Authentication failed. Please login again.');
    if (response.statusCode != 200)
      throw Exception('Failed to fetch wishlist: ${response.statusCode}');

    final List<dynamic> responseData = response.data as List<dynamic>;
    return responseData
        .map((rawItem) => WishlistItem.fromJson(rawItem))
        .toList();
  }

  Future<bool> _isTokenExpired(String token) async {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        // Not a JWT, cannot check expiry locally. Assume not expired, rely on backend.
        return false;
      }

      final payload = parts[1];
      // Robust base64 padding
      final normalized = payload.padRight(
        payload.length + (4 - payload.length % 4) % 4,
        '=',
      );
      final decoded = utf8.decode(base64Url.decode(normalized));
      final claims = json.decode(decoded);

      final exp = claims['exp'] as int?;
      if (exp == null) return false; // No exp claim, assume not expired

      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      return now > exp;
    } catch (_) {
      // If any error, assume not expired, rely on backend 401/403
      return false;
    }
  }

  Future<void> addToWishlist(int productId) async {
    final token = await StorageService.getToken();
    if (token == null)
      throw Exception('No authentication token found. Please login first.');
    if (await _isTokenExpired(token))
      throw Exception('Token is expired. Please login again.');

    final response = await _dio.post(
      'http://10.0.2.2:8000/api/wishlist/',
      data: {
        'products': [productId],
      },
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add to wishlist: ${response.statusCode}');
    }
  }

  Future<Product?> fetchProductById(int productId) async {
    final token = await StorageService.getToken();
    if (token == null) return null;

    print('🔍 Fetching product with ID: $productId');

    final listResponse = await _dio.get(
      'http://10.0.2.2:8000/api/products/products/',
      options: Options(
        headers: {'Authorization': 'JWT $token'},
        validateStatus: (status) => true,
      ),
    );

    print('🔍 Products API response status: ${listResponse.statusCode}');
    print('🔍 Products API response data: ${listResponse.data}');

    if (listResponse.statusCode == 200) {
      final productsList = listResponse.data as List<dynamic>;
      print('🔍 Found ${productsList.length} products in response');

      final productData = productsList.firstWhere(
        (product) => product['id'] == productId,
        orElse: () => null,
      );

      if (productData != null) {
        print('✅ Found product data: $productData');
        return Product.fromJson(productData);
      } else {
        print('❌ Product with ID $productId not found in products list');
        return null;
      }
    } else {
      print('❌ Products API failed with status: ${listResponse.statusCode}');
      return null;
    }
  }
}
