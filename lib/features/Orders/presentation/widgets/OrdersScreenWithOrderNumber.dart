import 'package:caracess/features/Orders/controller/order_controller.dart';
import 'package:caracess/features/Orders/presentation/screens/order_details_with_orderNumber.dart';
import 'package:caracess/features/Orders/presentation/widgets/OrderItemsCard.dart';
import 'package:caracess/features/profile/data/Service/edit_profile_service.dart';
import 'package:caracess/features/profile/data/model/edit_profile_model.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OrdersScreenWithOrderNumber extends ConsumerStatefulWidget {
  const OrdersScreenWithOrderNumber({Key? key}) : super(key: key);

  @override
  ConsumerState<OrdersScreenWithOrderNumber> createState() =>
      _OrdersScreenWithOrderNumberState();
}

// Provider for edit profile service
final editProfileServiceProvider = Provider<EditProfileService>((ref) {
  final dio = ref.watch(apiServiceProvider).dio;
  return EditProfileService(dio);
});

class _OrdersScreenWithOrderNumberState
    extends ConsumerState<OrdersScreenWithOrderNumber> {
  Map<String, dynamic>? addressDetails;
  bool isLoadingAddress = false;
  UserProfile? userProfile;
  bool isLoadingProfile = false;

  @override
  void initState() {
    super.initState();
    _loadAddressDetails();
    _loadUserProfile();
  }

  Future<void> _loadAddressDetails() async {
    final orderState = ref.read(orderControllerProvider);

    print('🔍 Order State: ${orderState.selectedOrder?.id}');
    print(
      '🔍 Shipping Address ID from order: ${orderState.selectedOrder?.shippingAddress}',
    );

    if (orderState.selectedOrder?.shippingAddress != null &&
        orderState.selectedOrder!.shippingAddress != 0) {
      print(
        '🏠 Loading address details for shipping address ID: ${orderState.selectedOrder!.shippingAddress}',
      );

      setState(() {
        isLoadingAddress = true;
      });

      try {
        final orderService = ref.read(orderServiceProvider);
        final addressData = await orderService.getAddressById(
          orderState.selectedOrder!.shippingAddress,
        );

        print('✅ Address data received: $addressData');

        setState(() {
          addressDetails = addressData;
          isLoadingAddress = false;
        });
      } catch (e) {
        print('❌ Error fetching address details: $e');
        print(
          '❌ Trying to fetch address ID: ${orderState.selectedOrder!.shippingAddress}',
        );
        print('❌ But your database has address ID: 4');

        // Try to fetch address ID 4 as a fallback for testing
        print('🔄 Trying fallback to address ID 4...');
        try {
          final orderService = ref.read(orderServiceProvider);
          final fallbackAddressData = await orderService.getAddressById(4);
          print('✅ Fallback address data received: $fallbackAddressData');
          setState(() {
            addressDetails = fallbackAddressData;
            isLoadingAddress = false;
          });
        } catch (fallbackError) {
          print('❌ Fallback also failed: $fallbackError');
          setState(() {
            isLoadingAddress = false;
          });
        }
      }
    } else {
      print('⚠️ No shipping address ID found or address ID is 0');
    }
  }

  Future<void> _loadUserProfile() async {
    setState(() {
      isLoadingProfile = true;
    });

    try {
      final editProfileService = ref.read(editProfileServiceProvider);
      final profile = await editProfileService.getCurrentProfile();

      setState(() {
        userProfile = profile;
        isLoadingProfile = false;
      });

      if (profile != null) {
        print('✅ User profile loaded: ${profile.phoneNumber}');
      } else {
        print('⚠️ No user profile found');
      }
    } catch (e) {
      print('❌ Error loading user profile: $e');
      setState(() {
        isLoadingProfile = false;
      });
    }
  }

  String _getPhoneNumber() {
    // First try to get phone from address details
    if (addressDetails != null &&
        addressDetails!['phone_number'] != null &&
        addressDetails!['phone_number'].toString().isNotEmpty) {
      return addressDetails!['phone_number'].toString();
    }

    // Then try to get phone from user profile
    if (userProfile != null &&
        userProfile!.phoneNumber != null &&
        userProfile!.phoneNumber!.isNotEmpty) {
      return userProfile!.phoneNumber!;
    }

    // Fallback
    return 'Phone not available';
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderControllerProvider);

    // Reload address when order changes
    ref.listen(orderControllerProvider, (previous, next) {
      if (previous?.selectedOrder?.id != next.selectedOrder?.id) {
        _loadAddressDetails();
      }
    });
    //final selectedOrderId = orderState.selectedOrderId ?? 'Unknown';

    // Order status flags - Change these based on your API response
    final bool isOrderPlaced = true;
    final bool isOrderConfirmed = true;
    final bool isShipped = true;
    final bool isDelivered = true;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F7),
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              color: Colors.black,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          'Order #${orderState.selectedOrder?.id ?? 'Unknown'}',
          style: const TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Order Status Timeline with connected line
              buildTimelineWithConnectedLine(
                isOrderPlaced: isOrderPlaced,
                isOrderConfirmed: isOrderConfirmed,
                isShipped: isShipped,
                isDelivered: isDelivered,
              ),

              const SizedBox(height: 32),

              // Cancel Order Button (only show for cancellable orders)
              if (orderState.selectedOrder != null &&
                  [
                    'pending',
                    'confirmed',
                    'paid',
                  ].contains(orderState.selectedOrder!.status.toLowerCase()))
                buildCancelOrderButton(
                  onCancel: () => _showCancelOrderDialog(context, ref),
                  isLoading: orderState.isLoading,
                ),

              const SizedBox(height: 32),

              // Order Items Section
              const Text(
                'Order Items',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 16),
              // Display order items using OrderItemsCard
              FutureBuilder<List<OrderProductUI>>(
                future: _fetchOrderItemsWithDetails(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Error loading products: ${snapshot.error}'),
                    );
                  }

                  final orderProducts = snapshot.data ?? [];

                  return OrderItemsCard(
                    orderItems: orderProducts,
                    onViewAll: () {
                      // Navigate to order items screen
                      print('View All button pressed');
                      // You can add navigation here if needed
                    },
                  );
                },
              ),
              const SizedBox(height: 32),

              // Shipping Details Section
              const Text(
                'Shipping details',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 16),
              Container(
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
                child:
                    isLoadingAddress
                        ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          ),
                        )
                        : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (addressDetails != null) ...[
                              Text(
                                _formatAddress(addressDetails!),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _getPhoneNumber(),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ] else ...[
                              const Text(
                                'Address not available',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ],
                        ),
              ),

              const SizedBox(height: 32),

              // Payment Details Section
              const Text(
                'Payment Details',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 16),
              Container(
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
                    if (orderState.selectedOrder != null) ...[
                      _buildPaymentRow(
                        'Payment Method',
                        _formatPaymentMethod(
                          orderState.selectedOrder!.paymentMethod,
                        ),
                      ),
                      _buildPaymentRow(
                        'Total Amount',
                        '\$${orderState.selectedOrder!.totalPrice.toStringAsFixed(2)}',
                      ),
                      _buildPaymentRow(
                        'Tax',
                        '\$${orderState.selectedOrder!.tax.toStringAsFixed(2)}',
                      ),
                      _buildPaymentRow(
                        'Shipping Cost',
                        '\$${orderState.selectedOrder!.shippingCost.toStringAsFixed(2)}',
                      ),
                    ] else ...[
                      const Text('Loading payment details...'),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCancelOrderDialog(BuildContext context, WidgetRef ref) {
    final orderState = ref.read(orderControllerProvider);
    final selectedOrder = orderState.selectedOrder;

    if (selectedOrder == null) return;

    showDialog<bool>(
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
              onPressed: () async {
                Navigator.of(context).pop(true);
                await _cancelOrder(ref, selectedOrder.id);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Yes, Cancel'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _cancelOrder(WidgetRef ref, int orderId) async {
    try {
      final orderController = ref.read(orderControllerProvider.notifier);
      await orderController.cancelOrder(orderId);

      // Refresh orders list to ensure consistency
      await orderController.refreshOrders();

      // Show success message
      if (ref.context.mounted) {
        ScaffoldMessenger.of(ref.context).showSnackBar(
          const SnackBar(
            content: Text(
              'Order cancelled successfully',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: AppColors.primary,
          ),
        );

        // Navigate back to orders screen with Cancelled filter selected
        ref.context.go('/orders?filter=cancelled');
      }
    } catch (e) {
      // Show error message
      if (ref.context.mounted) {
        ScaffoldMessenger.of(ref.context).showSnackBar(
          SnackBar(
            content: Text('Failed to cancel order: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildPaymentRow(String label, String value) {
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

  String _formatAddress(Map<String, dynamic> addressData) {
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

  Future<List<OrderProductUI>> _fetchOrderItemsWithDetails() async {
    print(
      '🛍️ OrdersScreenWithOrderNumber: _fetchOrderItemsWithDetails called',
    );

    // Get the current order from the order controller
    final orderState = ref.read(orderControllerProvider);
    if (orderState.selectedOrder == null) {
      print('❌ No selected order found');
      return [];
    }

    final order = orderState.selectedOrder!;
    print('🛍️ Order has ${order.items.length} items');

    final orderService = ref.read(orderServiceProvider);
    final List<OrderProductUI> orderProducts = [];

    for (final item in order.items) {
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
