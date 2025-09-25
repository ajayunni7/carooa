import 'package:caracess/core/utils/size_config.dart';
import 'package:flutter/material.dart';

class CategoryItem extends StatelessWidget {
  final String label;
  final String? imagePath;
  final VoidCallback onTap;

  const CategoryItem({
    super.key,
    required this.label,
    required this.imagePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(2),
            margin: EdgeInsets.only(right: SizeConfig.width(12)),
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: ClipOval(child: _buildCategoryImage()),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildCategoryImage() {
    final placeholder = Image.asset(
      'assets/images/interior.png',
      height: 62,
      width: 62,
      fit: BoxFit.cover,
    );

    final path = imagePath;
    if (path == null || path.isEmpty) {
      return placeholder;
    }

    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasScheme) {
      return Image.network(
        path,
        height: 62,
        width: 62,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }

    return Image.asset(path, height: 62, width: 62, fit: BoxFit.cover);
  }
}
