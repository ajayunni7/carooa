import 'package:cached_network_image/cached_network_image.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';

class ProductGridItem extends StatelessWidget {
  final String? imageUrl;
  final String title;
  final String subtitle;
  final String priceText;
  final VoidCallback? onTap;

  const ProductGridItem({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.priceText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: imageUrl != null && imageUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.car_crash_outlined,
                            color: AppColors.black,
                          ),
                        ),
                      )
                    : Container(
                        color: Colors.grey[300],
                        child: const Icon(
                          Icons.car_crash_outlined,
                          color: AppColors.black,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: AppTextStyles.heading.copyWith(fontSize: 14),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTextStyles.greybody,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              priceText,
              style: AppTextStyles.headingp.copyWith(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
