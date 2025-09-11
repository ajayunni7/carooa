import 'package:caracess/features/Orders/presentation/widgets/OrderItemsCard.dart';
import 'package:caracess/features/Orders/presentation/widgets/TimelineItem.dart';
import 'package:caracess/features/Orders/controller/order_controller.dart';
import 'package:caracess/features/Orders/presentation/widgets/TimelineItemWithLine.dart';
import 'package:caracess/features/Orders/presentation/widgets/buildDetailsCard.dart';
import 'package:caracess/features/Orders/data/service/order_service.dart';
import 'package:caracess/features/Orders/data/model/order_model.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class InteractiveRatingSection extends StatefulWidget {
  final Function(int rating)? onRatingChanged;
  final int initialRating;

  const InteractiveRatingSection({
    Key? key,
    this.onRatingChanged,
    this.initialRating = 0,
  }) : super(key: key);

  @override
  State<InteractiveRatingSection> createState() =>
      _InteractiveRatingSectionState();
}

class _InteractiveRatingSectionState extends State<InteractiveRatingSection> {
  int currentRating = 0;

  @override
  void initState() {
    super.initState();
    currentRating = widget.initialRating;
  }

  void _updateRating(int rating) {
    setState(() {
      currentRating = rating;
    });

    if (widget.onRatingChanged != null) {
      widget.onRatingChanged!(rating);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
            'Rate your Delivery Experience',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(5, (index) {
              final starIndex = index + 1;
              final isSelected = starIndex <= currentRating;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => _updateRating(starIndex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isSelected ? Icons.star : Icons.star_border,
                      size: 32,
                      color: isSelected ? Colors.amber : Colors.grey.shade400,
                    ),
                  ),
                ),
              );
            }),
          ),
          if (currentRating > 0) ...[
            const SizedBox(height: 12),
            Text(
              _getRatingText(currentRating),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getRatingText(int rating) {
    switch (rating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Excellent';
      default:
        return '';
    }
  }
}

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
  int currentRating = 0;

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
      final orderData = await orderService.getOrderById(widget.orderId);

      setState(() {
        order = orderData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _cancelOrder() async {
    if (order == null) return;

    try {
      setState(() {
        isCancelling = true;
      });

      final orderService = ref.read(orderServiceProvider);
      await orderService.cancelOrder(widget.orderId);

      // Refresh order details after cancellation
      await _loadOrderDetails();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order cancelled successfully'),
            backgroundColor: Colors.green,
          ),
        );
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
      final orderService = ref.read(orderServiceProvider);
      final trackingData = await orderService.trackOrder(widget.orderId);

      if (mounted) {
        // Show tracking information in a dialog or navigate to tracking screen
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Order Tracking'),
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

  void _onRatingChanged(int rating) {
    setState(() {
      currentRating = rating;
    });
    // TODO: Submit rating to API
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Order Details'),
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

                      // Rating Section (only show for delivered orders)
                      if (order!.status == 'delivered')
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: InteractiveRatingSection(
                            initialRating: currentRating,
                            onRatingChanged: _onRatingChanged,
                          ),
                        ),

                      if (order!.status == 'delivered')
                        const SizedBox(height: 24),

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
                      if (['pending', 'confirmed'].contains(order!.status))
                        buildCancelOrderButton(
                          onCancel: _cancelOrder,
                          isLoading: isCancelling,
                        ),

                      if (['pending', 'confirmed'].contains(order!.status))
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
                            OrderItemsCard(
                              orderItems: order!.items,
                              onViewAll: () {
                                // TODO: Navigate to detailed order items view
                              },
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
                              'Total Amount',
                              '\$${order!.totalPrice.toStringAsFixed(2)}',
                            ),
                            if (order!.shippingAddress != 0)
                              _buildSummaryRow(
                                'Shipping Address',
                                order!.shippingAddress.toString(),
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
}
