import 'package:dio/dio.dart';
import 'dart:convert';
import 'dart:io';
import 'package:caracess/features/wishlist/data/models/wishlist_model.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/shared/services/storage_service.dart';

class WishlistService {
  final Dio _dio;
  late final String baseUrl;

  WishlistService(this._dio) {
    baseUrl = _getBaseUrl();
    print('🔧 WishlistService initialized with baseUrl: $baseUrl');
  }

  String _getBaseUrl() {
    if (Platform.isAndroid) {
      // For Android emulator - use 10.0.2.2 instead of 127.0.0.1
      // This is the special IP that Android emulator uses to access host machine
      return 'http://10.0.2.2:8000';
    } else {
      // For iOS simulator/device
      return 'http://127.0.0.1:8000';
    }
  }

  Future<void> addToWishlist(int productId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No authentication token found. Please login first.');
      }

      if (await _isTokenExpired(token)) {
        throw Exception('Token is expired. Please login again.');
      }

      print('🔍 Platform: ${Platform.operatingSystem}');
      print(
        '🔍 Adding product $productId to wishlist at: $baseUrl/api/wishlist/',
      );

      final response = await _dio.post(
        '$baseUrl/api/wishlist/',
        data: {
          'products': [productId],
        },
        options: Options(
          headers: {
            'Authorization': 'JWT $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
          // connectTimeout: const Duration(seconds: 10),
        ),
      );

      print('🔍 Add to wishlist response status: ${response.statusCode}');
      print('🔍 Add to wishlist response data: ${response.data}');

      if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
          'Failed to add to wishlist: ${response.statusCode} - ${response.data}',
        );
      }

      print('✅ Product added to wishlist successfully');
    } on DioException catch (e) {
      print('❌ DioException adding to wishlist: ${e.type} - ${e.message}');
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
      print('❌ Error adding to wishlist: $e');
      rethrow;
    }
  }

  Future<void> removeFromWishlist(int productId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Authentication required.');
      }

      print('🗑️ Removing product $productId from wishlist');

      final wishlistItems = await fetchWishlist();

      WishlistItem? targetWishlistItem;
      for (var item in wishlistItems) {
        if (item.products.contains(productId)) {
          targetWishlistItem = item;
          break;
        }
      }

      if (targetWishlistItem == null) {
        throw Exception('Product not found in wishlist');
      }

      final wishlistItemId = targetWishlistItem.id;
      final updatedProducts = List<int>.from(targetWishlistItem.products)
        ..remove(productId);

      final url = '$baseUrl/api/wishlist/$wishlistItemId/';
      print('📡 PATCH request to: $url');
      print('📋 Request data: {"products": $updatedProducts}');

      final response = await _dio.patch(
        url,
        data: jsonEncode({'products': updatedProducts}),
        options: Options(
          headers: {
            'Authorization': 'JWT $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => true,
          //connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Remove from wishlist response status: ${response.statusCode}');

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to update wishlist: ${response.statusCode}');
      }

      print('✅ Product removed from wishlist successfully');
    } on DioException catch (e) {
      print('❌ DioException removing from wishlist: ${e.type} - ${e.message}');
      throw Exception('Failed to remove product from wishlist: Network error');
    } catch (e) {
      print('❌ Error removing from wishlist: $e');
      throw Exception('Failed to remove product from wishlist: $e');
    }
  }

  Future<List<WishlistItem>> fetchWishlist() async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        throw Exception('No authentication token found. Please login first.');
      }

      if (await _isTokenExpired(token)) {
        throw Exception('Token is expired. Please login again.');
      }

      print('🔍 Platform: ${Platform.operatingSystem}');
      print('🔍 Fetching wishlist from: $baseUrl/api/wishlist/');
      print('🔍 Fetching wishlist with token: ${token.substring(0, 20)}...');

      final response = await _dio.get(
        '$baseUrl/api/wishlist/',
        options: Options(
          headers: {'Authorization': 'JWT $token'},
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
          // connectTimeout: const Duration(seconds: 10),
        ),
      );

      print('🔍 Wishlist API response status: ${response.statusCode}');

      if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch wishlist: ${response.statusCode}');
      }

      final List<dynamic> responseData = response.data as List<dynamic>;
      print('✅ Successfully fetched ${responseData.length} wishlist items');

      return responseData
          .map((rawItem) => WishlistItem.fromJson(rawItem))
          .toList();
    } on DioException catch (e) {
      print('❌ DioException fetching wishlist: ${e.type} - ${e.message}');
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
      print('❌ Error fetching wishlist: $e');
      rethrow;
    }
  }

  Future<Product?> fetchProductById(int productId) async {
    try {
      final token = await StorageService.getToken();
      if (token == null) return null;

      print(
        '🔍 Fetching product with ID: $productId from: $baseUrl/api/products/products/',
      );

      final listResponse = await _dio.get(
        '$baseUrl/api/products/products/',
        options: Options(
          headers: {'Authorization': 'JWT $token'},
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
          //connectTimeout: const Duration(seconds: 10),
        ),
      );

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
    } on DioException catch (e) {
      print(
        '❌ DioException fetching product $productId: ${e.type} - ${e.message}',
      );
      return null;
    } catch (e) {
      print('❌ Error fetching product: $e');
      return null;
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
}
