import 'dart:io';
import 'package:caracess/features/cart/data/model/Coupon_model.dart';
import 'package:dio/dio.dart';

import 'package:caracess/shared/services/storage_service.dart';

class CouponService {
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

  /// Retrieves token from storage with correct JWT format
  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await StorageService.getToken();
    if (token == null || token.isEmpty) {
      return {};
    }

    // Using "JWT" prefix as per your current setup
    return {"Authorization": "JWT $token"};
  }

  Future<List<Coupon_Model>> fetchCoupons() async {
    try {
      final headers = await _getAuthHeaders();
      final res = await _dio.get(
        '$baseUrl/coupon_promo/coupon/',
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (res.statusCode != 200) {
        throw Exception('Failed to fetch coupons: ${res.statusCode}');
      }

      final List<Coupon_Model> coupons =
          (res.data['message'] as List)
              .map((e) => Coupon_Model.fromJson(e))
              .toList();
      return coupons;
    } on DioException catch (e) {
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
      rethrow;
    }
  }

  Future<Coupon_Model?> getCouponById(int couponId) async {
    try {
      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot fetch coupon");
      }

      final res = await _dio.get(
        '$baseUrl/coupon_promo/coupon/$couponId/',
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (res.statusCode == 404) {
        return null; // Coupon not found
      }

      if (res.statusCode != 200) {
        throw Exception('Failed to fetch coupon: ${res.statusCode}');
      }

      final Coupon_Model coupon = Coupon_Model.fromJson(res.data);
      return coupon;
    } on DioException catch (e) {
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
      rethrow;
    }
  }

  Future<void> applyCoupon(int couponId, int orderId) async {
    try {
      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot apply coupon");
      }

      final res = await _dio.post(
        '$baseUrl/coupon_promo/apply-coupon/',
        data: {"coupon_id": couponId, "order_id": orderId},
        options: Options(
          headers: {...headers, 'Content-Type': 'application/json'},
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (res.statusCode != 200 && res.statusCode != 201) {
        throw Exception('Failed to apply coupon: ${res.statusCode}');
      }

    } on DioException catch (e) {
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
      rethrow;
    }
  }

  Future<bool> validateCoupon(
    int couponId,
    double orderAmount,
    List<int> productIds,
  ) async {
    try {
      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot validate coupon");
      }

      final res = await _dio.post(
        '$baseUrl/coupon_promo/validate-coupon/',
        data: {
          "coupon_id": couponId,
          "order_amount": orderAmount,
          "product_ids": productIds,
        },
        options: Options(
          headers: {...headers, 'Content-Type': 'application/json'},
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (res.statusCode == 200) {
        return true;
      } else if (res.statusCode == 404) {
        return await _validateCouponClientSide(
          couponId,
          orderAmount,
          productIds,
        );
      } else {
        return false;
      }
    } on DioException catch (e) {
      // If it's a 404 or connection error, try client-side validation
      if (e.response?.statusCode == 404 ||
          e.type == DioExceptionType.connectionError ||
          e.message?.contains('404') == true) {
        return await _validateCouponClientSide(
          couponId,
          orderAmount,
          productIds,
        );
      }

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
      // Try client-side validation as last resort
      if (e.toString().contains('404') || e.toString().contains('not found')) {
        return await _validateCouponClientSide(
          couponId,
          orderAmount,
          productIds,
        );
      }
      rethrow;
    }
  }

  /// Client-side coupon validation fallback
  Future<bool> _validateCouponClientSide(
    int couponId,
    double orderAmount,
    List<int> productIds,
  ) async {
    try {
      // Fetch the specific coupon
      final coupon = await getCouponById(couponId);

      if (coupon == null) {
        return false;
      }

      // Check if coupon is active
      if (!coupon.activate) {
        return false;
      }

      // Check date validity
      final now = DateTime.now();
      if (now.isBefore(coupon.startDate)) {
        return false;
      }

      if (now.isAfter(coupon.endDate)) {
        return false;
      }

      // Check usage limit
      if (coupon.useageLimit <= 0) {
        return false;
      }

      // Check minimum purchase amount
      if (orderAmount < coupon.minPurchaseAmount) {
        return false;
      }

      // Check product eligibility (only if coupon has specific restrictions)
      if (coupon.applicableProducts.isNotEmpty) {
        bool hasEligibleProduct = coupon.applicableProducts.any(
          (productId) => productIds.contains(productId),
        );

        if (!hasEligibleProduct) {
          return false;
        }
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  // Helper methods for filtering coupons (client-side)
  List<Coupon_Model> getActiveCoupons(List<Coupon_Model> coupons) {
    final now = DateTime.now();
    return coupons
        .where(
          (coupon) =>
              coupon.activate &&
              now.isAfter(coupon.startDate) &&
              now.isBefore(coupon.endDate) &&
              coupon.useageLimit > 0,
        )
        .toList();
  }

  List<Coupon_Model> getCouponsForProducts(
    List<Coupon_Model> coupons,
    List<int> productIds,
  ) {
    return coupons
        .where(
          (coupon) => coupon.applicableProducts.any(
            (productId) => productIds.contains(productId),
          ),
        )
        .toList();
  }

  List<Coupon_Model> getCouponsForMinAmount(
    List<Coupon_Model> coupons,
    double orderAmount,
  ) {
    return coupons
        .where((coupon) => orderAmount >= coupon.minPurchaseAmount)
        .toList();
  }
}
