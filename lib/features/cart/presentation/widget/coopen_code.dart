import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';

class CouponCodeBottomSheet extends StatelessWidget {
  const CouponCodeBottomSheet({super.key});

  final List<Map<String, String>> _dummyCoupons = const [
    {'code': 'SAVE10', 'description': 'Get 10% off on your order'},
    {'code': 'FREESHIP', 'description': 'Free shipping on all items'},
    {'code': 'WELCOME', 'description': 'Welcome bonus for new users'},
    {'code': 'WELCOME', 'description': 'Welcome bonus for new users'},
    {'code': 'WELCOME', 'description': 'Welcome bonus for new users'},
  ];

  @override
  Widget build(BuildContext context) {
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
          // 👈 wrap content in scroll view
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.center,
                child: Text('Available Coupons', style: AppTextStyles.cheading),
              ),
              const SizedBox(height: 16),

              // Coupon list
              ..._dummyCoupons.map(
                (coupon) => GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    debugPrint('Selected coupon: ${coupon['code']}');
                    // TODO: Apply coupon logic here
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.grey.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/icons/discountshape.png',
                          width: 24,
                          height: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                coupon['code']!,
                                style: AppTextStyles.cheading.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                coupon['description']!,
                                style: AppTextStyles.greybody,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.grey),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
