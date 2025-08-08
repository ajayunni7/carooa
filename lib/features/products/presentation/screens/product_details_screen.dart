import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/cart/controller/cart_controller.dart';
import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/products/controller/product_details_controller.dart';
import 'package:caracess/features/products/presentation/widgets/product_carousel.dart';
import 'package:caracess/features/products/presentation/widgets/review_tile.dart';
import 'package:caracess/features/search/data/models/product_model.dart';
import 'package:caracess/features/wishlist/controller/wishlist_controller.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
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
                      onTap: () {
                        if (!ref.read(authProvider).isAuthenticated) {
                          // Show login prompt
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Please login to add items to wishlist',
                              ),
                              action: SnackBarAction(
                                label: 'Login',
                                onPressed: () {
                                  Navigator.pushNamed(context, '/login');
                                },
                              ),
                            ),
                          );
                          return;
                        }

                        if (isInWishlist) {
                          wishlistController.removeFromWishlist(product);
                        } else {
                          wishlistController.addToWishlist(product);
                        }
                      },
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
                      ProductImageCarousel(imageUrls: [product.thumbnail]),
                      SizedBox(height: SizeConfig.width(10)),
                      Text(product.title, style: AppTextStyles.heading),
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
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Elevate your ride with the aggressive styling and performance of the XXR Model 575 wheels. Designed for both street and track use, these lightweight alloy wheels feature a deep concave profile and a multi-spoke design that enhances both aesthetics and aerodynamics. Available in multiple sizes and finishes, the Model 575 ensures a perfect fit for a wide range of vehicles.',
                      style: AppTextStyles.greybody,
                    ),
                    SizedBox(height: SizeConfig.width(20)),
                    Text('Shipping & Returns', style: AppTextStyles.csubblack),
                    SizedBox(height: SizeConfig.width(10)),
                    Text('Free standard shipping and free 60-day returns'),
                    SizedBox(height: SizeConfig.width(20)),
                    Text('Reviews', style: AppTextStyles.csubblack),
                    SizedBox(height: SizeConfig.width(10)),
                    Text('4.5 Ratings', style: AppTextStyles.medium),
                    SizedBox(height: SizeConfig.width(10)),
                    Text('213 Reviews'),
                    SizedBox(height: SizeConfig.width(10)),
                    ReviewTile(
                      name: "Alex Morgan",
                      avatarAssetPath:
                          'assets/icons/profile.png', // or use AssetImage if needed
                      rating: 3,
                    ),
                    SizedBox(height: SizeConfig.width(10)),
                    Text(
                      'Perfect fit and killer looks',
                      style: AppTextStyles.csubblack,
                    ),
                    Text(
                      "Stylish and Lightweight, but Packaging Could Be Better The wheels look amazing and are surprisingly lightweight. Handling feels more responsive now. Only reason I'm giving 4 stars is that one box was slightly damaged during shipping—but thankfully, the wheel was fine.",
                      style: AppTextStyles.greybody,
                    ),
                    SizedBox(height: SizeConfig.width(20)),
                    ReviewTile(
                      name: "joe Rogan",
                      avatarAssetPath:
                          'assets/icons/profile.png', // or use AssetImage if needed
                      rating: 5,
                    ),
                    SizedBox(height: SizeConfig.width(10)),
                    Text(
                      'Stylish and Lightweight',
                      style: AppTextStyles.csubblack,
                    ),
                    Text(
                      "The wheels look amazing and are surprisingly lightweight. Handling feels more responsive now. Only reason I'm giving 4 stars is that one box was slightly damaged during shipping—but thankfully, the wheel was fine.",
                      style: AppTextStyles.greybody,
                    ),
                    SizedBox(height: SizeConfig.width(10)),
                  ],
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
                    ref
                        .read(cartControllerProvider.notifier)
                        .addToCart(
                          CartItemState(
                            product: product,
                            selectedSize: state.selectedSize,
                            selectedWidth: state.selectedWidth,
                            quantity: state.quantity,
                          ),
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Added to cart')),
                    );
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
