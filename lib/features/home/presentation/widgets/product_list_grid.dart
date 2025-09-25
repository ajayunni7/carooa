import 'package:flutter/material.dart';
import 'product_grid_item.dart';

class ProductGridList extends StatelessWidget {
  final List<Map<String, String>> products;

  const ProductGridList({Key? key, required this.products}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 20,
        childAspectRatio: 0.7,
      ),
      itemBuilder: (context, index) {
        final item = products[index];
        return ProductGridItem(
          imagePath: item['image']!,
          title: item['title']!,
          subtitle: item['subtitle']!,
          onTap: () {
            print('Tapped on ${item['title']}');
          },
        );
      },
    );
  }
}
