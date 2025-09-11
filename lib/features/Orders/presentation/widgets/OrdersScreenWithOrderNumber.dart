import 'package:caracess/features/Orders/controller/order_controller.dart';
import 'package:caracess/features/Orders/presentation/screens/order_details_with_orderNumber.dart';
import 'package:caracess/features/Orders/presentation/widgets/OrderItemsCard.dart';
import 'package:caracess/features/Orders/presentation/widgets/buildDetailsCard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrdersScreenWithOrderNumber extends ConsumerWidget {
  const OrdersScreenWithOrderNumber({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderState = ref.watch(orderControllerProvider);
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
          'Order ',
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

              // Rating section (only show if delivered)
              if (isDelivered) ...[
                InteractiveRatingSection(
                  initialRating: 0, // Set from API if user already rated
                  onRatingChanged: (rating) {
                    // Handle rating change for API integration
                    print('Rating changed to: $rating');
                    // TODO: Call your API here
                    // Example: orderService.submitRating(selectedOrderId, rating);
                  },
                ),
                const SizedBox(height: 32),
              ],

              // Order Status Timeline with connected line
              buildTimelineWithConnectedLine(
                isOrderPlaced: isOrderPlaced,
                isOrderConfirmed: isOrderConfirmed,
                isShipped: isShipped,
                isDelivered: isDelivered,
              ),

              const SizedBox(height: 32),

              // Cancel Order Button
              buildCancelOrderButton(
                onCancel: () {
                  // Handle cancel order
                },
                isLoading: false,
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
              buildOrderItemsCard(),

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
              buildDetailsCard(
                address: '2715 Ash Dr. San Jose, South Dakota 83475',
                phoneNumber: '121-224-7890',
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
              buildDetailsCard(
                address: '2715 Ash Dr. San Jose, South Dakota 83475',
                phoneNumber: '121-224-7890',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
