import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';

class ProfileTile extends StatelessWidget {
  final String title;
  final VoidCallback? onClick;
  const ProfileTile({super.key, required this.title, this.onClick});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: SizeConfig.screenWidth,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppTextStyles.csubblack),
            IconButton(
              onPressed: onClick,
              icon: const Icon(Icons.arrow_forward_ios, color: AppColors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
