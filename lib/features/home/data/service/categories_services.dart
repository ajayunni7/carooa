import 'dart:io' show Platform;
import 'package:caracess/features/home/data/model/categorie_model.dart';
import 'package:dio/dio.dart';

class CategoriesServices {
  final Dio _dio = Dio();

  static get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000/api';
    } else if (Platform.isIOS) {
      return 'http://127.0.0.1:8000/api';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  // Get all categories
  Future<List<CategoryModel>> getCategorie() async {
    try {
      final response = await _dio.get('$baseUrl/products/categories/');
      final List data = response.data;
      return data.map((json) => CategoryModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch categories: $e');
    }
  }

  // 🔥 UPDATED: Return dynamic to handle different response formats
  Future<dynamic> getProductsByCategory(int categoryId) async {
    try {
      final response = await _dio.get(
        '$baseUrl/products/categories/$categoryId/products/',
      );
      return response.data; // Return the raw data to be processed by controller
    } catch (e) {
      throw Exception('Failed to fetch products by category: $e');
    }
  }

  Future<CategoryModel> getCategoryById(int id) async {
    try {
      final response = await _dio.get('$baseUrl/products/categories/$id/');
      return CategoryModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to fetch category: $e');
    }
  }
}
