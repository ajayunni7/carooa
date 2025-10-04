import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/home/data/model/dashboard_model.dart';
import 'package:flutter/material.dart';
import 'deal_product_card.dart';

class DealsForYouList extends StatelessWidget {
  final List<DashboardProduct> products;
  final bool isLoading;
  final void Function(DashboardProduct) onAdd;
  final void Function(DashboardProduct) onTap;

  const DealsForYouList({
    super.key,
    required this.products,
    required this.isLoading,
    required this.onAdd,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final listHeight = SizeConfig.width(300);

    if (isLoading) {
      return SizedBox(
        height: listHeight,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          itemBuilder: (_, __) => const _SkeletonCard(),
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemCount: 3,
        ),
      );
    }

    if (products.isEmpty) {
      return SizedBox(
        height: SizeConfig.width(180),
        child: const Center(child: Text('No deals available right now.')),
      );
    }

    return SizedBox(
      height: listHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final product = products[index];
          return DealProductCard(
            imageUrl: product.imageUrl,
            title: product.name,
            subtitle: product.description,
            priceText: product.displayPrice,
            onAdd: () => onAdd(product),
            onTap: () => onTap(product),
          );
        },
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: SizeConfig.width(150),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 12,
                  width: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
