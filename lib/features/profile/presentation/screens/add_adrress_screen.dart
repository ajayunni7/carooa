import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/profile/presentation/widgets/CustomFormField.dart';
import 'package:caracess/features/profile/presentation/widgets/button.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';

class AddAdrressScreen extends StatelessWidget {
  const AddAdrressScreen({super.key});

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
                        'Add Address',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.csubblack,
                      ),
                    ),
                  ],
                ),
                // Form fields
              ),
              SizedBox(height: 40),
              Expanded(
                child: Column(
                  children: [
                    // Street Address field
                    CustomFormField(
                      hintText: 'Street Address',
                      width: double.infinity,
                      height: 60,
                    ),

                    SizedBox(height: 16),

                    // City field
                    CustomFormField(
                      hintText: 'City',
                      width: double.infinity,
                      height: 60,
                    ),
                    SizedBox(height: 16),
                    Row(
                      children: [
                        // State field
                        CustomFormField(
                          hintText: 'State',
                          width: 170,
                          height: 60,
                        ),
                        SizedBox(width: 20),
                        // Zip Code field
                        CustomFormField(
                          hintText: 'Zip Code',
                          width: 170,
                          height: 60,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              RoundedButton(
                text: 'Save',
                onPressed: () {},
                backgroundcolor: AppColors.primary,
                textcolor: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
