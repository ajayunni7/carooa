import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/features/cart/controller/cart_controller.dart';
import 'package:caracess/features/cart/controller/cart_state.dart';

import 'package:caracess/features/products/controller/product_details_controller.dart';
import 'package:caracess/features/products/controller/product_list_controller.dart';
import 'package:caracess/features/products/controller/review_controllder.dart';
import 'package:caracess/features/products/presentation/widgets/product_carousel.dart';
import 'package:caracess/features/products/presentation/widgets/review_tile.dart';
import 'package:caracess/features/wishlist/controller/wishlist_controller.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final Product product;
  final List<String> sizes = const ['15"', '16"', '17"'];
  final List<String> widths = const ['6.5J', '7J', '7.5J'];

  const ProductDetailsScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  @override
  void initState() {
    super.initState();
    // Reset the product details state and fetch cart data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(productDetailsProvider.notifier).resetState();
      // Force fetch cart data to ensure accurate isInCart check
      print('🔄 Product Details - Force fetching cart data on init');
      ref.read(cartControllerProvider.notifier).fetchCartData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productDetailsProvider);
    final controller = ref.read(productDetailsProvider.notifier);
    final reviewState = ref.watch(reviewControllerProvider(widget.product.id));
    final wishlistState = ref.watch(wishlistControllerProvider);
    final wishlistController = ref.read(wishlistControllerProvider.notifier);
    final isInWishlist = wishlistController.isInWishlist(widget.product);

    // Debug: Print wishlist state changes
    print('❤️ Product Details - Wishlist Status: ${wishlistState.status}');
    print(
      '❤️ Product Details - Wishlist Items Count: ${wishlistState.items.length}',
    );
    print('❤️ Product Details - Is in Wishlist: $isInWishlist');
    final cartState = ref.watch(cartControllerProvider);
    final cartController = ref.read(cartControllerProvider.notifier);
    final isInCart = cartController.isInCart(widget.product);

    // Debug: Print cart state changes
    print('🛒 Product Details - Cart Status: ${cartState.status}');
    print('🛒 Product Details - Cart Items: ${cartState.items.length}');
    print('🛒 Product Details - Is ${widget.product.name} in cart: $isInCart');

    // Force rebuild when cart state changes
    if (cartState.status == CartStatus.loaded) {
      print(
        '🛒 Product Details - Cart loaded, checking for product: ${widget.product.name}',
      );
      for (var item in cartState.items) {
        print('🛒 Cart item: ${item.product.name} (ID: ${item.product.id})');
      }
    }

    SizeConfig.init(context);
    return Scaffold(
      body: Stack(
        children: [
          // Main scrollable content
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Add top padding to account for fixed buttons
                  SizedBox(height: SizeConfig.width(120)),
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
                              widget.product.image ??
                                  'https://via.placeholder.com/150',
                            ],
                          ),
                          SizedBox(height: SizeConfig.width(10)),
                          Text(
                            widget.product.name,
                            style: AppTextStyles.heading,
                          ),
                          Text(
                            'Price: ₹${widget.product.price}',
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
                          Text(
                            "Size (Diameter)",
                            style: AppTextStyles.csubblack,
                          ),
                          SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            children:
                                widget.sizes.map((size) {
                                  final isSelected = state.selectedSize == size;
                                  return ChoiceChip(
                                    label: Text(size),
                                    selected: isSelected,
                                    onSelected:
                                        (_) => controller.selectSize(size),
                                    selectedColor: AppColors.primary,
                                    backgroundColor: Colors.grey[200],
                                    labelStyle: TextStyle(
                                      color:
                                          isSelected
                                              ? Colors.white
                                              : Colors.black,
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
                                widget.widths.map((width) {
                                  final isSelected =
                                      state.selectedWidth == width;
                                  return ChoiceChip(
                                    label: Text(width),
                                    selected: isSelected,
                                    onSelected:
                                        (_) => controller.selectWidth(width),
                                    selectedColor: AppColors.primary,
                                    backgroundColor: Colors.grey[200],
                                    labelStyle: TextStyle(
                                      color:
                                          isSelected
                                              ? Colors.white
                                              : Colors.black,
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
                                widget.product.description,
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
                              SizedBox(height: SizeConfig.width(30)),

                              // Suggested Products Section
                              Text(
                                'You might also like',
                                style: AppTextStyles.csubblack,
                              ),
                              SizedBox(height: SizeConfig.width(15)),

                              // Horizontal scrollable suggested products
                              Consumer(
                                builder: (context, ref, child) {
                                  final productsAsync = ref.watch(
                                    productListControllerProvider,
                                  );

                                  return productsAsync.when(
                                    data: (products) {
                                      // Filter out current product and take first 5
                                      final suggestedProducts =
                                          products
                                              .where(
                                                (p) =>
                                                    p.id != widget.product.id,
                                              )
                                              .take(5)
                                              .toList();

                                      if (suggestedProducts.isEmpty) {
                                        return SizedBox.shrink();
                                      }

                                      return SizedBox(
                                        height: SizeConfig.width(200),
                                        child: ListView.separated(
                                          scrollDirection: Axis.horizontal,
                                          itemCount: suggestedProducts.length,
                                          separatorBuilder:
                                              (context, index) => SizedBox(
                                                width: SizeConfig.width(12),
                                              ),
                                          itemBuilder: (context, index) {
                                            final product =
                                                suggestedProducts[index];
                                            return GestureDetector(
                                              onTap: () {
                                                // Navigate to product details
                                                context.go(
                                                  '/product/${product.id}',
                                                );
                                              },
                                              child: Container(
                                                width: SizeConfig.width(140),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black
                                                          .withOpacity(0.1),
                                                      blurRadius: 8,
                                                      offset: Offset(0, 2),
                                                    ),
                                                  ],
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    // Product Image
                                                    Container(
                                                      height: SizeConfig.width(
                                                        100,
                                                      ),
                                                      width: double.infinity,
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.vertical(
                                                              top:
                                                                  Radius.circular(
                                                                    12,
                                                                  ),
                                                            ),
                                                        color: Colors.grey[100],
                                                      ),
                                                      child: ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.vertical(
                                                              top:
                                                                  Radius.circular(
                                                                    12,
                                                                  ),
                                                            ),
                                                        child:
                                                            (product.image?.isNotEmpty ??
                                                                        false) &&
                                                                    Uri.tryParse(
                                                                          product
                                                                              .image!,
                                                                        )?.hasAbsolutePath ==
                                                                        true
                                                                ? Image.network(
                                                                  product
                                                                      .image!,
                                                                  fit:
                                                                      BoxFit
                                                                          .cover,
                                                                  errorBuilder: (
                                                                    context,
                                                                    error,
                                                                    stackTrace,
                                                                  ) {
                                                                    return Container(
                                                                      color:
                                                                          Colors
                                                                              .grey[200],
                                                                      child: Icon(
                                                                        Icons
                                                                            .image_not_supported,
                                                                        color:
                                                                            Colors.grey[400],
                                                                        size:
                                                                            30,
                                                                      ),
                                                                    );
                                                                  },
                                                                )
                                                                : Container(
                                                                  color:
                                                                      Colors
                                                                          .grey[200],
                                                                  child: Icon(
                                                                    Icons
                                                                        .image_not_supported,
                                                                    color:
                                                                        Colors
                                                                            .grey[400],
                                                                    size: 30,
                                                                  ),
                                                                ),
                                                      ),
                                                    ),

                                                    // Product Details
                                                    Expanded(
                                                      child: Padding(
                                                        padding: EdgeInsets.all(
                                                          SizeConfig.width(8),
                                                        ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            // Product Name
                                                            Text(
                                                              product.name,
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                color:
                                                                    Colors
                                                                        .grey[700],
                                                              ),
                                                              maxLines: 2,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),

                                                            // Price
                                                            Text(
                                                              '₹${product.price}',
                                                              style: TextStyle(
                                                                fontSize: 16,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color:
                                                                    AppColors
                                                                        .primary,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      );
                                    },
                                    loading:
                                        () => SizedBox(
                                          height: SizeConfig.width(200),
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                    error: (error, stack) => SizedBox.shrink(),
                                  );
                                },
                              ),
                              SizedBox(height: SizeConfig.width(30)),

                              Text('Reviews', style: AppTextStyles.csubblack),
                              SizedBox(height: SizeConfig.width(10)),

                              // You can customize average rating and total count dynamically:
                              if (reviews.isNotEmpty) ...[
                                Text(
                                  '4.5 Ratings',
                                  style: AppTextStyles.medium,
                                ),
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

                  // Add bottom padding to account for fixed "Add to Bag" button
                  SizedBox(height: SizeConfig.width(100)),
                ],
              ),
            ),
          ),

          // Fixed navigation buttons at the top
          Positioned(
            top: SizeConfig.width(60),
            left: SizeConfig.width(14),
            right: SizeConfig.width(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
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
                Row(
                  children: [
                    // Cart Icon
                    GestureDetector(
                      onTap: () {
                        context.go('/cart');
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        height: SizeConfig.width(40),
                        width: SizeConfig.width(40),
                        child: Icon(
                          Icons.shopping_cart_outlined,
                          color: Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                    SizedBox(width: SizeConfig.width(12)),
                    // Wishlist Heart Icon
                    GestureDetector(
                      onTap: () async {
                        try {
                          await wishlistController.toggleWishlist(
                            widget.product,
                          );
                        } catch (e) {
                          // Error handling with snackbar
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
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
              ],
            ),
          ),

          // Fixed action buttons at the bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16).copyWith(
                top: 16,
                bottom:
                    MediaQuery.of(context).padding.bottom > 0 ? 32 : 16,
              ),
              child: Row(
                children: [
                  // Buy Now Button
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[300],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 24,
                        ),
                      ),
                      onPressed: () async {
                        // 1. Check if size and width are selected
                        if (state.selectedSize.isEmpty ||
                            state.selectedWidth.isEmpty) {
                          Fluttertoast.showToast(
                            msg: "Please select size and width",
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.CENTER,
                          );
                          return;
                        }

                        // 2. Check if the product is already in the cart
                        final isProductInCart =
                            cartController.isInCart(widget.product);

                        // 3. If not in cart, add it
                        if (!isProductInCart) {
                          try {
                            await ref
                                .read(cartControllerProvider.notifier)
                                .addProductToCart(
                                  widget.product,
                                  state.quantity,
                                  state.selectedSize,
                                  state.selectedWidth,
                                );
                          } catch (e) {
                            print(
                                '❌ Failed to add to cart for Buy Now: ${e.toString()}');
                            // Optionally show a toast or snackbar on failure
                            return; // Stop if adding to cart fails
                          }
                        }

                        // 4. Navigate to checkout
                        context.go('/checkout');
                      },
                      child: Text(
                        'Buy at ₹${widget.product.price}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Add to Bag / View in Cart Button
                  Expanded(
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
                      onPressed: () async {
                        if (isInCart) {
                          context.go('/cart');
                        } else {
                          if (state.selectedSize.isEmpty ||
                              state.selectedWidth.isEmpty) {
                            Fluttertoast.showToast(
                              msg: "Please select size and width",
                              toastLength: Toast.LENGTH_SHORT,
                              gravity: ToastGravity.CENTER,
                            );
                            return;
                          }
                          try {
                            await ref
                                .read(cartControllerProvider.notifier)
                                .addProductToCart(
                                  widget.product,
                                  state.quantity,
                                  state.selectedSize,
                                  state.selectedWidth,
                                );
                          } catch (e) {
                            print(
                                '❌ Failed to add to cart: ${e.toString()}');
                          }
                        }
                      },
                      child: Text(
                        isInCart ? 'View in Cart' : 'Add to Bag',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
