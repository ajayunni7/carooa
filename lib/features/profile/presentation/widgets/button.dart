import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';

class RoundedButton extends StatelessWidget {
  final String text; // ✅ Only text is reusable
  final VoidCallback onPressed;
  final Color backgroundcolor;
  final Color? textcolor;

  const RoundedButton({
    super.key,
    required this.text,
    required this.onPressed,
    required this.backgroundcolor,
    this.textcolor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary, width: 1.5),
          borderRadius: BorderRadius.circular(30), // pill shape
          color: backgroundcolor,
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            color: textcolor,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
