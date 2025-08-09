import 'package:caracess/features/Orders/presentation/widgets/OrderItemsCard.dart';

import 'package:caracess/features/Orders/presentation/widgets/TimelineItem.dart';
import 'package:caracess/features/Orders/controller/order_controller.dart';
import 'package:caracess/features/Orders/presentation/widgets/TimelineItemWithLine.dart';
import 'package:caracess/features/Orders/presentation/widgets/buildDetailsCard.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InteractiveRatingSection extends StatefulWidget {
  final Function(int rating)? onRatingChanged;
  final int initialRating;

  const InteractiveRatingSection({
    Key? key,
    this.onRatingChanged,
    this.initialRating = 0,
  }) : super(key: key);

  @override
  State<InteractiveRatingSection> createState() =>
      _InteractiveRatingSectionState();
}

class _InteractiveRatingSectionState extends State<InteractiveRatingSection> {
  int currentRating = 0;

  @override
  void initState() {
    super.initState();
    currentRating = widget.initialRating;
  }

  void _updateRating(int rating) {
    setState(() {
      currentRating = rating;
    });

    if (widget.onRatingChanged != null) {
      widget.onRatingChanged!(rating);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rate your Delivery Experience',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(5, (index) {
              final starIndex = index + 1;
              final isSelected = starIndex <= currentRating;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => _updateRating(starIndex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      isSelected ? Icons.star : Icons.star_border,
                      size: 32,
                      color: isSelected ? Colors.amber : Colors.grey.shade400,
                    ),
                  ),
                ),
              );
            }),
          ),
          if (currentRating > 0) ...[
            const SizedBox(height: 12),
            Text(
              _getRatingText(currentRating),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getRatingText(int rating) {
    switch (rating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      case 5:
        return 'Excellent';
      default:
        return '';
    }
  }
}

Widget buildTimelineWithConnectedLine({
  required bool isOrderPlaced,
  required bool isOrderConfirmed,
  required bool isShipped,
  required bool isDelivered,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      children: [
        // Timeline items with connecting line
        Stack(
          children: [
            // Vertical connecting line
            Positioned(
              left: 15,
              top: 10,
              bottom: 10,
              child: Container(
                width: 2,
                color: const Color(0xFF6366F1), // Purple color
              ),
            ),

            // Timeline items
            Column(
              children: [
                buildTimelineItemWithLine(
                  'Delivered',
                  isDelivered ? '22 May' : '',
                  isDelivered,
                ),
                const SizedBox(height: 40),
                buildTimelineItemWithLine(
                  'Shipped',
                  isShipped ? '22 May' : '',
                  isShipped,
                ),
                const SizedBox(height: 40),
                buildTimelineItemWithLine(
                  'Order Confirmed',
                  isOrderConfirmed ? '21 May' : '',
                  isOrderConfirmed,
                ),
                const SizedBox(height: 40),
                buildTimelineItemWithLine(
                  'Order Placed',
                  isOrderPlaced ? '21 May' : '',
                  isOrderPlaced,
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}

Widget buildCancelOrderButton() {
  return Container(
    width: double.infinity,
    height: 56,
    margin: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      border: Border.all(color: Colors.red.shade300, width: 1),
      borderRadius: BorderRadius.circular(28),
      color: Colors.red.shade50,
    ),
    child: TextButton(
      onPressed: () {
        // Handle cancel order action
      },
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      child: Text(
        'Cancel Order',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.red.shade600,
        ),
      ),
    ),
  );
}
