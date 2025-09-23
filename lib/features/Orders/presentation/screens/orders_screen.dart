import 'package:caracess/features/Orders/presentation/widgets/OrdersScreenWithOrderNumber.dart'
    show OrdersScreenWithOrderNumber;
import 'package:caracess/features/Orders/controller/order_controller.dart';
import 'package:caracess/features/Orders/data/model/order_model.dart';
import 'package:caracess/features/products/controller/product_list_controller.dart';
import 'package:caracess/features/products/presentation/screens/product_details_screen.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OrderItem extends StatelessWidget {
  final String orderId;
  final String title;
  final String paid;
  final String status;
  final String items;
  final String date;
  final String imageAsset;
  final VoidCallback onPressed;

  const OrderItem({
    super.key,
    required this.orderId,
    required this.title,
    required this.paid,
    required this.status,
    required this.items,
    required this.date,
    required this.imageAsset,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child:
                  imageAsset.isNotEmpty &&
                          Uri.tryParse(imageAsset)?.hasAbsolutePath == true
                      ? Image.network(
                        imageAsset,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.grey[200],
                            ),
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.grey[400],
                              size: 20,
                            ),
                          );
                        },
                      )
                      : Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[200],
                        ),
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          color: Colors.grey[400],
                          size: 20,
                        ),
                      ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order $orderId',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        paid,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'Status - $status',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        items,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'Date - $date',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.black54,
            ),
          ],
        ),
      ),
    );
  }
}

class OrderItemWithImage extends ConsumerWidget {
  final String orderId;
  final String title;
  final String paid;
  final String status;
  final String items;
  final String date;
  final Order order;
  final VoidCallback onPressed;

  const OrderItemWithImage({
    super.key,
    required this.orderId,
    required this.title,
    required this.paid,
    required this.status,
    required this.items,
    required this.date,
    required this.order,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image - try to get from order first, then from products
            FutureBuilder<String>(
              future: _getProductImage(ref),
              builder: (context, snapshot) {
                final imageUrl = snapshot.data ?? '';
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.black, width: 1),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child:
                        imageUrl.isNotEmpty &&
                                Uri.tryParse(imageUrl)?.hasAbsolutePath == true
                            ? Image.network(
                              imageUrl,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Colors.grey[200],
                                  ),
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey[400],
                                    size: 20,
                                  ),
                                );
                              },
                            )
                            : Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.grey[200],
                              ),
                              child: Icon(
                                Icons.shopping_bag_outlined,
                                color: Colors.grey[400],
                                size: 20,
                              ),
                            ),
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order $orderId',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        paid,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'Status - $status',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        items,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'Date - $date',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Future<String> _getProductImage(WidgetRef ref) async {
    // First try to get image from order item
    if (order.items.isNotEmpty) {
      final firstItem = order.items.first;
      if (firstItem.productImage != null &&
          firstItem.productImage!.isNotEmpty) {
        return firstItem.productImage!;
      }
    }

    // If not available in order, try to get from products
    try {
      final productsState = ref.read(productListControllerProvider);
      if (productsState.hasValue) {
        final products = productsState.value!;
        if (order.items.isNotEmpty) {
          final productId = order.items.first.product;
          final product = products.firstWhere(
            (p) => p.id == productId,
            orElse: () => products.first,
          );
          return product.image ?? '';
        }
      }
    } catch (e) {
      print('Error fetching product image: $e');
    }
    return '';
  }
}

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  String selectedStatus = 'Processing';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final orderController = ref.read(orderControllerProvider.notifier);
      // First sync auth state, then fetch orders
      orderController.syncAuthState();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderControllerProvider);
    final orderController = ref.read(orderControllerProvider.notifier);
    final productsState = ref.watch(productListControllerProvider);

    // Debug: Print all orders and their statuses
    print('🔍 All orders fetched: ${orderState.orders.length}');
    for (var order in orderState.orders) {
      print('📦 Order ID: ${order.id}, Status: "${order.status}"');
    }
    print('🔍 Current filter: "$selectedStatus"');

    final filteredOrders =
        orderState.orders.where((order) {
          final orderStatus = order.status.toLowerCase().trim();
          final filterStatus = selectedStatus.toLowerCase().trim();

          print(
            '🔍 Checking order ${order.id}: status="$orderStatus" vs filter="$filterStatus"',
          );

          switch (filterStatus) {
            case 'processing':
              final matches =
                  orderStatus == 'processing' ||
                  orderStatus == 'pending' ||
                  orderStatus == 'paid';
              print('🔍 Processing filter: $matches');
              return matches;
            case 'shipped':
              final matches =
                  orderStatus == 'shipped' || orderStatus == 'shipping';
              print('🔍 Shipped filter: $matches');
              return matches;
            case 'delivered':
              final matches =
                  orderStatus == 'delivered' || orderStatus == 'completed';
              print('🔍 Delivered filter: $matches');
              return matches;
            case 'returned':
              final matches =
                  orderStatus == 'returned' || orderStatus == 'refunded';
              print('🔍 Returned filter: $matches');
              return matches;
            case 'cancelled':
              final matches =
                  orderStatus == 'cancelled' || orderStatus == 'canceled';
              print('🔍 Cancelled filter: $matches');
              return matches;
            default:
              final matches = orderStatus == filterStatus;
              print('🔍 Default filter: $matches');
              return matches;
          }
        }).toList();

    print('🔍 Filtered orders count: ${filteredOrders.length}');

    return Container(
      color: const Color(0xFFF3F3F7),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  const Spacer(),
                  const Text(
                    'Orders',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),

            // Authentication Error
            if (!orderState.isAuthenticated && orderState.error != null)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.red[700], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        orderState.error!,
                        style: TextStyle(color: Colors.red[700], fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),

            // Buy Again Section
            if (orderState.isAuthenticated) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Buy Again',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            // Navigate to products section
                            context.go('/products');
                          },
                          child: const Text(
                            'See More',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 120,
                      child: _buildBuyAgainProducts(productsState),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Status Chips
            if (orderState.isAuthenticated) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildStatusChip(
                      'Processing',
                      selectedStatus == 'Processing',
                    ),
                    _buildStatusChip('Shipped', selectedStatus == 'Shipped'),
                    _buildStatusChip(
                      'Delivered',
                      selectedStatus == 'Delivered',
                    ),
                    _buildStatusChip('Returned', selectedStatus == 'Returned'),
                    _buildStatusChip(
                      'Cancelled',
                      selectedStatus == 'Cancelled',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Main Content
            Expanded(
              child: _buildMainContent(
                orderState,
                orderController,
                filteredOrders,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(
    OrderState orderState,
    OrderController orderController,
    List<Order> filteredOrders,
  ) {
    if (orderState.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (orderState.error != null && orderState.isAuthenticated) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                orderState.error!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => orderController.refreshOrders(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (!orderState.isAuthenticated) {
      return Column(
        children: [
          const SizedBox(height: 50),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Image(
                    image: AssetImage('assets/images/orderplaced.png'),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Please login to view orders',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w400,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 190,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () => context.go('/login'),
                      child: const Text(
                        'Login',
                        style: TextStyle(fontSize: 16, color: AppColors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (orderState.orders.isEmpty) {
      return Center(
        child: Column(
          children: [
            const SizedBox(height: 50),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Image(
                    image: AssetImage('assets/images/orderplaced.png'),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'No Orders yet',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w400,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: 190,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () => context.go('/home'),
                      child: const Text(
                        'Explore Categories',
                        style: TextStyle(fontSize: 16, color: AppColors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (filteredOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No $selectedStatus orders',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => orderController.refreshOrders(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filteredOrders.length,
        itemBuilder: (context, index) {
          final order = filteredOrders[index];
          return OrderItemWithImage(
            orderId: '#${order.id}',
            title: _getOrderTitle(order),
            paid: _getOrderTotal(order),
            status: order.status,
            items: _getOrderItemsCount(order),
            date: _formatDate(order.createdAt),
            order: order,
            onPressed: () {
              orderController.selectOrder(order);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const OrdersScreenWithOrderNumber(),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(String status, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedStatus = status;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey[300]!,
          ),
        ),
        child: Text(
          status,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildBuyAgainProducts(AsyncValue<List<Product>> productsState) {
    return productsState.when(
      data: (products) {
        if (products.isEmpty) {
          return const Center(
            child: Text(
              'No products available',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        // Take first 5 products for Buy Again section
        final buyAgainProducts = products.take(5).toList();

        return ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: buyAgainProducts.length,
          itemBuilder: (context, index) {
            final product = buyAgainProducts[index];
            return _buildBuyAgainProductCard(
              product,
              product.name,
              '₹${product.price.toStringAsFixed(1)}',
              product.image ?? '',
            );
          },
        );
      },
      loading:
          () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
      error:
          (error, stack) => Center(
            child: Text(
              'Failed to load products',
              style: TextStyle(color: Colors.red[600]),
            ),
          ),
    );
  }

  Widget _buildBuyAgainProductCard(
    Product product,
    String name,
    String price,
    String imageUrl,
  ) {
    return GestureDetector(
      onTap: () {
        // Navigate to product details page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(product: product),
          ),
        );
      },
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black, width: 1),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              child: Container(
                height: 60,
                width: double.infinity,
                child:
                    imageUrl.isNotEmpty
                        ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: Icon(
                                Icons.image,
                                color: Colors.grey[600],
                                size: 24,
                              ),
                            );
                          },
                        )
                        : Container(
                          color: Colors.grey[300],
                          child: Icon(
                            Icons.image,
                            color: Colors.grey[600],
                            size: 24,
                          ),
                        ),
              ),
            ),
            // Product Info
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    price,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getOrderTitle(Order order) {
    if (order.items.isEmpty) {
      return 'Empty Order';
    }

    // Try to get product names from order items
    final firstItem = order.items.first;
    if (firstItem.productName != null && firstItem.productName!.isNotEmpty) {
      if (order.items.length == 1) {
        return firstItem.productName!;
      } else {
        return '${firstItem.productName!} + ${order.items.length - 1} more items';
      }
    }

    // Use the product name from the enhanced OrderItem model
    final firstProductName =
        (firstItem.productName?.isNotEmpty == true)
            ? firstItem.productName!
            : 'Product #${firstItem.product}';

    if (order.items.length == 1) {
      return firstProductName;
    } else {
      return '$firstProductName + ${order.items.length - 1} more items';
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  String _getOrderTotal(Order order) {
    return 'Paid - ${order.formattedTotalPrice}';
  }

  String _getOrderItemsCount(Order order) {
    return 'Items - ${order.totalItems}';
  }
}
