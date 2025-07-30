import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';

class CustomFormField extends StatelessWidget {
  final String hintText;
  final double width;
  final double height;
  final TextEditingController? controller;

  const CustomFormField({
    super.key,
    required this.hintText,
    this.width = double.infinity, // default: take full width
    this.height = 60, // default height
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width, // Customizable width
      height: height, // Customizable height
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText, // Customizable text
          hintStyle: TextStyle(color: Colors.grey[600], fontSize: 16),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }
}
