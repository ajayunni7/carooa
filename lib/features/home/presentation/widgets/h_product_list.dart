import 'package:caracess/features/home/presentation/widgets/horizontal_product_card.dart';
import 'package:flutter/widgets.dart';

class HProductList extends StatelessWidget {
  const HProductList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        HorizontalProductCard(
          imagePath: 'assets/images/steering.png',
          title: 'ABC Steering wheel',
          subtitle: 'ABC Steering wheel',
          onTap: () {
            print('Go to details');
          },
        ),
        HorizontalProductCard(
          imagePath: 'assets/images/steering.png',
          title: 'ABC Steering wheel',
          subtitle: 'ABC Steering wheel',
          onTap: () {},
        ),
        HorizontalProductCard(
          imagePath: 'assets/images/steering.png',
          title: 'ABC Steering wheel',
          subtitle: 'ABC Steering wheel',
          onTap: () {},
        ),
      ],
    );
  }
}
