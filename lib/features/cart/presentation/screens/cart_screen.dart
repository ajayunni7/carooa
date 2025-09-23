import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/cart/controller/cart_controller.dart';
import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/cart/presentation/widget/coupon_code.dart';
import 'package:caracess/features/cart/controller/coupon_controller.dart';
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
          title: Text(
            'Remove Item',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              height: 1.8,
            ),
          ),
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
              child: const Text('Remove', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // Standardized calculation methods - shipping removed
  double _getStandardizedTax() => 230.0;

  // Calculate discount amount based on coupon
  double _calculateDiscount(double subtotal, selectedCoupon) {
    if (selectedCoupon == null) return 0.0;

    // Assuming discount_value < 100 is percentage, otherwise flat amount
    if (selectedCoupon.discountValue < 100) {
      return subtotal * (selectedCoupon.discountValue / 100);
    } else {
      return selectedCoupon.discountValue;
    }
  }

  // Get product IDs from cart items
  List<int> _getProductIds(List<CartItemState> cartItems) {
    return cartItems.map((item) => item.product.id).toList();
  }

  // Format currency in Indian standard
  String _formatCurrency(double amount) {
    return '₹${amount.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartControllerProvider);
    final couponState = ref.watch(couponControllerProvider);
    final cartItems = cartState.items;
    final selectedCoupon = couponState.selectedCoupon;

    // Listen to coupon changes for better state management
    ref.listen<CouponState>(couponControllerProvider, (previous, next) {
      if (previous?.selectedCoupon != null && next.selectedCoupon == null) {
        // Coupon was removed, force rebuild
        if (mounted) {
          setState(() {});
        }
      }
    });

    // Show loading indicator while fetching data
    if (cartState.isLoading) {
      return Scaffold(
        backgroundColor: AppColors.bgColor,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Show enhanced error message if there's an error
    if (cartState.status == CartStatus.error) {
      return Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: AppBar(
          backgroundColor: AppColors.bgColor,
          elevation: 0,
          title: Text(
            'Shopping Cart',
            style: AppTextStyles.cheading.copyWith(
              color: Colors.black87,
              fontSize: 20,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 32.0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Spacer to push content up slightly
                const Spacer(flex: 1),

                // Professional illustration container
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color:
                        cartState.errorMessage?.contains(
                                  'User not authenticated',
                                ) ==
                                true
                            ? AppColors.primary.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    cartState.errorMessage?.contains(
                              'User not authenticated',
                            ) ==
                            true
                        ? Icons.shopping_cart_outlined
                        : Icons.error_outline_rounded,
                    size: 60,
                    color:
                        cartState.errorMessage?.contains(
                                  'User not authenticated',
                                ) ==
                                true
                            ? AppColors.primary
                            : Colors.red.shade400,
                  ),
                ),

                const SizedBox(height: 32),

                // Main title
                Text(
                  cartState.errorMessage?.contains('User not authenticated') ==
                          true
                      ? 'Sign in to view your cart'
                      : 'Something went wrong',
                  style: AppTextStyles.cheading.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                // Subtitle/description
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    cartState.errorMessage?.contains(
                              'User not authenticated',
                            ) ==
                            true
                        ? 'Access your saved items, track orders, and enjoy a personalized shopping experience.'
                        : 'We encountered an issue loading your cart. Please check your connection and try again.',
                    style: AppTextStyles.greybody.copyWith(
                      fontSize: 16,
                      height: 1.5,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 48),

                // Primary Action Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      if (cartState.errorMessage?.contains(
                            'User not authenticated',
                          ) ==
                          true) {
                        context.go('/login');
                      } else {
                        ref
                            .read(cartControllerProvider.notifier)
                            .fetchCartData();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          cartState.errorMessage?.contains(
                                    'User not authenticated',
                                  ) ==
                                  true
                              ? Icons.login_rounded
                              : Icons.refresh_rounded,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          cartState.errorMessage?.contains(
                                    'User not authenticated',
                                  ) ==
                                  true
                              ? 'Sign In'
                              : 'Try Again',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(flex: 2),

                // Help text at bottom
                if (cartState.errorMessage?.contains(
                      'User not authenticated',
                    ) !=
                    true)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.help_outline_rounded,
                          size: 16,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Need help? Contact support',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    // Standardized calculations - shipping removed
    double subtotal = cartItems.fold(
      0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );
    double tax = _getStandardizedTax(); // ₹230

    // Calculate discount
    double discount = _calculateDiscount(subtotal, selectedCoupon);
    double total =
        subtotal + tax - discount; // shipping removed from calculation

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
                                      Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: Colors.black,
                                            width: 1,
                                          ),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child:
                                              (item.product.image?.isNotEmpty ??
                                                          false) &&
                                                      Uri.tryParse(
                                                            item.product.image!,
                                                          )?.hasAbsolutePath ==
                                                          true
                                                  ? Image.network(
                                                    item.product.image!,
                                                    width: 75,
                                                    height: 75,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) {
                                                      return Container(
                                                        width: 75,
                                                        height: 75,
                                                        color: Colors.grey[300],
                                                        child: const Icon(
                                                          Icons
                                                              .image_not_supported,
                                                        ),
                                                      );
                                                    },
                                                  )
                                                  : Container(
                                                    width: 75,
                                                    height: 75,
                                                    color: Colors.grey[300],
                                                    child: const Icon(
                                                      Icons.image_not_supported,
                                                    ),
                                                  ),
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
                                            _formatCurrency(item.product.price),
                                            style: AppTextStyles.csubblack,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  // const SizedBox(height: 2),

                                  // Quantity Control
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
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
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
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

                      // Price Summary - Shipping cost removed
                      Column(
                        children: [
                          _buildPriceRow('Subtotal', _formatCurrency(subtotal)),
                          _buildPriceRow('Tax', _formatCurrency(tax)),
                          // Show discount if coupon is applied
                          if (selectedCoupon != null && discount > 0)
                            _buildPriceRow(
                              'Discount (${selectedCoupon.name})',
                              '-${_formatCurrency(discount)}',
                              isDiscount: true,
                            ),
                          const Divider(height: 24),
                          _buildPriceRow(
                            'Total',
                            _formatCurrency(total),
                            isBold: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Coupon Code Button
                      GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder:
                                (context) => CouponCodeBottomSheet(
                                  productIds: _getProductIds(cartItems),
                                  orderAmount: subtotal,
                                  onCouponSelected: (coupon) {
                                    // Show success message
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Applied coupon: ${coupon.name}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                        backgroundColor: AppColors.primary,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color:
                                selectedCoupon != null
                                    ? AppColors.primary.withOpacity(0.1)
                                    : AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  selectedCoupon != null
                                      ? AppColors.primary.withOpacity(1)
                                      : AppColors.primary.withOpacity(0.3),
                              width: 2.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/icons/discountshape.png',
                                width: 24,
                                height: 24,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child:
                                    selectedCoupon != null
                                        ? Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Coupon Applied: ${selectedCoupon.name}',
                                              style: AppTextStyles.blackbody
                                                  .copyWith(
                                                    color: AppColors.primary,
                                                  ),
                                            ),
                                            Text(
                                              'You saved ${_formatCurrency(discount)}!',
                                              style: AppTextStyles.greybody
                                                  .copyWith(fontSize: 12),
                                            ),
                                          ],
                                        )
                                        : const Text(
                                          'Enter Coupon Code',
                                          style: AppTextStyles.greybody,
                                        ),
                              ),
                              if (selectedCoupon != null)
                                GestureDetector(
                                  onTap: () async {
                                    // Clear the coupon first
                                    ref
                                        .read(couponControllerProvider.notifier)
                                        .clearSelectedCoupon();

                                    // Force a rebuild by updating the state
                                    if (mounted) {
                                      setState(() {});
                                    }

                                    // Show confirmation after state is updated
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Coupon removed'),
                                        backgroundColor: Colors.orange,
                                        behavior: SnackBarBehavior.floating,
                                        duration: Duration(seconds: 2),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.close,
                                      size: 16,
                                      color: Colors.red.shade600,
                                    ),
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.chevron_right,
                                  color: AppColors.grey,
                                ),
                            ],
                          ),
                        ),
                      ),

                      // Show coupon error if any
                      if (couponState.error != null)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Colors.red.shade600,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  couponState.error!,
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  ref
                                      .read(couponControllerProvider.notifier)
                                      .clearError();
                                },
                                child: Icon(
                                  Icons.close,
                                  color: Colors.red.shade600,
                                  size: 16,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 20),

                      // Checkout Button - Updated with shipping removed from total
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
                          child: Text(
                            'Checkout (${_formatCurrency(total)})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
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

  Widget _buildPriceRow(
    String label,
    String value, {
    bool isBold = false,
    bool isDiscount = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style:
                isBold
                    ? AppTextStyles.csubblack.copyWith(
                      fontWeight: FontWeight.w600,
                    )
                    : isDiscount
                    ? AppTextStyles.csubblack.copyWith(color: AppColors.primary)
                    : AppTextStyles.csubblack,
          ),
          Text(
            value,
            style:
                isBold
                    ? AppTextStyles.csubblack.copyWith(
                      fontWeight: FontWeight.w600,
                    )
                    : isDiscount
                    ? AppTextStyles.csubblack.copyWith(color: AppColors.primary)
                    : AppTextStyles.csubblack,
          ),
        ],
      ),
    );
  }
}
