import 'package:flutter/material.dart';

Widget buildTimelineItemWithLine(String title, String date, bool isCompleted) {
  return Row(
    children: [
      // Circle indicator
      Container(
        width: 35,
        height: 32,
        decoration: BoxDecoration(
          color: isCompleted ? const Color(0xFF6366F1) : Colors.white,
          border: Border.all(
            color: isCompleted ? const Color(0xFF6366F1) : Colors.grey.shade300,
            width: 2,
          ),
          shape: BoxShape.circle,
        ),
        child:
            isCompleted
                ? const Icon(Icons.check, color: Colors.white, size: 16)
                : null,
      ),

      const SizedBox(width: 16),

      // Title and date
      Expanded(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isCompleted ? Colors.black : Colors.grey.shade600,
              ),
            ),
            if (date.isNotEmpty)
              Text(
                date,
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
          ],
        ),
      ),
    ],
  );
}
