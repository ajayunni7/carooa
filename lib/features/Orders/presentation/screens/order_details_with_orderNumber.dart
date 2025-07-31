import 'package:caracess/features/Orders/presentation/widgets/OrderItemsCard.dart';
import 'package:caracess/features/Orders/presentation/widgets/ShippingDetailsCard.dart';
import 'package:caracess/features/Orders/presentation/widgets/TimelineItem.dart';
import 'package:caracess/features/Orders/controller/order_controller.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrdersScreenWithOrderNumber extends ConsumerWidget {
  const OrdersScreenWithOrderNumber({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderState = ref.watch(orderControllerProvider);
    final selectedOrderId = orderState.selectedOrderId ?? 'Unknown';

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
          'Order $selectedOrderId',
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
              // Order Status Timeline
              const SizedBox(height: 30),
              buildTimelineItem(
                'Delivered',
                '29 May',
                false,
                isCompleted: false,
                isLast: true,
              ),
              const SizedBox(height: 30),
              buildTimelineItem('Shipped', '22 May', false, isCompleted: true),
              const SizedBox(height: 30),
              buildTimelineItem(
                'Order Confirmed',
                '21 May',
                false,
                isCompleted: true,
              ),
              const SizedBox(height: 30),
              buildTimelineItem(
                'Order Placed',
                '21 May',
                false,
                isCompleted: true,
                isFirst: true,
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

              buildShippingDetailsCard(),
            ],
          ),
        ),
      ),
    );
  }
}
