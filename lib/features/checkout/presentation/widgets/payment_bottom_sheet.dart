import 'package:caracess/core/utils/size_config.dart';
import 'package:flutter/material.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:caracess/shared/themes/colors.dart';

class PaymentBottomSheet extends StatelessWidget {
  final Function(String) onSelected;

  const PaymentBottomSheet({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> paymentMethods = [
      {
        'title': 'RazorPay',
        'icon': Icons.payment,
        'enabled': true,
        'color': Colors.blue,
      },
      {
        'title': 'Cash on Delivery',
        'icon': Icons.delivery_dining,
        'enabled': true,
        'color': Colors.green,
      },
      {
        'title': 'PayPal',
        'icon': Icons.account_balance_wallet,
        'enabled': false,
        'color': Colors.orange,
      },
    ];

    return Container(
      height: SizeConfig.width(280),
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.bgColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(width: 24),
              Text(
                "Select Payment Method",
                style: AppTextStyles.medium.copyWith(fontSize: 18),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: paymentMethods.length,
              itemBuilder: (context, index) {
                final method = paymentMethods[index];
                final isEnabled = method['enabled'] as bool;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: isEnabled ? AppColors.white : Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border:
                        method['title'] == 'RazorPay'
                            ? Border.all(color: Colors.blue, width: 2)
                            : null,
                    boxShadow:
                        isEnabled
                            ? [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                            : null,
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color:
                            isEnabled
                                ? (method['color'] as Color).withOpacity(0.1)
                                : Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        method['icon'] as IconData,
                        color:
                            isEnabled ? method['color'] as Color : Colors.grey,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      method['title'],
                      style: AppTextStyles.csubblack.copyWith(
                        color: isEnabled ? Colors.black : Colors.grey,
                        fontWeight:
                            method['title'] == 'RazorPay'
                                ? FontWeight.w600
                                : FontWeight.normal,
                      ),
                    ),
                    subtitle:
                        !isEnabled
                            ? Text(
                              'Coming soon',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 12,
                              ),
                            )
                            : method['title'] == 'RazorPay'
                            ? const Text(
                              'Recommended',
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            )
                            : method['title'] == 'Cash on Delivery'
                            ? const Text(
                              'Pay when your order arrives',
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            )
                            : null,
                    trailing:
                        isEnabled
                            ? const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey,
                            )
                            : Icon(
                              Icons.lock_outline,
                              size: 20,
                              color: Colors.grey[400],
                            ),
                    onTap:
                        isEnabled
                            ? () {
                              onSelected(method['title']);
                              Navigator.pop(context);
                            }
                            : null,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
