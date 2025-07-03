import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';

class VerticalCategoryItem extends StatelessWidget {
  final String label;
  final String imagePath;
  final VoidCallback onTap;

  const VerticalCategoryItem({
    super.key,
    required this.label,
    required this.imagePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        leading: ClipOval(
          child: Image.asset(
            imagePath,
            width: 48,
            height: 48,
            fit: BoxFit.cover,
          ),
        ),
        title: Text(label, style: AppTextStyles.csubblack),
        onTap: onTap,
      ),
    );
  }
}
