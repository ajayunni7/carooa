// order_service.dart

import 'dart:io';
import 'package:caracess/features/Orders/data/model/order_model.dart';
import 'package:dio/dio.dart';

class OrderService {
  final Dio _dio;

  OrderService(this._dio) {
    print(
      '🔧 OrderService initialized with Dio baseUrl: ${_dio.options.baseUrl}',
    );
  }

  // Get user orders
  Future<List<Order>> getUserOrders() async {
    try {
      print('🔍 Platform: ${Platform.operatingSystem}');

      final response = await _dio.get(
        '/api/orders/user-orders/',
        options: Options(receiveTimeout: const Duration(seconds: 15)),
      );

      print('📡 Orders API response status: ${response.statusCode}');
      print('📋 Orders API response data: ${response.data}');

      if (response.statusCode == 200) {
        final ordersData = response.data as List<dynamic>;
        print('📦 Found ${ordersData.length} orders');

        final orders = <Order>[];
        for (var rawOrder in ordersData) {
          final order = Order.fromJson(rawOrder);
          orders.add(order);
        }

        print(
          '✅ OrderController: Fetched ${orders.length} orders successfully',
        );
        return orders;
      } else {
        print('❌ Orders API returned status: ${response.statusCode}');
        throw Exception('Failed to fetch orders: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('❌ DioException in getUserOrders: ${e.message}');
      if (e.response != null) {
        print('❌ Response data: ${e.response!.data}');
        print('❌ Response status: ${e.response!.statusCode}');
      }
      rethrow;
    } catch (e) {
      print('❌ Unexpected error in getUserOrders: $e');
      rethrow;
    }
  }

  // Get order by ID
  Future<Order> getOrderById(int orderId) async {
    try {
      final response = await _dio.get(
        '/api/orders/user-orders/$orderId/',
        options: Options(receiveTimeout: const Duration(seconds: 15)),
      );

      if (response.statusCode == 200) {
        final orderData = response.data as Map<String, dynamic>;
        print('🔍 getOrderById - Raw API response: $orderData');
        print(
          '🔍 getOrderById - Payment method from API: ${orderData['payment_method']}',
        );
        final order = Order.fromJson(orderData);
        print(
          '🔍 getOrderById - Parsed order payment method: ${order.paymentMethod}',
        );
        return order;
      } else {
        throw Exception('Failed to fetch order: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('❌ DioException in getOrderById: ${e.message}');
      if (e.response != null) {
        print('❌ Response data: ${e.response!.data}');
        print('❌ Response status: ${e.response!.statusCode}');
      }
      rethrow;
    } catch (e) {
      print('❌ Unexpected error in getOrderById: $e');
      rethrow;
    }
  }

  // Get detailed order with items by ID
  Future<Order> getOrderWithItems(int orderId) async {
    try {
      final response = await _dio.get(
        '/api/orders/user-orders/$orderId/',
        options: Options(receiveTimeout: const Duration(seconds: 15)),
      );
      if (response.statusCode == 200) {
        final orderData = response.data as Map<String, dynamic>;
        final order = Order.fromJson(orderData);
        return order;
      } else {
        throw Exception(
          'Failed to fetch order details: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      print('❌ DioException in getOrderWithItems: ${e.message}');
      if (e.response != null) {
        print('❌ Response data: ${e.response!.data}');
        print('❌ Response status: ${e.response!.statusCode}');
      }
      rethrow;
    } catch (e) {
      print('❌ Unexpected error in getOrderWithItems: $e');
      rethrow;
    }
  }

  // Cancel order
  Future<Order> cancelOrder(int orderId) async {
    try {
      print('🚫 Cancelling order: $orderId');

      final response = await _dio.post(
        '/api/orders/user-orders/$orderId/cancel/',
        options: Options(receiveTimeout: const Duration(seconds: 15)),
      );

      print('📡 Cancel order response status: ${response.statusCode}');
      print('📋 Cancel order response data: ${response.data}');

      if (response.statusCode == 200) {
        final responseData = response.data;

        // Check if response contains full order data or just a message
        if (responseData is Map<String, dynamic> &&
            responseData.containsKey('id')) {
          // Full order data returned
          final order = Order.fromJson(responseData);
          print('✅ Order cancelled successfully: ${order.id}');
          return order;
        } else {
          // Only message returned, fetch the updated order
          print(
            '📝 Cancel response contains message only, fetching updated order...',
          );
          final updatedOrder = await getOrderById(orderId);
          print('✅ Order cancelled successfully: ${updatedOrder.id}');
          return updatedOrder;
        }
      } else {
        throw Exception('Failed to cancel order: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('❌ DioException in cancelOrder: ${e.message}');
      if (e.response != null) {
        print('❌ Response data: ${e.response!.data}');
        print('❌ Response status: ${e.response!.statusCode}');
      }
      rethrow;
    } catch (e) {
      print('❌ Unexpected error in cancelOrder: $e');
      rethrow;
    }
  }

  // Get product details by ID
  Future<Map<String, dynamic>?> getProductById(int productId) async {
    try {
      print('🛍️ Fetching product details for ID: $productId');
      print('🛍️ API URL: ${_dio.options.baseUrl}/api/products/products/');

      final response = await _dio.get(
        '/api/products/products/',
        options: Options(receiveTimeout: const Duration(seconds: 15)),
      );

      print('🛍️ Product API response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final productsList = response.data as List<dynamic>;
        print('🛍️ Found ${productsList.length} products in API response');

        // Find the product with matching ID
        for (final productData in productsList) {
          final product = productData as Map<String, dynamic>;
          if (product['id'] == productId) {
            print('✅ Product found: ${product['name']}');
            print('✅ Product price: ${product['price']}');

            // Extract image URL from image_list
            String imageUrl = '';
            if (product['image_list'] != null &&
                (product['image_list'] as List).isNotEmpty) {
              final imageList = product['image_list'] as List<dynamic>;
              if (imageList.isNotEmpty) {
                final firstImage = imageList[0] as Map<String, dynamic>;
                imageUrl = firstImage['image'] ?? '';
              }
            }
            print('✅ Product image: $imageUrl');

            // Return product data with image URL
            return {
              'id': product['id'],
              'name': product['name'],
              'price': product['price'],
              'image': imageUrl,
              'description': product['description'],
              'stock': product['stock'],
            };
          }
        }

        print('❌ Product with ID $productId not found in API response');
        return null;
      } else {
        print('❌ Failed to fetch products: ${response.statusCode}');
        return null;
      }
    } on DioException catch (e) {
      print('❌ DioException fetching product $productId: ${e.message}');
      if (e.response != null) {
        print('❌ Response data: ${e.response!.data}');
        print('❌ Response status: ${e.response!.statusCode}');
      }
      return null;
    } catch (e) {
      print('❌ Unexpected error fetching product $productId: $e');
      return null;
    }
  }

  // Get address details by ID
  Future<Map<String, dynamic>?> getAddressById(int addressId) async {
    try {
      print('🏠 Fetching address details for ID: $addressId');

      final response = await _dio.get(
        '/api/auth/addresses/$addressId/',
        options: Options(receiveTimeout: const Duration(seconds: 15)),
      );

      if (response.statusCode == 200) {
        final addressData = response.data as Map<String, dynamic>;
        print('✅ Address fetched successfully: $addressData');
        return addressData;
      } else {
        print('❌ Failed to fetch address: ${response.statusCode}');
        return null;
      }
    } on DioException catch (e) {
      print('❌ Error fetching address $addressId: $e');
      return null;
    } catch (e) {
      print('❌ Unexpected error fetching address $addressId: $e');
      return null;
    }
  }
}
