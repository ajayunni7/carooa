import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/profile/presentation/widgets/adress_tile.dart';
import 'package:caracess/features/profile/presentation/widgets/button.dart';
import 'package:caracess/features/profile/presentation/widgets/profile_tile.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: SizeConfig.width(20)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Row(
                  children: [
                    Container(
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
                    Expanded(
                      child: Text(
                        'Address',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.csubblack,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),
              AdressTile(),
              SizedBox(height: 20),
              AdressTile(),
              SizedBox(height: 50),
              RoundedButton(
                text: 'Add New Address',
                onPressed: () => context.push('/add-address'),
                backgroundcolor: Colors.transparent,
                textcolor: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
