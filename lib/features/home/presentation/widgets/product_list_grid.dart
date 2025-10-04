import 'package:caracess/features/home/data/model/dashboard_model.dart';
import 'package:flutter/material.dart';
import 'product_grid_item.dart';

class ProductGridList extends StatelessWidget {
  final List<DashboardProduct> products;
  final bool isLoading;
  final void Function(DashboardProduct) onTap;
  final String emptyMessage;

  const ProductGridList({
    super.key,
    required this.products,
    required this.isLoading,
    required this.onTap,
    this.emptyMessage = 'No products available.',
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && products.isEmpty) {
      return _buildSkeletonGrid();
    }

    if (products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            emptyMessage,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        int crossAxisCount = 2;
        if (width >= 900) {
          crossAxisCount = 4;
        } else if (width >= 600) {
          crossAxisCount = 3;
        }

        final crossAxisSpacing = 16.0;
        final availableWidth = width - (crossAxisSpacing * (crossAxisCount - 1));
        final tileWidth = availableWidth / crossAxisCount;
        // Provide extra vertical room for text to avoid overflow on dense content.
        final desiredTileHeight = tileWidth / 0.6;
        final childAspectRatio = tileWidth / desiredTileHeight;

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: products.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: 20,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductGridItem(
              imageUrl: product.imageUrl,
              title: product.name,
              subtitle: product.description,
              priceText: product.displayPrice,
              onTap: () => onTap(product),
            );
          },
        );
      },
    );
  }

  Widget _buildSkeletonGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        int crossAxisCount = 2;
        if (width >= 900) {
          crossAxisCount = 4;
        } else if (width >= 600) {
          crossAxisCount = 3;
        }

        final crossAxisSpacing = 16.0;
        final availableWidth = width - (crossAxisSpacing * (crossAxisCount - 1));
        final tileWidth = availableWidth / crossAxisCount;
        final desiredTileHeight = tileWidth / 0.6;
        final childAspectRatio = tileWidth / desiredTileHeight;

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: crossAxisCount * 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: 20,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 12,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 12,
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
