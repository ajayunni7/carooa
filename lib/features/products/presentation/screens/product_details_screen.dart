import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/features/cart/controller/cart_controller.dart';
import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/products/controller/product_details_controller.dart';
import 'package:caracess/features/products/controller/review_controllder.dart';
import 'package:caracess/features/products/presentation/widgets/product_carousel.dart';
import 'package:caracess/features/products/presentation/widgets/review_tile.dart';
import 'package:caracess/features/wishlist/controller/wishlist_controller.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductDetailsScreen extends ConsumerWidget {
  final Product product;
  final List<String> sizes = const ['15"', '16"', '17"'];
  final List<String> widths = const ['6.5J', '7J', '7.5J'];

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(productDetailsProvider);
    final controller = ref.read(productDetailsProvider.notifier);
    final wishlistState = ref.watch(wishlistControllerProvider);
    final reviewState = ref.watch(reviewControllerProvider(product.id));
    final wishlistController = ref.read(wishlistControllerProvider.notifier);
    final isInWishlist = wishlistController.isInWishlist(product);

    SizeConfig.init(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: SizeConfig.width(20)),
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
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
                    GestureDetector(
                      // onTap: () => wishlistController.toggleWishlist(product),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                        height: SizeConfig.width(40),
                        width: SizeConfig.width(40),
                        child: Icon(
                          isInWishlist
                              ? Icons.favorite
                              : Icons.favorite_border_outlined,
                          color:
                              isInWishlist ? AppColors.primary : Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: SizeConfig.width(14)),
                child: Container(
                  height: SizeConfig.width(280),
                  color: AppColors.bgColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductImageCarousel(
                        imageUrls: [
                          product.image ?? 'https://via.placeholder.com/150',
                        ],
                      ),
                      SizedBox(height: SizeConfig.width(10)),
                      Text(product.name, style: AppTextStyles.heading),
                      Text(
                        'Price: ₹${product.price}',
                        style: AppTextStyles.headingp,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Container(
                  height: SizeConfig.width(250),
                  color: AppColors.bgColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Size Selector
                      Text("Size (Diameter)", style: AppTextStyles.csubblack),
                      SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        children:
                            sizes.map((size) {
                              final isSelected = state.selectedSize == size;
                              return ChoiceChip(
                                label: Text(size),
                                selected: isSelected,
                                onSelected: (_) => controller.selectSize(size),
                                selectedColor: AppColors.primary,
                                backgroundColor: Colors.grey[200],
                                labelStyle: TextStyle(
                                  color:
                                      isSelected ? Colors.white : Colors.black,
                                ),
                              );
                            }).toList(),
                      ),
                      SizedBox(height: 10),

                      // Width Selector
                      Text("Width", style: AppTextStyles.csubblack),
                      SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        children:
                            widths.map((width) {
                              final isSelected = state.selectedWidth == width;
                              return ChoiceChip(
                                label: Text(width),
                                selected: isSelected,
                                onSelected:
                                    (_) => controller.selectWidth(width),
                                selectedColor: AppColors.primary,
                                backgroundColor: Colors.grey[200],
                                labelStyle: TextStyle(
                                  color:
                                      isSelected ? Colors.white : Colors.black,
                                ),
                              );
                            }).toList(),
                      ),
                      SizedBox(height: 20),

                      // Quantity Selector
                      Text("Quantity", style: AppTextStyles.csubblack),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          IconButton(
                            onPressed: controller.decreaseQuantity,
                            icon: const Icon(
                              Icons.remove,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            state.quantity.toString(),
                            style: AppTextStyles.csubblack,
                          ),
                          IconButton(
                            onPressed: controller.increaseQuantity,
                            icon: const Icon(
                              Icons.add,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      //add
                    ],
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.width(20)),
              reviewState.when(
                data:
                    (reviews) => Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: SizeConfig.width(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.description,
                            style: AppTextStyles.greybody,
                          ),
                          SizedBox(height: SizeConfig.width(20)),

                          Text(
                            'Shipping & Returns',
                            style: AppTextStyles.csubblack,
                          ),
                          SizedBox(height: SizeConfig.width(10)),
                          Text(
                            'Free standard shipping and free 60-day returns',
                          ),
                          SizedBox(height: SizeConfig.width(20)),

                          Text('Reviews', style: AppTextStyles.csubblack),
                          SizedBox(height: SizeConfig.width(10)),

                          // You can customize average rating and total count dynamically:
                          if (reviews.isNotEmpty) ...[
                            Text('4.5 Ratings', style: AppTextStyles.medium),
                            SizedBox(height: SizeConfig.width(10)),
                            Text('${reviews.length} Reviews'),
                            SizedBox(height: SizeConfig.width(10)),
                          ],

                          // Render each review
                          ...reviews.map(
                            (review) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ReviewTile(
                                  name: review.user,
                                  avatarAssetPath:
                                      'assets/icons/profile.png', // Placeholder avatar
                                  rating: review.rating,
                                ),
                                SizedBox(height: SizeConfig.width(10)),
                                Text(
                                  review.comment.length > 25
                                      ? review.comment.substring(0, 25)
                                      : review.comment,
                                  style: AppTextStyles.csubblack,
                                ),
                                Text(
                                  review.comment,
                                  style: AppTextStyles.greybody,
                                ),
                                SizedBox(height: SizeConfig.width(20)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                loading: () => Center(child: CircularProgressIndicator()),
                error:
                    (e, _) => Padding(
                      padding: EdgeInsets.all(SizeConfig.width(14)),
                      child: Text(
                        'Failed to load reviews',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
              ),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(40),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 24,
                    ),
                  ),
                  onPressed: () {
                    // ref
                    //     .read(cartControllerProvider.notifier)
                    //     .addToCart(
                    //       CartItem(
                    //         product: product,
                    //         selectedSize: state.selectedSize,
                    //         selectedWidth: state.selectedWidth,
                    //         quantity: state.quantity,
                    //       ),
                    //     );
                    // ScaffoldMessenger.of(context).showSnackBar(
                    //   const SnackBar(content: Text('Added to cart')),
                    // );
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹${product.price}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      const Text(
                        'Add to Bag',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
