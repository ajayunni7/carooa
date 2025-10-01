import 'package:cached_network_image/cached_network_image.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';

class HorizontalProductCard extends StatelessWidget {
  final String? imageUrl;
  final String title;
  final String subtitle;
  final String priceText;
  final VoidCallback onTap;

  const HorizontalProductCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.priceText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 64,
                height: 64,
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
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.heading.copyWith(fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppTextStyles.greybody),
                  const SizedBox(height: 6),
                  Text(
                    priceText,
                    style: AppTextStyles.headingp.copyWith(fontSize: 14),
                  ),
                ],
              ),
            ),
            Container(
              height: 36,
              width: 36,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
