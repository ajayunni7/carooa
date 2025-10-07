import 'package:caracess/features/checkout/controller/checkout_controller.dart';
import 'package:caracess/features/checkout/controller/checkout_state.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ShippingOptionsBottomSheet extends ConsumerWidget {
  final bool isCod;

  const ShippingOptionsBottomSheet({super.key, required this.isCod});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checkoutState = ref.watch(checkoutControllerProvider);
    final checkoutNotifier = ref.read(checkoutControllerProvider.notifier);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Shipping Option',
                  style: AppTextStyles.medium.copyWith(fontSize: 18),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              isCod
                  ? 'Cash on Delivery selected. Choose a courier option that supports COD.'
                  : 'Razorpay selected. Pick a preferred courier option.',
              style: AppTextStyles.csubheading.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),
            if (checkoutState.isFetchingShippingOptions)
              const Center(child: CircularProgressIndicator())
            else if (checkoutState.shippingOptionsError != null)
              _buildErrorState(context, checkoutNotifier, checkoutState)
            else
              _buildOptionsList(context, checkoutState, checkoutNotifier),
            const SizedBox(height: 16),
            _buildConfirmButton(context, checkoutState),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    CheckoutController checkoutNotifier,
    CheckoutState checkoutState,
  ) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            checkoutState.shippingOptionsError ?? 'Unable to load options.',
            style: AppTextStyles.csubblack.copyWith(color: Colors.red),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              checkoutNotifier.fetchShippingOptions(isCod: isCod);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionsList(
    BuildContext context,
    CheckoutState checkoutState,
    CheckoutController checkoutNotifier,
  ) {
    final options = checkoutState.shippingOptions;

    if (options.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'No shipping options available at the moment.',
          style: AppTextStyles.csubblack.copyWith(color: Colors.orange),
        ),
      );
    }

    return Flexible(
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final option = options[index];
          final isSelected =
              checkoutState.selectedShippingOption?.courierCompanyId ==
              option.courierCompanyId;

          return GestureDetector(
            onTap: () {
              checkoutNotifier.selectShippingOption(option);
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey.shade300,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.courierName,
                          style: AppTextStyles.medium.copyWith(fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ETA: ${option.estimatedDelivery}',
                          style: AppTextStyles.csubheading.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${option.rate.toStringAsFixed(2)}',
                        style: AppTextStyles.medium.copyWith(
                          fontSize: 16,
                          color: AppColors.primary,
                        ),
                      ),
                      if (isCod)
                        Text(
                          'COD Available',
                          style: AppTextStyles.csubheading.copyWith(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildConfirmButton(BuildContext context, CheckoutState checkoutState) {
    final hasSelection = checkoutState.hasSelectedShippingOption;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: hasSelection
            ? () {
                Navigator.pop(context);
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(
          hasSelection ? 'Confirm Shipping Option' : 'Select an option to continue',
          style: AppTextStyles.medium.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
