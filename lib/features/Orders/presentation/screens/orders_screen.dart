import 'package:caracess/features/Orders/presentation/widgets/OrdersScreenWithOrderNumber.dart'
    show OrdersScreenWithOrderNumber;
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
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back_ios, size: 18),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ),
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
                          const SizedBox(width: 40), // Balance the back button
                        ],
                      ),
                    ),

                    // Buy Again Section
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
                                  // Navigate to see more buy again items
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
                            height: 80,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                _buildBuyAgainItem(
                                  'assets/images/car_accessories1.jpg',
                                  () {},
                                ),
                                _buildBuyAgainItem(
                                  'assets/images/car_accessories2.jpg',
                                  () {},
                                ),
                                _buildBuyAgainItem(
                                  'assets/images/car_accessories3.jpg',
                                  () {},
                                ),
                                _buildBuyAgainItem(
                                  'assets/images/car_accessories1.jpg',
                                  () {},
                                ),
                                _buildBuyAgainItem(
                                  'assets/images/car_accessories1.jpg',
                                  () {},
                                ),
                                _buildBuyAgainItem(
                                  'assets/images/car_accessories1.jpg',
                                  () {},
                                ),
                                _buildBuyAgainItem(
                                  'assets/images/car_accessories1.jpg',
                                  () {},
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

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

                    // Orders List using OrderItem widget
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          OrderItem(
                            orderId: '#456765',
                            title:
                                'Car Brake Pad (Bosch), Alloy Wheel 16" (X....)',
                            paid: '4598₹',
                            status: 'Processing',
                            items: '4',
                            date: 'July 12',
                            imageAsset:
                                'assets/images/car_accessories1.jpg', // ✅ Fixed name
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
                            title:
                                'Car Brake Pad (Bosch), Alloy Wheel 16" (X....)',
                            paid: '4598₹',
                            status: 'Processing',
                            items: '2',
                            date: 'July 12',
                            imageAsset:
                                'assets/images/car_accessories2.jpg', // ✅ Fixed name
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
                            title:
                                'Car Brake Pad (Bosch), Alloy Wheel 16" (X....)',
                            paid: '4598₹',
                            status: 'Processing',
                            items: '1',
                            date: 'July 12',
                            imageAsset:
                                'assets/images/car_accessories3.jpg', // ✅ Fixed name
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

  Widget _buildBuyAgainItem(String imageAsset, VoidCallback ontap) {
    return GestureDetector(
      onTap: ontap,
      child: Container(
        width: 100,
        height: 100,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(imageAsset, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
