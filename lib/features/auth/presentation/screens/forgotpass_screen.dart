import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ForgotpassScreen extends ConsumerWidget {
  const ForgotpassScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
          left: SizeConfig.width(20),
          right: SizeConfig.width(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: SizeConfig.width(50)),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
                height: SizeConfig.width(50),
                width: SizeConfig.width(50),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  size: 20,
                  color: Colors.black,
                ),
              ),
            ),
            SizedBox(height: SizeConfig.width(20)),
            Text('Forgot Password', style: AppTextStyles.cheading),
            SizedBox(height: SizeConfig.width(10)),
            TextField(
              decoration: InputDecoration(
                border: InputBorder.none,
                filled: true,
                fillColor: AppColors.white,
                labelText: 'Phone',
                labelStyle: AppTextStyles.csubheading,
              ),
              obscureText: true,
            ),
            SizedBox(height: SizeConfig.width(20)),
            SizedBox(
              width: SizeConfig.screenWidth,
              child: ElevatedButton(
                onPressed: () {
                  context.push('/otp');
                },
                child: Text('Continue', style: AppTextStyles.csub),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
