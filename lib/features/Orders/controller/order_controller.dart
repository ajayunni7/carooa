// order_controller.dart

import 'package:caracess/features/Orders/data/model/order_model.dart';
import 'package:caracess/features/Orders/data/service/order_service.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Order states
class OrderState {
  final List<Order> orders;
  final bool isLoading;
  final String? error;
  final Order? selectedOrder;
  final bool isAuthenticated;

  const OrderState({
    this.orders = const [],
    this.isLoading = false,
    this.error,
    this.selectedOrder,
    this.isAuthenticated = false,
  });

  OrderState copyWith({
    List<Order>? orders,
    bool? isLoading,
    String? error,
    Order? selectedOrder,
    bool? isAuthenticated,
  }) {
    return OrderState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedOrder: selectedOrder ?? this.selectedOrder,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

// Order Controller
class OrderController extends StateNotifier<OrderState> {
  final OrderService _orderService;
  final Ref _ref;

  OrderController(this._orderService, this._ref) : super(const OrderState()) {
    // Listen to auth state changes
    _ref.listen(authProvider, (previous, next) {
      print('🔄 OrderController: Auth state changed');
      print('  - Previous: ${previous?.isAuthenticated}');
      print('  - Next: ${next.isAuthenticated}');
      print('  - Current state: ${state.isAuthenticated}');

      if (next.isAuthenticated != state.isAuthenticated) {
        print(
          '✅ OrderController: Updating authentication state to ${next.isAuthenticated}',
        );
        state = state.copyWith(isAuthenticated: next.isAuthenticated);

        if (next.isAuthenticated) {
          // User just logged in, fetch orders
          print('🔄 OrderController: User authenticated, fetching orders...');
          fetchUserOrders();
        } else {
          // User logged out, clear orders
          print('🚪 OrderController: User logged out, clearing orders');
          state = state.copyWith(
            orders: [],
            error: 'Please login to view your orders',
          );
        }
      } else {
        print('ℹ️ OrderController: Auth state unchanged, no action needed');
      }
    });
  }

  // Get current authentication status from main auth provider
  bool get _isAuthenticated {
    final authState = _ref.read(authProvider);
    final isAuth = authState.isAuthenticated;

    // Update internal state if it's different
    if (isAuth != state.isAuthenticated) {
      print(
        '🔄 OrderController: Syncing auth state - updating from ${state.isAuthenticated} to $isAuth',
      );
      state = state.copyWith(isAuthenticated: isAuth);
    }

    return isAuth;
  }

  // Fetch user orders (only if authenticated)
  Future<void> fetchUserOrders() async {
    print('🔄 OrderController.fetchUserOrders called');
    print('  - _isAuthenticated: $_isAuthenticated');
    print('  - state.isAuthenticated: ${state.isAuthenticated}');

    if (!_isAuthenticated) {
      print('❌ OrderController: User not authenticated, setting error state');
      state = state.copyWith(
        isAuthenticated: false,
        error: 'Please login to view your orders',
        orders: [],
      );
      return;
    }

    print('✅ OrderController: User authenticated, fetching orders...');
    state = state.copyWith(isLoading: true, error: null);

    try {
      final orders = await _orderService.getUserOrders();
      state = state.copyWith(orders: orders, isLoading: false);
      print('✅ OrderController: Fetched ${orders.length} orders successfully');
    } catch (e) {
      print('❌ OrderController: Error fetching orders: $e');

      // Handle authentication errors
      if (e.toString().contains('Authentication failed') ||
          e.toString().contains('Token is expired') ||
          e.toString().contains('No authentication token found')) {
        print(
          '❌ OrderController: Authentication error detected, setting error state',
        );
        state = state.copyWith(
          isLoading: false,
          error: 'Please login to view your orders',
          isAuthenticated: false,
          orders: [],
        );
      } else {
        state = state.copyWith(isLoading: false, error: e.toString());
      }
    }
  }

  // Fetch order by ID (only if authenticated)
  Future<void> fetchOrderById(String orderId) async {
    if (!_isAuthenticated) {
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final order = await _orderService.getOrderById(int.parse(orderId));
      state = state.copyWith(selectedOrder: order, isLoading: false);
      print('✅ Fetched order #$orderId successfully');
    } catch (e) {
      print('❌ Error fetching order #$orderId: $e');

      if (e.toString().contains('Authentication failed') ||
          e.toString().contains('Token is expired')) {
        state = state.copyWith(
          isLoading: false,
          error: 'Please login to view order details',
          isAuthenticated: false,
        );
      } else {
        state = state.copyWith(isLoading: false, error: e.toString());
      }
    }
  }

  // Create new order (only if authenticated)
  Future<Order?> createOrder(Map<String, dynamic> orderData) async {
    if (!_isAuthenticated) {
      state = state.copyWith(error: 'Please login to place an order');
      return null;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      // For now, just refresh orders after creation
      // The actual order creation should be handled by the checkout process
      await fetchUserOrders();

      print('✅ Orders refreshed after creation');
      return null; // Order creation is handled elsewhere
    } catch (e) {
      print('❌ Error refreshing orders after creation: $e');

      if (e.toString().contains('Authentication failed') ||
          e.toString().contains('Token is expired')) {
        state = state.copyWith(
          isLoading: false,
          error: 'Please login to place an order',
          isAuthenticated: false,
        );
      } else {
        state = state.copyWith(isLoading: false, error: e.toString());
      }
      return null;
    }
  }

  // Select order
  void selectOrder(Order order) {
    state = state.copyWith(selectedOrder: order);
  }

  // Clear selected order
  void clearSelectedOrder() {
    state = state.copyWith(selectedOrder: null);
  }

  // Update order status (only if authenticated)
  Future<void> updateOrderStatus(int orderId, String status) async {
    if (!_isAuthenticated) {
      return;
    }

    try {
      // For now, just refresh orders to get updated status
      await fetchUserOrders();

      print('✅ Orders refreshed after status update');
    } catch (e) {
      print('❌ Error refreshing orders after status update: $e');

      if (e.toString().contains('Authentication failed') ||
          e.toString().contains('Token is expired')) {
        state = state.copyWith(
          error: 'Please login to update order status',
          isAuthenticated: false,
        );
      } else {
        state = state.copyWith(error: e.toString());
      }
    }
  }

  // Cancel order (only if authenticated)
  Future<void> cancelOrder(int orderId) async {
    if (!_isAuthenticated) {
      state = state.copyWith(error: 'Please login to cancel orders');
      return;
    }

    try {
      print('🚫 OrderController: Cancelling order $orderId');

      // Call the order service to cancel the order
      final cancelledOrder = await _orderService.cancelOrder(orderId);

      // Update the order in the local list
      final updatedOrders =
          state.orders.map<Order>((order) {
            return order.id == orderId ? cancelledOrder : order;
          }).toList();

      state = state.copyWith(orders: updatedOrders);

      // Update selected order if it's the same
      if (state.selectedOrder?.id == orderId) {
        state = state.copyWith(selectedOrder: cancelledOrder);
      }

      print('✅ OrderController: Order $orderId cancelled successfully');
    } catch (e) {
      print('❌ OrderController: Error cancelling order $orderId: $e');

      if (e.toString().contains('Authentication failed') ||
          e.toString().contains('Token is expired')) {
        state = state.copyWith(
          error: 'Please login to cancel orders',
          isAuthenticated: false,
        );
      } else {
        state = state.copyWith(error: e.toString());
      }
      rethrow;
    }
  }

  // Get orders by status (only if authenticated)
  Future<void> fetchOrdersByStatus(String status) async {
    if (!_isAuthenticated) {
      return;
    }

    // For now, just fetch all orders and filter locally
    await fetchUserOrders();
    print('✅ Fetched orders and will filter by status: $status locally');
  }

  // Refresh orders
  Future<void> refreshOrders() async {
    print('🔄 Refreshing orders...');
    await fetchUserOrders();
    print('✅ Orders refresh completed. Total orders: ${state.orders.length}');
    for (var order in state.orders) {
      print(
        '📦 Refreshed order: ID=${order.id}, Status="${order.status}", Created=${order.createdAt}',
      );
    }
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }

  // Re-authenticate (call this after user logs in)
  Future<void> reAuthenticate() async {
    if (_isAuthenticated) {
      await fetchUserOrders(); // Automatically fetch orders after successful auth
    }
  }

  // Sync authentication state with main auth provider
  void syncAuthState() {
    final authState = _ref.read(authProvider);
    if (authState.isAuthenticated != state.isAuthenticated) {
      print(
        '🔄 OrderController: Manually syncing auth state from ${state.isAuthenticated} to ${authState.isAuthenticated}',
      );
      state = state.copyWith(isAuthenticated: authState.isAuthenticated);

      if (authState.isAuthenticated) {
        fetchUserOrders();
      }
    }
  }

  // Sign out (call this when user logs out)
  void signOut() {
    state = const OrderState(
      isAuthenticated: false,
      orders: [],
      error: 'Please login to view your orders',
    );
  }

  // Filter orders by status locally
  List<Order> getOrdersByStatusLocally(String status) {
    return state.orders
        .where((order) => order.status.toLowerCase() == status.toLowerCase())
        .toList();
  }

  // Get orders sorted by date (newest first)
  List<Order> getOrdersSortedByDate() {
    final sortedOrders = List<Order>.from(state.orders);
    sortedOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sortedOrders;
  }

  // Get recent orders (last 30 days)
  List<Order> getRecentOrders() {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return state.orders
        .where((order) => order.createdAt.isAfter(thirtyDaysAgo))
        .toList();
  }
}

// Providers - Use the shared Dio instance with AuthInterceptor
final orderServiceProvider = Provider<OrderService>((ref) {
  final apiService = ref.read(apiServiceProvider);
  return OrderService(apiService.dio);
});

final orderControllerProvider =
    StateNotifierProvider<OrderController, OrderState>((ref) {
      final orderService = ref.read(orderServiceProvider);
      return OrderController(orderService, ref);
    });

// Computed providers for convenience
final ordersProvider = Provider<List<Order>>((ref) {
  return ref.watch(orderControllerProvider).orders;
});

final isLoadingOrdersProvider = Provider<bool>((ref) {
  return ref.watch(orderControllerProvider).isLoading;
});

final orderErrorProvider = Provider<String?>((ref) {
  return ref.watch(orderControllerProvider).error;
});

final selectedOrderProvider = Provider<Order?>((ref) {
  return ref.watch(orderControllerProvider).selectedOrder;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(orderControllerProvider).isAuthenticated;
});

// Provider for filtered orders by status
final ordersByStatusProvider = Provider.family<List<Order>, String>((
  ref,
  status,
) {
  final controller = ref.read(orderControllerProvider.notifier);
  return controller.getOrdersByStatusLocally(status);
});

// Provider for sorted orders
final sortedOrdersProvider = Provider<List<Order>>((ref) {
  final controller = ref.read(orderControllerProvider.notifier);
  return controller.getOrdersSortedByDate();
});

// Provider for recent orders
final recentOrdersProvider = Provider<List<Order>>((ref) {
  final controller = ref.read(orderControllerProvider.notifier);
  return controller.getRecentOrders();
});
