import 'package:caracess/features/search/data/models/product_model.dart';
import 'package:flutter/material.dart';
// Adjust path as needed

class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.title)),
      body: Center(child: Text('Details for ${product.title}')),
    );
  }
}
