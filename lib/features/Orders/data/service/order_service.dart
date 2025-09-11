// order_service.dart

import 'dart:io';
import 'package:caracess/features/Orders/data/model/order_model.dart';
import 'package:dio/dio.dart';

import 'package:caracess/shared/services/storage_service.dart'; // Import your storage service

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
      print('🔍 Fetching user orders from: /api/orders/user-orders/');

      final response = await _dio.get(
        '/api/orders/user-orders/',
        options: Options(receiveTimeout: Duration(seconds: 10)),
      );

      print('📡 Response status: ${response.statusCode}');
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch orders: ${response.statusCode}');
      }

      final dynamic responseData = response.data;
      List<dynamic> ordersData;

      print('📋 Response type: ${responseData.runtimeType}');
      print(
        '📋 Response keys: ${responseData is Map ? responseData.keys.toList() : 'Not a Map'}',
      );

      if (responseData is Map && responseData.containsKey('results')) {
        // Paginated response (DRF pagination)
        ordersData = responseData['results'] as List<dynamic>;
        print('📋 Using paginated results: ${ordersData.length} orders');
      } else if (responseData is Map && responseData.containsKey('data')) {
        // Response wrapped in 'data' key
        ordersData = responseData['data'] as List<dynamic>;
        print('📋 Using data key: ${ordersData.length} orders');
      } else if (responseData is List) {
        // Direct array response
        ordersData = responseData;
        print('📋 Using direct array: ${ordersData.length} orders');
      } else if (responseData is Map) {
        // Try to find any array in the response
        String? arrayKey;
        for (var key in responseData.keys) {
          if (responseData[key] is List) {
            arrayKey = key;
            break;
          }
        }
        if (arrayKey != null) {
          ordersData = responseData[arrayKey] as List<dynamic>;
          print(
            '📋 Using array from key "$arrayKey": ${ordersData.length} orders',
          );
        } else {
          print(
            '❌ No array found in response keys: ${responseData.keys.toList()}',
          );
          return [];
        }
      } else {
        print('❌ Unexpected response format: ${responseData.runtimeType}');
        return [];
      }

      return ordersData.map((rawOrder) => Order.fromJson(rawOrder)).toList();
    } on DioException catch (e) {
      print('❌ DioException type: ${e.type}');
      print('❌ DioException message: ${e.message}');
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
      print('❌ General exception: $e');
      rethrow;
    }
  }

  // Get order by ID
  Future<Order> getOrderById(String orderId) async {
    try {
      print(
        '🔍 Fetching order ID: $orderId from: /api/orders/user-orders/$orderId/',
      );

      final response = await _dio.get(
        '/api/orders/user-orders/$orderId/',
        options: Options(receiveTimeout: Duration(seconds: 10)),
      );

      print('📡 Response status: ${response.statusCode}');
      if (response.statusCode == 404) {
        throw Exception('Order not found.');
      }
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch order: ${response.statusCode}');
      }

      return Order.fromJson(response.data);
    } on DioException catch (e) {
      print('❌ DioException fetching order $orderId: ${e.type} - ${e.message}');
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
      print('❌ Error fetching order $orderId: $e');
      rethrow;
    }
  }

  // Create new order
  Future<Order> createOrder(Map<String, dynamic> orderData) async {
    try {
      print('🛒 Creating new order');
      print('📡 POST request to: /api/orders/');
      print('📋 Order data: $orderData');

      final response = await _dio.post(
        '/api/orders/',
        data: orderData,
        options: Options(receiveTimeout: Duration(seconds: 15)),
      );

      print('📡 Create order response status: ${response.statusCode}');
      print('📋 Create order response data: ${response.data}');
      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Failed to create order: ${response.statusCode}');
      }

      print('✅ Order created successfully');
      return Order.fromJson(response.data);
    } on DioException catch (e) {
      print('❌ DioException creating order: ${e.type} - ${e.message}');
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
      print('❌ Error creating order: $e');
      rethrow;
    }
  }

  // Update order status
  Future<Order> updateOrderStatus(int orderId, String status) async {
    try {
      print('📝 Updating order $orderId status to: $status');
      print('📡 PATCH request to: /api/orders/$orderId/');

      final response = await _dio.patch(
        '/api/orders/$orderId/',
        data: {'status': status},
        options: Options(receiveTimeout: Duration(seconds: 10)),
      );

      print('📡 Update status response: ${response.statusCode}');
      print('📋 Update status response data: ${response.data}');
      if (response.statusCode == 404) {
        throw Exception('Order not found.');
      }
      if (response.statusCode != 200) {
        throw Exception('Failed to update order: ${response.statusCode}');
      }

      print('✅ Order status updated successfully');
      return Order.fromJson(response.data);
    } on DioException catch (e) {
      print('❌ DioException updating order $orderId: ${e.type} - ${e.message}');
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
      print('❌ Error updating order $orderId: $e');
      rethrow;
    }
  }

  // Get orders by status
  Future<List<Order>> getOrdersByStatus(String status) async {
    try {
      print('🔍 Fetching orders with status: $status');
      print('📡 GET request to: /api/orders/user-orders/?status=$status');

      final response = await _dio.get(
        '/api/orders/user-orders/',
        queryParameters: {'status': status},
        options: Options(receiveTimeout: Duration(seconds: 10)),
      );

      print('📡 Response status: ${response.statusCode}');
      if (response.statusCode != 200) {
        throw Exception(
          'Failed to fetch orders by status: ${response.statusCode}',
        );
      }

      final dynamic responseData = response.data;
      List<dynamic> ordersData;

      if (responseData is Map && responseData.containsKey('results')) {
        ordersData = responseData['results'] as List<dynamic>;
      } else if (responseData is List) {
        ordersData = responseData;
      } else {
        ordersData = [];
      }

      return ordersData.map((rawOrder) => Order.fromJson(rawOrder)).toList();
    } on DioException catch (e) {
      print(
        '❌ DioException fetching orders by status: ${e.type} - ${e.message}',
      );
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
      print('❌ Error fetching orders by status: $e');
      rethrow;
    }
  }

  // Check authentication status
  Future<bool> isAuthenticated() async {
    try {
      final token = await StorageService.getToken();
      if (token == null || token.isEmpty) {
        return false;
      }
      // Let the AuthInterceptor handle token expiration and refresh
      // Just check if we have a token
      return true;
    } catch (e) {
      return false;
    }
  }

  // Cancel order
  Future<void> cancelOrder(String orderId) async {
    try {
      print('🔍 Cancelling order ID: $orderId');
      print('🔍 Cancelling at: /api/orders/user-orders/$orderId/cancel/');

      final response = await _dio.post(
        '/api/orders/user-orders/$orderId/cancel/',
      );

      print('📡 Cancel order response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Order cancelled successfully');
      } else {
        throw Exception('Failed to cancel order: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('❌ DioException cancelling order: ${e.type} - ${e.message}');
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
      print('❌ Error cancelling order: $e');
      rethrow;
    }
  }

  // Track order
  Future<Map<String, dynamic>> trackOrder(String orderId) async {
    try {
      print('🔍 Tracking order ID: $orderId');
      print('🔍 Tracking at: /api/orders/user-orders/$orderId/track/');

      final response = await _dio.get(
        '/api/orders/user-orders/$orderId/track/',
      );

      print('📡 Track order response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('✅ Order tracking data retrieved successfully');
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to get tracking data: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('❌ DioException tracking order: ${e.type} - ${e.message}');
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
      print('❌ Error tracking order: $e');
      rethrow;
    }
  }
}
