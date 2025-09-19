import 'dart:io' show Platform;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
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

  /// Submit a new review for a product
  Future<Review> submitReview({
    required int productId,
    required double rating,
    required String comment,
  }) async {
    try {
      if (kDebugMode) {
        print('📝 ===== SUBMIT REVIEW START =====');
        print('📝 Product ID: $productId');
        print('📝 Rating: $rating');
        print('📝 Comment: $comment');
        print('📝 Endpoint: $baseUrl/products/reviews/');
      }

      final response = await _dio.post(
        '$baseUrl/products/reviews/',
        data: {
          'product': productId,
          'rating': rating.toString(),
          'comment': comment,
        },
      );

      if (kDebugMode) {
        print('✅ Review submission SUCCESS!');
        print('✅ Response status: ${response.statusCode}');
        print('✅ Response data: ${response.data}');
        print('📝 ===== SUBMIT REVIEW END =====');
      }

      return Review.fromJson(response.data);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Review submission FAILED!');
        print('❌ Error: $e');
        print('📝 ===== SUBMIT REVIEW END =====');
      }
      throw Exception('Failed to submit review: $e');
    }
  }
}
