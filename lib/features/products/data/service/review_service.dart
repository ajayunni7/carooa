import 'dart:io' show Platform;
import 'package:dio/dio.dart';
import '../models/review_model.dart';

class ReviewService {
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

  Future<List<Review>> fetchReviews(int productId) async {
    try {
      final response = await _dio.get(
        '$baseUrl/products/reviews/product/$productId/',
      );

      final List data = response.data;

      return data.map((json) => Review.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to fetch reviews: $e');
    }
  }
}
