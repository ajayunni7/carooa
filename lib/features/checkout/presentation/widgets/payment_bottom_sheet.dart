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
      {'title': 'Stripe', 'icon': Icons.credit_card},
      {'title': 'PayPal', 'icon': Icons.account_balance_wallet},
      {'title': 'RazorPay', 'icon': Icons.payment},
    ];

    return Container(
      height: SizeConfig.width(260),
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.bgColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Wrap(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text("Payment Method", style: AppTextStyles.medium),
              SizedBox(width: SizeConfig.width(50)),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close),
              ),
            ],
          ),
          SizedBox(height: SizeConfig.width(40)),
          ...paymentMethods.map((method) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: ListTile(
                title: Center(
                  child: Text(method['title'], style: AppTextStyles.csubblack),
                ),
                onTap: () {
                  onSelected(method['title']);
                  Navigator.pop(context);
                },
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
