import 'package:flutter/material.dart';
import 'colors.dart';

class AppTextStyles {
  static const TextStyle heading = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.black,
  );
  static const TextStyle headingp = TextStyle(
    fontSize: 16,
    color: AppColors.primary,
  );

  static const TextStyle subheading = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.grey,
  );
  static const TextStyle greybody = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.darkgrey,
  );
  static final textTheme = TextTheme(
    bodyLarge: heading,
    bodyMedium: subheading,
  );
}
