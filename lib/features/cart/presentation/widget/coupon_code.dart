// Save this as: lib/features/cart/presentation/widget/coupon_code_bottom_sheet.dart

import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/features/cart/data/model/Coupon_model.dart';
import 'package:caracess/features/cart/controller/coupon_controller.dart'; // Import your controller file

class CouponCodeBottomSheet extends ConsumerStatefulWidget {
  final List<int>? productIds; // Optional: for filtering coupons by products
  final double?
  orderAmount; // Optional: for filtering coupons by minimum amount
  final Function(Coupon_Model)?
  onCouponSelected; // Callback when coupon is selected

  const CouponCodeBottomSheet({
    super.key,
    this.productIds,
    this.orderAmount,
    this.onCouponSelected,
  });

  @override
  ConsumerState<CouponCodeBottomSheet> createState() =>
      _CouponCodeBottomSheetState();
}

class _CouponCodeBottomSheetState extends ConsumerState<CouponCodeBottomSheet> {
  @override
  void initState() {
    super.initState();
    // Fetch coupons when the bottom sheet opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(couponControllerProvider.notifier).fetchCoupons();
    });
  }

  List<Coupon_Model> _getFilteredCoupons(List<Coupon_Model> allCoupons) {
    print('🔍 Total coupons received: ${allCoupons.length}');

    final controller = ref.read(couponControllerProvider.notifier);

    // Start with active coupons
    List<Coupon_Model> activeCoupons = controller.getActiveCoupons();
    print('🔍 Active coupons: ${activeCoupons.length}');

    // If no filtering criteria provided, return all active coupons
    if (widget.productIds == null && widget.orderAmount == null) {
      print('🔍 No filtering criteria, returning all active coupons');
      return activeCoupons;
    }

    List<Coupon_Model> filteredCoupons = activeCoupons;

    // Filter by minimum amount if provided
    if (widget.orderAmount != null) {
      filteredCoupons =
          filteredCoupons
              .where(
                (coupon) => widget.orderAmount! >= coupon.minPurchaseAmount,
              )
              .toList();
      print(
        '🔍 After amount filter (min: ${widget.orderAmount}): ${filteredCoupons.length}',
      );
    }

    // Filter by products if provided (make this optional)
    if (widget.productIds != null && widget.productIds!.isNotEmpty) {
      // Only filter by products if the coupon has specific product restrictions
      filteredCoupons =
          filteredCoupons.where((coupon) {
            // If coupon has no product restrictions, it applies to all products
            if (coupon.applicableProducts.isEmpty) {
              return true;
            }
            // If coupon has product restrictions, check if any cart product matches
            return coupon.applicableProducts.any(
              (productId) => widget.productIds!.contains(productId),
            );
          }).toList();
      print('🔍 After product filter: ${filteredCoupons.length}');
    }

    return filteredCoupons;
  }

  String _formatDiscount(Coupon_Model coupon) {
    // Assuming discount_value is percentage if <= 100, otherwise flat amount
    if (coupon.discountValue <= 100) {
      return '${coupon.discountValue.toStringAsFixed(0)}% OFF';
    } else {
      return '₹${coupon.discountValue.toStringAsFixed(0)} OFF';
    }
  }

  String _getDiscountDescription(Coupon_Model coupon) {
    String discount = _formatDiscount(coupon);
    String minAmount =
        coupon.minPurchaseAmount > 0
            ? ' on orders above ₹${coupon.minPurchaseAmount.toStringAsFixed(0)}'
            : '';
    return '$discount$minAmount';
  }

  @override
  Widget build(BuildContext context) {
    final couponState = ref.watch(couponControllerProvider);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Available Coupons', style: AppTextStyles.cheading),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Content based on state
              if (couponState.isLoading)
                const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                )
              else if (couponState.error != null)
                _buildErrorWidget(couponState.error!)
              else
                _buildCouponList(couponState.coupons),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    return Column(
      children: [
        Icon(Icons.error_outline, size: 48, color: Colors.red.shade400),
        const SizedBox(height: 16),
        Text(
          'Failed to load coupons',
          style: AppTextStyles.cheading.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(error, style: AppTextStyles.greybody, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            ref.read(couponControllerProvider.notifier).fetchCoupons();
          },
          child: const Text('Retry'),
        ),
      ],
    );
  }

  Widget _buildCouponList(List<Coupon_Model> allCoupons) {
    final filteredCoupons = _getFilteredCoupons(allCoupons);

    if (filteredCoupons.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children:
          filteredCoupons.map((coupon) => _buildCouponItem(coupon)).toList(),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const Icon(Icons.local_offer_outlined, size: 48, color: AppColors.grey),
        const SizedBox(height: 16),
        Text(
          'No coupons available',
          style: AppTextStyles.cheading.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 8),
        const Text(
          'Check back later for new offers!',
          style: AppTextStyles.greybody,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildCouponItem(Coupon_Model coupon) {
    final isExpiringSoon =
        coupon.endDate.difference(DateTime.now()).inDays <= 3;

    return GestureDetector(
      onTap: () async {
        print('🎫 Coupon tapped: ${coupon.name}');
        print('🔍 Order amount: ${widget.orderAmount}');
        print('🔍 Product IDs: ${widget.productIds}');
        print('🔍 Coupon applicable products: ${coupon.applicableProducts}');
        print('🔍 Coupon usage limit: ${coupon.useageLimit}');

        // Client-side validation instead of server validation
        if (widget.orderAmount != null && widget.productIds != null) {
          print('🔍 Validating coupon on client side...');

          // Check minimum amount
          if (widget.orderAmount! < coupon.minPurchaseAmount) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Minimum order amount ₹${coupon.minPurchaseAmount.toStringAsFixed(0)} required',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            }
            return;
          }

          // Check product eligibility (only if coupon has specific product restrictions)
          if (coupon.applicableProducts.isNotEmpty) {
            bool hasEligibleProduct = coupon.applicableProducts.any(
              (productId) => widget.productIds!.contains(productId),
            );

            if (!hasEligibleProduct) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'This coupon is not valid for your cart items',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
              }
              return;
            }
          }

          print('✅ Coupon validation passed');
        }

        // Select the coupon
        ref.read(couponControllerProvider.notifier).selectCoupon(coupon);

        // Call callback if provided
        widget.onCouponSelected?.call(coupon);

        // Close bottom sheet
        Navigator.pop(context, coupon);

        print('✅ Selected coupon: ${coupon.name} (${coupon.id})');
      },

      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isExpiringSoon
                    ? Colors.orange.withOpacity(0.5)
                    : AppColors.grey.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            // Coupon icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Image.asset(
                'assets/icons/discountshape.png',
                width: 24,
                height: 24,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.local_offer,
                    size: 24,
                    color: AppColors.primary,
                  );
                },
              ),
            ),
            const SizedBox(width: 12),

            // Coupon details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          coupon.name,
                          style: AppTextStyles.cheading.copyWith(fontSize: 16),
                        ),
                      ),
                      if (isExpiringSoon) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Expiring Soon',
                            style: AppTextStyles.greybody.copyWith(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getDiscountDescription(coupon),
                    style: AppTextStyles.greybody,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Valid till ${_formatDate(coupon.endDate)}',
                    style: AppTextStyles.greybody.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),

            // Arrow icon
            const Icon(Icons.chevron_right, color: AppColors.grey),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
