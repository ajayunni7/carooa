import 'dart:io' show Platform;
import 'package:caracess/data/models/product_model.dart';
import 'package:dio/dio.dart';

class ProductService {
  final Dio _dio = Dio();

  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000/api';
    } else if (Platform.isIOS) {
      return 'http://127.0.0.1:8000/api';
    } else {
      throw UnsupportedError("Unsupported platform");
    }
  }

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await _dio.get('$baseUrl/products/products/');

      // Debug: Print the response to see the structure
      print('Response data: ${response.data}');
      print('Response type: ${response.data.runtimeType}');

      // Handle different response formats
      List<dynamic> productList;

      if (response.data is Map<String, dynamic>) {
        // If response is wrapped in an object (like Django REST pagination)
        final data = response.data as Map<String, dynamic>;
        if (data.containsKey('results')) {
          productList = data['results'] as List<dynamic>;
        } else if (data.containsKey('data')) {
          productList = data['data'] as List<dynamic>;
        } else {
          // If it's a single product wrapped in object
          productList = [data];
        }
      } else if (response.data is List) {
        // If response is directly a list
        productList = response.data as List<dynamic>;
      } else {
        throw Exception(
          'Unexpected response format: ${response.data.runtimeType}',
        );
      }

      return productList
          .map((json) => Product.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error details: $e');
      throw Exception('Failed to fetch products: $e');
    }
  }
}
