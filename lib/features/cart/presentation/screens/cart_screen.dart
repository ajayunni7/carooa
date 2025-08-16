import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/cart/controller/cart_controller.dart';
import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/cart/presentation/widget/coopen_code.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch cart data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartControllerProvider.notifier).fetchCartData();
    });
  }

  void _showDeleteConfirmation(BuildContext context, CartItemState item) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Remove Item'),
          content: Text(
            'Are you sure you want to remove "${item.product.name}" from your cart?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ref.read(cartControllerProvider.notifier).removeFromCart(item);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartControllerProvider);
    final cartItems = cartState.items;

    // Show loading indicator while fetching data
    if (cartState.isLoading) {
      return Scaffold(
        backgroundColor: AppColors.bgColor,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Show error message if there's an error
    if (cartState.status == CartStatus.error) {
      return Scaffold(
        backgroundColor: AppColors.bgColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Error: ${cartState.errorMessage}',
                style: AppTextStyles.cheading,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.read(cartControllerProvider.notifier).fetchCartData();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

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
                                          item.product.image ?? '',
                                          width: 70,
                                          height: 70,
                                          fit: BoxFit.cover,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return Container(
                                              width: 70,
                                              height: 70,
                                              color: Colors.grey[300],
                                              child: const Icon(
                                                Icons.image_not_supported,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.product.name,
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
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          // Delete button
                                          GestureDetector(
                                            onTap: () {
                                              _showDeleteConfirmation(
                                                context,
                                                item,
                                              );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: Colors.red[50],
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                Icons.delete_outline,
                                                color: Colors.red[600],
                                                size: 18,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            '₹${item.product.price}',
                                            style: AppTextStyles.csubblack,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),

                                  // Quantity Control
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    crossAxisAlignment:
                                        CrossAxisAlignment
                                            .center, // ⬅️ vertical alignment
                                    children: [
                                      Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: Colors.deepPurple,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: IconButton(
                                            onPressed: () {
                                              ref
                                                  .read(
                                                    cartControllerProvider
                                                        .notifier,
                                                  )
                                                  .decreaseQuantity(item);
                                            },
                                            icon: const Icon(
                                              Icons.remove_rounded,
                                            ),
                                            color: Colors.white,
                                            iconSize: 18,
                                            padding:
                                                EdgeInsets
                                                    .zero, // ⬅️ removes extra space
                                            constraints:
                                                const BoxConstraints(), // ⬅️ removes internal margin
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        '${item.quantity}',
                                        style: AppTextStyles.csubblack,
                                      ),
                                      const SizedBox(width: 10),
                                      Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: Colors.deepPurple,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: IconButton(
                                            onPressed: () {
                                              ref
                                                  .read(
                                                    cartControllerProvider
                                                        .notifier,
                                                  )
                                                  .increaseQuantity(item);
                                            },
                                            icon: const Icon(Icons.add_rounded),
                                            color: Colors.white,
                                            iconSize: 18,
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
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
                      // Coupon Code Selector (Tappable Row)
                      GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                            ),
                            builder: (context) => const CouponCodeBottomSheet(),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/icons/discountshape.png',
                                width: 24,
                                height: 24,
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Enter Coupon Code',
                                  style: AppTextStyles.greybody,
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: AppColors.grey,
                              ),
                            ],
                          ),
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
                    const Text(
                      'Your Cart is empty',
                      style: AppTextStyles.cheading,
                    ),
                    SizedBox(height: SizeConfig.width(10)),
                    SizedBox(
                      width: SizeConfig.width(300),
                      child: ElevatedButton(
                        onPressed: () {},
                        child: const Text(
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
