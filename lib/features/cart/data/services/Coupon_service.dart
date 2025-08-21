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

      print('🔍 Platform: ${Platform.operatingSystem}');
      print('🔍 Fetching coupons from: $baseUrl/coupon_promo/coupon/');

      final res = await _dio.get(
        '$baseUrl/coupon_promo/coupon/',
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Coupons response status: ${res.statusCode}');

      if (res.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (res.statusCode != 200) {
        throw Exception('Failed to fetch coupons: ${res.statusCode}');
      }

      final List<Coupon_Model> coupons =
          (res.data['message'] as List)
              .map((e) => Coupon_Model.fromJson(e))
              .toList();

      print('✅ Successfully fetched ${coupons.length} coupons');
      return coupons;
    } on DioException catch (e) {
      print('❌ DioException fetching coupons: ${e.type} - ${e.message}');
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
      print('❌ Error fetching coupons: $e');
      rethrow;
    }
  }

  Future<Coupon_Model?> getCouponById(int couponId) async {
    try {
      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot fetch coupon");
      }

      print(
        '🔍 Fetching coupon by ID: $couponId from: $baseUrl/coupon_promo/coupon/$couponId/',
      );

      final res = await _dio.get(
        '$baseUrl/coupon_promo/coupon/$couponId/',
        options: Options(
          headers: headers,
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Coupon by ID response status: ${res.statusCode}');

      if (res.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (res.statusCode == 404) {
        return null; // Coupon not found
      }

      if (res.statusCode != 200) {
        throw Exception('Failed to fetch coupon: ${res.statusCode}');
      }

      final Coupon_Model coupon = Coupon_Model.fromJson(res.data);
      print('✅ Successfully fetched coupon: ${coupon.name}');
      return coupon;
    } on DioException catch (e) {
      print('❌ DioException fetching coupon by ID: ${e.type} - ${e.message}');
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
      print('❌ Error fetching coupon by ID: $e');
      rethrow;
    }
  }

  Future<void> applyCoupon(int couponId, int orderId) async {
    try {
      final headers = await _getAuthHeaders();
      if (headers.isEmpty) {
        throw Exception("No token found, cannot apply coupon");
      }

      print('🎫 Applying coupon: $couponId to order: $orderId');

      final res = await _dio.post(
        '$baseUrl/coupon_promo/apply-coupon/',
        data: {"coupon_id": couponId, "order_id": orderId},
        options: Options(
          headers: {...headers, 'Content-Type': 'application/json'},
          validateStatus: (status) => true,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      print('📡 Apply coupon response status: ${res.statusCode}');
      print('📋 Apply coupon response: ${res.data}');

      if (res.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (res.statusCode != 200 && res.statusCode != 201) {
        throw Exception('Failed to apply coupon: ${res.statusCode}');
      }

      print('✅ Coupon applied successfully');
    } on DioException catch (e) {
      print('❌ DioException applying coupon: ${e.type} - ${e.message}');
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
      print('❌ Error applying coupon: $e');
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

      print('🔍 Validating coupon: $couponId for order amount: $orderAmount');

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

      print('📡 Validate coupon response status: ${res.statusCode}');

      if (res.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      }

      if (res.statusCode == 200) {
        print('✅ Coupon is valid (server validation)');
        return true;
      } else if (res.statusCode == 404) {
        // Server endpoint doesn't exist, fallback to client-side validation
        print(
          '⚠️ Server validation endpoint not found, using client-side validation',
        );
        return await _validateCouponClientSide(
          couponId,
          orderAmount,
          productIds,
        );
      } else {
        print('❌ Coupon is not valid: ${res.data}');
        return false;
      }
    } on DioException catch (e) {
      print('❌ DioException validating coupon: ${e.type} - ${e.message}');

      // If it's a 404 or connection error, try client-side validation
      if (e.response?.statusCode == 404 ||
          e.type == DioExceptionType.connectionError ||
          e.message?.contains('404') == true) {
        print('🔄 Falling back to client-side validation due to server error');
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
      print('❌ Error validating coupon: $e');
      // Try client-side validation as last resort
      if (e.toString().contains('404') || e.toString().contains('not found')) {
        print('🔄 Attempting client-side validation as fallback');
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
      print('🔍 Starting client-side validation for coupon: $couponId');

      // Fetch the specific coupon
      final coupon = await getCouponById(couponId);

      if (coupon == null) {
        print('❌ Coupon not found: $couponId');
        return false;
      }

      print('✅ Found coupon: ${coupon.name}');

      // Check if coupon is active
      if (!coupon.activate) {
        print('❌ Coupon is not active');
        return false;
      }

      // Check date validity
      final now = DateTime.now();
      if (now.isBefore(coupon.startDate)) {
        print('❌ Coupon not yet active. Start date: ${coupon.startDate}');
        return false;
      }

      if (now.isAfter(coupon.endDate)) {
        print('❌ Coupon has expired. End date: ${coupon.endDate}');
        return false;
      }

      // Check usage limit
      if (coupon.useageLimit <= 0) {
        print('❌ Coupon usage limit exceeded. Limit: ${coupon.useageLimit}');
        return false;
      }

      // Check minimum purchase amount
      if (orderAmount < coupon.minPurchaseAmount) {
        print(
          '❌ Order amount ${orderAmount} is below minimum ${coupon.minPurchaseAmount}',
        );
        return false;
      }

      // Check product eligibility (only if coupon has specific restrictions)
      if (coupon.applicableProducts.isNotEmpty) {
        bool hasEligibleProduct = coupon.applicableProducts.any(
          (productId) => productIds.contains(productId),
        );

        if (!hasEligibleProduct) {
          print(
            '❌ No eligible products in cart. Required: ${coupon.applicableProducts}, Cart: $productIds',
          );
          return false;
        }

        print('✅ Found eligible products in cart');
      } else {
        print('✅ Coupon applies to all products');
      }

      print('✅ Client-side validation passed for coupon: ${coupon.name}');
      return true;
    } catch (e) {
      print('❌ Client-side validation failed: $e');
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
