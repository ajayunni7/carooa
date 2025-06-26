import 'package:flutter/material.dart';
import 'colors.dart';

class AppTextStyles {
  static const TextStyle cheading = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    fontFamily: 'CircularStd',
    color: AppColors.black,
  );
  static const TextStyle textfeild = TextStyle(
    fontSize: 16,
    fontFamily: 'CircularStd',
    color: AppColors.grey,
  );
  static const TextStyle csub = TextStyle(
    fontSize: 16,
    fontFamily: 'CircularStd',
    color: AppColors.white,
  );
  static const TextStyle csubblack = TextStyle(
    fontSize: 16,
    fontFamily: 'CircularStd',
    color: AppColors.black,
  );
  static const TextStyle heading = TextStyle(
    fontSize: 16,
    fontFamily: 'Gabarito',
    color: AppColors.black,
  );
  static const TextStyle headingp = TextStyle(
    fontSize: 16,
    fontFamily: 'Gabarito',
    color: AppColors.primary,
  );

  static const TextStyle subheading = TextStyle(
    fontSize: 14,
    fontFamily: 'Gabarito',
    color: AppColors.grey,
  );
  static const TextStyle greybody = TextStyle(
    fontSize: 12,
    color: AppColors.darkgrey,
  );
  static final textTheme = TextTheme(
    bodyLarge: heading,
    bodyMedium: subheading,
  );
}
