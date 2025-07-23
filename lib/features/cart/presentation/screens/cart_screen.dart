import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/cart/controller/cart_controller.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartControllerProvider);
    final cartItems = cartState.items;

    double subtotal = cartItems.fold(
      0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );
    double shipping = 1143;
    double tax = 230;
    double total = subtotal + shipping + tax;

    SizeConfig.init(context);

    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body:
          cartState.items.isNotEmpty
              ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed:
                            () =>
                                ref
                                    .read(cartControllerProvider.notifier)
                                    .clearCart(),
                        child: const Text(
                          'Remove All',
                          style: AppTextStyles.purplebody,
                        ),
                      ),
                      // Cart Items
                      Expanded(
                        child: ListView.separated(
                          itemCount: cartItems.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = cartItems[index];
                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Top Row
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          item.product.thumbnail,
                                          width: 70,
                                          height: 70,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.product.title,
                                              style: AppTextStyles.blackbody,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              "Size - ${item.selectedSize}    Width - ${item.selectedWidth}",
                                              style: AppTextStyles.greybody,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '₹${item.product.price}',
                                        style: AppTextStyles.csubblack,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),

                                  // Quantity Control
                                  Row(
                                    children: [
                                      const Spacer(),
                                      IconButton(
                                        onPressed:
                                            () => ref
                                                .read(
                                                  cartControllerProvider
                                                      .notifier,
                                                )
                                                .increaseQuantity(item),
                                        icon: const Icon(
                                          Icons.add_rounded,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      Text(
                                        '${item.quantity}',
                                        style: AppTextStyles.csubblack,
                                      ),
                                      IconButton(
                                        onPressed:
                                            () => ref
                                                .read(
                                                  cartControllerProvider
                                                      .notifier,
                                                )
                                                .decreaseQuantity(item),
                                        icon: const Icon(
                                          Icons.remove,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Price Summary
                      Column(
                        children: [
                          _buildPriceRow('Subtotal', subtotal),
                          _buildPriceRow('Shipping Cost', shipping),
                          _buildPriceRow('Tax', tax),
                          const Divider(height: 24),
                          _buildPriceRow('Total', total, isBold: true),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Coupon Code Button
                      Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Image.asset('assets/icons/discountshape.png'),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Enter Coupon Code',
                                style: AppTextStyles.greybody,
                              ),
                            ),
                            Icon(Icons.chevron_right, color: AppColors.grey),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Checkout Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            context.push('/checkout');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32),
                            ),
                          ),
                          child: const Text(
                            'Checkout',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              : Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/cartbag.png'),
                    SizedBox(height: SizeConfig.width(10)),
                    Text('Your Cart is empty', style: AppTextStyles.cheading),
                    SizedBox(height: SizeConfig.width(10)),
                    SizedBox(
                      width: SizeConfig.width(300),
                      child: ElevatedButton(
                        onPressed: () {},
                        child: Text(
                          'Explore Categories',
                          style: AppTextStyles.csub,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }

  Widget _buildPriceRow(String label, double value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isBold ? AppTextStyles.csubblack : AppTextStyles.csubblack,
          ),
          Text(
            '₹${value.toStringAsFixed(0)}',
            style: isBold ? AppTextStyles.csubblack : AppTextStyles.csubblack,
          ),
        ],
      ),
    );
  }
}
