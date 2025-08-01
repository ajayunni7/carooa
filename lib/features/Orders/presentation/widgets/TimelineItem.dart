import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';

Widget buildTimelineItem(
  String title,
  String date,
  bool isActive, {
  bool isCompleted = false,
  bool isFirst = false,
  bool isLast = false,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      children: [
        // Circle indicator
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted ? AppColors.primary : AppColors.white,
            border: Border.all(
              color: isCompleted ? AppColors.primary : AppColors.white,
              width: 2,
            ),
          ),
          child:
              isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 14)
                  : null,
        ),

        const SizedBox(width: 16),

        // Content
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              Text(
                date,
                style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
