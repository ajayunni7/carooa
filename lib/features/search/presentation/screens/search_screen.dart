import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: SizeConfig.width(18),
            right: SizeConfig.width(18),
          ),
          child: Column(
            children: [
              SizedBox(height: SizeConfig.width(40)),
              Container(
                height: SizeConfig.width(40),
                width: SizeConfig.screenWidth,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
