import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';

class RoundedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed; // ✅ Made nullable to handle disabled state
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
    final bool isDisabled = onPressed == null;

    return GestureDetector(
      onTap: isDisabled ? null : onPressed,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          border: Border.all(
            color:
                isDisabled
                    ? AppColors.primary.withOpacity(0.3)
                    : AppColors.primary,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(30), // pill shape
          color:
              isDisabled ? backgroundcolor.withOpacity(0.5) : backgroundcolor,
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            color:
                isDisabled
                    ? (textcolor ?? Colors.white).withOpacity(0.7)
                    : textcolor,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
