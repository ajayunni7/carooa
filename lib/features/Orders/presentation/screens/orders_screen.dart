import 'package:caracess/features/Orders/presentation/widgets/buildStatusChip.dart';
import 'package:caracess/features/Orders/presentation/widgets/order_card.dart';
import 'package:caracess/features/Orders/presentation/screens/order_details_with_orderNumber.dart';
import 'package:caracess/features/Orders/controller/order_controller.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderController = ref.read(orderControllerProvider.notifier);

    // Change this to false to show empty state, true to show orders
    final bool hasOrders = true;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F7), // Light background
      body:
          hasOrders
              ? SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with back button and centered title
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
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

                    const SizedBox(height: 16),

                    // Status Chips Row
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          buildStatusChip('Processing', isSelected: true),
                          buildStatusChip('Shipped'),
                          buildStatusChip('Delivered'),
                          buildStatusChip('Returned'),
                          buildStatusChip('Cancelled'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Orders List
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          OrderItem(
                            orderId: '#456765',
                            itemsCount: 4,
                            onPressed: () {
                              orderController.selectOrder('#456765');
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          const OrdersScreenWithOrderNumber(),
                                ),
                              );
                            },
                          ),
                          OrderItem(
                            orderId: '#454569',
                            itemsCount: 2,
                            onPressed: () {
                              orderController.selectOrder('#454569');
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          const OrdersScreenWithOrderNumber(),
                                ),
                              );
                            },
                          ),
                          OrderItem(
                            orderId: '#454809',
                            itemsCount: 1,
                            onPressed: () {
                              orderController.selectOrder('#454809');
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) =>
                                          const OrdersScreenWithOrderNumber(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
              : SafeArea(
                child: Column(
                  children: [
                    // Header with centered title
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'Orders',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 50),

                    // Empty Orders Illustration & Text
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Cart Image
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

                          // Button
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
                              onPressed: () {
                                // Explore Categories Action
                              },
                              child: const Text(
                                'Explore Categories',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: AppColors.white,
                                ),
                              ),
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
}
