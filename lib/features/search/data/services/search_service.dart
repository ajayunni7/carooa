import 'package:dio/dio.dart';
import '../models/product_model.dart';

class SearchApiService {
  final Dio _dio = Dio();

  // You can customize this base URL later when your backend is ready
  static const String baseUrl = 'https://dummyjson.com';

  Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await _dio.get(
        '$baseUrl/products/search',
        queryParameters: {'q': query},
      );

      final productResponse = ProductResponse.fromJson(response.data);
      return productResponse.products;
    } catch (e) {
      throw Exception('Failed to fetch products: $e');
    }
  }
}
