import 'package:caracess/core/utils/size_config.dart';
import 'package:flutter/material.dart';
import 'deal_product_card.dart';

class DealsForYouList extends StatelessWidget {
  const DealsForYouList({super.key});

  @override
  Widget build(BuildContext context) {
    final deals = [
      {
        'image': 'assets/images/steering.png',
        'title': 'ABC Steering wheel',
        'subtitle': 'ABC Steering wheel',
        'offer': '50% off',
      },
      {
        'image': 'assets/images/steering.png',
        'title': 'ABC Steering wheel',
        'subtitle': 'ABC Steering wheel',
        'offer': '50% off',
      },
      {
        'image': 'assets/images/steering.png',
        'title': 'ABC Steering wheel',
        'subtitle': 'ABC Steering wheel',
        'offer': '50% off',
      },
      // Add more mock items here
    ];

    return SizedBox(
      height: SizeConfig.width(220),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: deals.length,
        itemBuilder: (context, index) {
          final item = deals[index];
          return DealProductCard(
            imagePath: item['image']!,
            title: item['title']!,
            subtitle: item['subtitle']!,
            offerText: item['offer']!,
            onAdd: () {
              print('Add to cart: ${item['title']}');
            },
          );
        },
      ),
    );
  }
}
