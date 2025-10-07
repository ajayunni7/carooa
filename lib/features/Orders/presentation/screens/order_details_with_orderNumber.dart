import 'package:caracess/features/Orders/controller/order_controller.dart';
import 'package:caracess/features/Orders/presentation/widgets/TimelineItemWithLine.dart';
import 'package:caracess/features/Orders/presentation/widgets/OrderItemsCard.dart';
import 'package:caracess/features/Orders/data/model/order_model.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

Widget buildTimelineWithConnectedLine({
  required bool isOrderPlaced,
  required bool isOrderConfirmed,
  required bool isShipped,
  required bool isDelivered,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      children: [
        // Timeline items with connecting line
        Stack(
          children: [
            // Vertical connecting line
            Positioned(
              left: 15,
              top: 10,
              bottom: 10,
              child: Container(
                width: 2,
                color: const Color(0xFF6366F1), // Purple color
              ),
            ),

            // Timeline items
            Column(
              children: [
                buildTimelineItemWithLine(
                  'Delivered',
                  isDelivered ? '22 May' : '',
                  isDelivered,
                ),
                const SizedBox(height: 40),
                buildTimelineItemWithLine(
                  'Shipped',
                  isShipped ? '22 May' : '',
                  isShipped,
                ),
                const SizedBox(height: 40),
                buildTimelineItemWithLine(
                  'Order Confirmed',
                  isOrderConfirmed ? '21 May' : '',
                  isOrderConfirmed,
                ),
                const SizedBox(height: 40),
                buildTimelineItemWithLine(
                  'Order Placed',
                  isOrderPlaced ? '21 May' : '',
                  isOrderPlaced,
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}

Widget buildCancelOrderButton({
  required VoidCallback onCancel,
  required bool isLoading,
}) {
  return Container(
    width: double.infinity,
    height: 56,
    margin: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      border: Border.all(color: Colors.red.shade300, width: 1),
      borderRadius: BorderRadius.circular(28),
      color: Colors.red.shade50,
    ),
    child: TextButton(
      onPressed: isLoading ? null : onCancel,
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      child:
          isLoading
              ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                ),
              )
              : Text(
                'Cancel Order',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.red.shade600,
                ),
              ),
    ),
  );
}

class OrderDetailsScreen extends ConsumerStatefulWidget {
  final String orderId;

  const OrderDetailsScreen({Key? key, required this.orderId}) : super(key: key);

  @override
  ConsumerState<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends ConsumerState<OrderDetailsScreen> {
  Order? order;
  bool isLoading = true;
  bool isCancelling = false;
  String? error;
  Map<String, dynamic>? addressDetails;

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    try {
      setState(() {
        isLoading = true;
        error = null;
      });

      final orderService = ref.read(orderServiceProvider);
      final orderData = await orderService.getOrderById(
        int.parse(widget.orderId),
      );

      // Fetch address details if shipping address ID exists
      Map<String, dynamic>? addressData;
      if (orderData.shippingAddress != 0) {
        try {
          addressData = await orderService.getAddressById(
            orderData.shippingAddress,
          );
        } catch (e) {
          print('❌ Error fetching address details: $e');
          // Continue without address details
        }
      }

      setState(() {
        order = orderData;
        addressDetails = addressData;
        isLoading = false;
      });

      // Debug print to verify payment method is loaded
      print('🔍 Order loaded - Payment Method: ${orderData.paymentMethod}');
      print('🔍 Order loaded - Total Price: ${orderData.totalPrice}');
      print('🔍 Order loaded - Tax: ${orderData.tax}');
      print('🔍 Order loaded - Shipping Cost: ${orderData.shippingCost}');
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _cancelOrder() async {
    if (order == null) return;

    // Show confirmation dialog
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Cancel Order',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              height: 1.8,
            ),
          ),
          content: const Text(
            'Are you sure you want to cancel this order? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Yes, Cancel'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      setState(() {
        isCancelling = true;
      });

      final orderController = ref.read(orderControllerProvider.notifier);
      await orderController.cancelOrder(int.parse(widget.orderId));

      // Refresh order details after cancellation
      await _loadOrderDetails();

      // Also refresh the orders list to ensure consistency
      await orderController.refreshOrders();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Order cancelled successfully',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: AppColors.primary,
          ),
        );

        // Navigate back to orders screen with Cancelled filter selected
        print('🔄 Navigating to orders screen with cancelled filter');

        // Navigate to orders screen with cancelled filter parameter
        context.go('/orders?filter=cancelled');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to cancel order: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isCancelling = false;
        });
      }
    }
  }

  Future<void> _trackOrder() async {
    if (order == null) return;

    try {
      // For now, just show a message that tracking is not available
      final trackingData = 'Order tracking feature coming soon!';

      if (mounted) {
        // Show tracking information in a dialog or navigate to tracking screen
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text(
                  'Order Tracking',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1.8,
                  ),
                ),
                content: Text('Tracking data: ${trackingData.toString()}'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to get tracking info: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    print(
      '🏗️ OrderDetailsScreen build() called for order ID: ${widget.orderId}',
    );
    print('🏗️ Order is null: ${order == null}');
    if (order != null) {
      print('🏗️ Order has ${order!.items.length} items');
    }
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text('Order #${widget.orderId}'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (order != null && order!.status != 'cancelled')
            IconButton(
              icon: const Icon(Icons.local_shipping),
              onPressed: _trackOrder,
              tooltip: 'Track Order',
            ),
        ],
      ),
      body:
          isLoading
              ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              )
              : error != null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading order details',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadOrderDetails,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
              : order == null
              ? const Center(child: Text('Order not found'))
              : RefreshIndicator(
                onRefresh: _loadOrderDetails,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),

                      // Order Status Timeline
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: buildTimelineWithConnectedLine(
                          isOrderPlaced: true,
                          isOrderConfirmed: order!.status != 'pending',
                          isShipped: [
                            'shipped',
                            'delivered',
                          ].contains(order!.status),
                          isDelivered: order!.status == 'delivered',
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Cancel Order Button (only show for cancellable orders)
                      if ([
                        'pending',
                        'confirmed',
                        'processing',
                        'paid',
                      ].contains(order!.status.toLowerCase()))
                        buildCancelOrderButton(
                          onCancel: _cancelOrder,
                          isLoading: isCancelling,
                        ),

                      if ([
                        'pending',
                        'confirmed',
                        'processing',
                        'paid',
                      ].contains(order!.status.toLowerCase()))
                        const SizedBox(height: 24),

                      // Order Items Section
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Order Items',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Display order items using OrderItemsCard
                            FutureBuilder<List<OrderProductUI>>(
                              future: _fetchOrderItemsWithDetails(),
                              builder: (context, snapshot) {
                                print(
                                  '🛍️ FutureBuilder state: ${snapshot.connectionState}',
                                );
                                print(
                                  '🛍️ FutureBuilder hasData: ${snapshot.hasData}',
                                );
                                print(
                                  '🛍️ FutureBuilder hasError: ${snapshot.hasError}',
                                );
                                if (snapshot.hasError) {
                                  print(
                                    '🛍️ FutureBuilder error: ${snapshot.error}',
                                  );
                                }

                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  print('🛍️ Showing loading indicator');
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }

                                if (snapshot.hasError) {
                                  print('🛍️ Showing error: ${snapshot.error}');
                                  return Center(
                                    child: Text(
                                      'Error loading products: ${snapshot.error}',
                                    ),
                                  );
                                }

                                final orderProducts = snapshot.data ?? [];
                                print(
                                  '🛍️ OrderProducts count: ${orderProducts.length}',
                                );

                                return OrderItemsCard(
                                  orderItems: orderProducts,
                                  onViewAll: () {
                                    // Navigate to order items screen
                                    print(
                                      'View All button pressed for order ID: ${order!.id}',
                                    );
                                    context.push('/order-items/${order!.id}');
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Payment Details Section
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Payment Details',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildSummaryRow(
                              'Payment Method',
                              _formatPaymentMethod(order!.paymentMethod),
                            ),
                            _buildSummaryRow(
                              'Total Amount',
                              '\$${order!.totalPrice.toStringAsFixed(2)}',
                            ),
                            _buildSummaryRow(
                              'Tax',
                              '\$${order!.tax.toStringAsFixed(2)}',
                            ),
                            _buildSummaryRow(
                              'Shipping Cost',
                              '\$${order!.shippingCost.toStringAsFixed(2)}',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Order Summary
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Order Summary',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildSummaryRow('Order ID', order!.id.toString()),
                            _buildSummaryRow(
                              'Status',
                              order!.status.toUpperCase(),
                            ),
                            _buildSummaryRow(
                              'Total Items',
                              order!.items.length.toString(),
                            ),
                            _buildSummaryRow(
                              'Order Date',
                              _formatOrderDate(order!.createdAt),
                            ),
                            if (order!.shippingAddress != 0)
                              _buildSummaryRow(
                                'Shipping Address',
                                _formatAddress(addressDetails),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  String _formatAddress(Map<String, dynamic>? addressData) {
    if (addressData == null) {
      return 'Address not available';
    }

    try {
      final line1 = addressData['line1'] ?? '';
      final line2 = addressData['line2'] ?? '';
      final city = addressData['city'] ?? '';
      final state = addressData['state'] ?? '';
      final postalCode = addressData['postal_code'] ?? '';
      final country = addressData['country'] ?? '';

      // Format the address nicely
      final addressParts = <String>[];

      if (line1.isNotEmpty) addressParts.add(line1);
      if (line2.isNotEmpty) addressParts.add(line2);
      if (city.isNotEmpty) addressParts.add(city);
      if (state.isNotEmpty) addressParts.add(state);
      if (postalCode.isNotEmpty) addressParts.add(postalCode);
      if (country.isNotEmpty) addressParts.add(country);

      return addressParts.join(', ');
    } catch (e) {
      print('❌ Error formatting address: $e');
      return 'Address format error';
    }
  }

  String _formatPaymentMethod(String paymentMethod) {
    switch (paymentMethod.toLowerCase()) {
      case 'razorpay':
        return 'Razorpay';
      case 'stripe':
        return 'Cash on Delivery';
      case 'paypal':
        return 'PayPal';
      case 'cod':
        return 'Cash on Delivery';
      case 'card':
        return 'Credit/Debit Card';
      case 'upi':
        return 'UPI';
      case 'netbanking':
        return 'Net Banking';
      default:
        return paymentMethod.toUpperCase();
    }
  }

  String _formatOrderDate(DateTime date) {
    final months = [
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

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<List<OrderProductUI>> _fetchOrderItemsWithDetails() async {
    print('🛍️ _fetchOrderItemsWithDetails called');
    if (order == null) {
      print('❌ Order is null, returning empty list');
      return [];
    }

    print('🛍️ Order has ${order!.items.length} items');
    final orderService = ref.read(orderServiceProvider);
    final List<OrderProductUI> orderProducts = [];

    for (final item in order!.items) {
      print(
        '🛍️ Processing item: product ID ${item.product}, quantity ${item.quantity}',
      );
      print(
        '🛍️ Item data - Name: ${item.productName}, Price: ${item.productPrice}, Image: ${item.productImage}',
      );

      // Since OrderItem doesn't contain product details, fetch from API
      String productName = 'Product #${item.product}';
      String productImage = '';
      double productPrice = 0.0;
      double productRating = 0.0;

      try {
        print(
          '🛍️ Fetching product details from API for product ID: ${item.product}',
        );
        final productDetails = await orderService.getProductById(item.product);

        if (productDetails != null) {
          productName = productDetails['name'] ?? 'Product #${item.product}';
          productImage = productDetails['image'] ?? '';

          // Handle price conversion - API returns String, need to parse it
          final priceValue = productDetails['price'];
          if (priceValue is String) {
            productPrice = double.tryParse(priceValue) ?? 0.0;
          } else if (priceValue is num) {
            productPrice = priceValue.toDouble();
          } else {
            productPrice = 0.0;
          }

          // Handle rating conversion
          final ratingValue = productDetails['rating'];
          if (ratingValue is String) {
            productRating = double.tryParse(ratingValue) ?? 0.0;
          } else if (ratingValue is num) {
            productRating = ratingValue.toDouble();
          } else {
            productRating = 0.0;
          }

          print(
            '✅ Product data from API: $productName, ₹$productPrice, Image: $productImage',
          );
        } else {
          print('❌ No product details found for product ID: ${item.product}');
          // Use fallback data - at least show the product ID
          productName = 'Product #${item.product} (Not Found)';
        }
      } catch (e) {
        print('❌ Error fetching product ${item.product}: $e');
        // Use fallback data - at least show the product ID
        productName = 'Product #${item.product} (Error)';
      }

      orderProducts.add(
        OrderProductUI(
          name: productName,
          imageUrl: productImage,
          price: productPrice,
          quantity: item.quantity,
          rating: productRating,
          productId: item.product, // Add product ID for API calls
        ),
      );
    }

    print('🛍️ Returning ${orderProducts.length} order products');
    return orderProducts;
  }
}
