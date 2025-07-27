import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/features/wishlist/controller/wishlist_controller.dart';
import 'package:caracess/features/search/presentation/widgets/product_tile.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: SizeConfig.width(14),
            right: SizeConfig.width(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: SizeConfig.width(20)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                  height: SizeConfig.width(40),
                  width: SizeConfig.width(40),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    size: 20,
                    color: Colors.black,
                  ),
                ),
              ),
              wishlist.items.isEmpty
                  ? Expanded(
                    child: const Center(child: Text('Your wishlist is empty')),
                  )
                  : Expanded(
                    child: GridView.builder(
                      itemCount: wishlist.items.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.75,
                          ),
                      padding: const EdgeInsets.all(16),
                      itemBuilder: (context, index) {
                        final product = wishlist.items[index];
                        return ProductTile(product: product);
                      },
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
