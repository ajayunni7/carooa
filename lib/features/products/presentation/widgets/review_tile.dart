import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';

class ReviewTile extends StatelessWidget {
  final String name;
  final String avatarAssetPath; // Can be network or asset image
  final double rating; // e.g., 3.0

  const ReviewTile({
    super.key,
    required this.name,
    required this.avatarAssetPath,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgColor, // Background like in the image
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundImage: NetworkImage(avatarAssetPath),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(name, style: AppTextStyles.csubblack)),
          Row(
            children: List.generate(5, (index) {
              final isFilled = index < rating;
              return Icon(
                Icons.star,
                size: 20,
                color: isFilled ? AppColors.primary : AppColors.grey,
              );
            }),
          ),
        ],
      ),
    );
  }
}
