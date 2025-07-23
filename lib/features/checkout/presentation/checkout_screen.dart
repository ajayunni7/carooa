import 'package:caracess/features/checkout/presentation/widgets/address_bottom_sheet.dart';
import 'package:caracess/features/checkout/presentation/widgets/payment_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/checkout/controller/checkout_controller.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';

class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(checkoutControllerProvider);
    final controller = ref.read(checkoutControllerProvider.notifier);

    SizeConfig.init(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(SizeConfig.width(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                      height: SizeConfig.width(40),
                      width: SizeConfig.width(40),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  SizedBox(width: SizeConfig.width(100)),
                  Text('Checkout', style: AppTextStyles.csubblack),
                ],
              ),
              SizedBox(height: SizeConfig.width(25)),
              // Shipping Address
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: AppColors.bgColor,
                    builder:
                        (_) => AddressBottomSheet(
                          onSubmit: (fullAddress) {
                            ref
                                .read(checkoutControllerProvider.notifier)
                                .setShippingAddress(fullAddress);
                          },
                        ),
                  );
                },
                child: _buildFieldTile(
                  title: 'Shipping Address',
                  value:
                      state.shippingAddress.isEmpty
                          ? 'Select Address'
                          : state.shippingAddress,
                ),
              ),
              const SizedBox(height: 16),

              // Payment Method
              GestureDetector(
                onTap: () async {
                  await showModalBottomSheet(
                    context: context,
                    builder:
                        (_) => PaymentBottomSheet(
                          onSelected: (method) {
                            ref
                                .read(checkoutControllerProvider.notifier)
                                .setPaymentMethod(method);
                          },
                        ),
                  );
                },
                child: _buildFieldTile(
                  title: 'Payment Method',
                  value:
                      state.paymentMethod.isEmpty
                          ? 'Select Method'
                          : state.paymentMethod,
                ),
              ),
              SizedBox(height: SizeConfig.width(20)),

              // Cost Breakdown

              // Place Order Button
              Column(
                children: [
                  _buildCostRow(
                    'Subtotal',
                    '₹${state.subtotal.toStringAsFixed(2)}',
                  ),
                  _buildCostRow(
                    'Tax (18%)',
                    '₹${state.tax.toStringAsFixed(2)}',
                  ),
                  _buildCostRow(
                    'Shipping',
                    '₹${state.shipping.toStringAsFixed(2)}',
                  ),
                  const Divider(),
                  _buildCostRow(
                    'Total',
                    '₹${state.total.toStringAsFixed(2)}',
                    bold: true,
                  ),
                  SizedBox(height: SizeConfig.width(25)),
                  Opacity(
                    opacity:
                        state.shippingAddress.isNotEmpty &&
                                state.paymentMethod.isNotEmpty
                            ? 1.0
                            : 0.5,
                    child: ElevatedButton(
                      onPressed:
                          state.shippingAddress.isNotEmpty &&
                                  state.paymentMethod.isNotEmpty
                              ? () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Order placed!'),
                                  ),
                                );
                              }
                              : () {}, // Disabled when null
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: const Text('Place Order'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldTile({required String title, required String value}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.greybody),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppTextStyles.csubblack,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildCostRow(String label, String value, {bool bold = false}) {
    final style = bold ? AppTextStyles.csubblack : AppTextStyles.csubblack;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }
}
