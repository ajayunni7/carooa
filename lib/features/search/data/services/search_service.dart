import 'dart:io' show Platform;

import 'package:caracess/data/models/product_model.dart';
import 'package:dio/dio.dart';

class SearchApiService {
  final Dio _dio = Dio();

  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000/api';
    } else if (Platform.isIOS) {
      return 'http://localhost:8000/api';
    } else {
      throw UnsupportedError("Unsupported platform");
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await _dio.get(
        '$baseUrl/products/search',
        queryParameters: {'query': query},
      );

      final data = response.data as List;
      return data.map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch products: $e');
    }
  }
}
