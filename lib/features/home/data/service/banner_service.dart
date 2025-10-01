import 'dart:io' show Platform;

import 'package:caracess/features/home/data/model/banner_model.dart';
import 'package:dio/dio.dart';

class BannerService {
  final Dio _dio = Dio();

  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000';
    } else if (Platform.isIOS) {
      return 'http://127.0.0.1:8000';
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  Future<List<BannerModel>> fetchBanners() async {
    try {
      final response = await _dio.get(
        '$baseUrl/api/coupon_promo/banner-create/',
      );

      final data = response.data;
      if (data is Map<String, dynamic> && data['message'] is List) {
        final List<dynamic> message = data['message'] as List<dynamic>;
        return message
            .whereType<Map<String, dynamic>>()
            .map(BannerModel.fromJson)
            .toList();
      } else if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(BannerModel.fromJson)
            .toList();
      }

      throw Exception('Unexpected banner response format');
    } catch (e) {
      throw Exception('Failed to fetch banners: $e');
    }
  }
}
