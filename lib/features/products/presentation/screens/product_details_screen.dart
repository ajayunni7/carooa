import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/features/cart/controller/cart_controller.dart';
import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/checkout/controller/checkout_source_provider.dart';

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
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final Product product;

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

      // Set initial size and width if available
      if (widget.product.sizes.isNotEmpty) {
        ref
            .read(productDetailsProvider.notifier)
            .selectSize(widget.product.sizes.first);
      }
      if (widget.product.widths.isNotEmpty) {
        ref
            .read(productDetailsProvider.notifier)
            .selectWidth(widget.product.widths.first);
      }

      // Force fetch cart data to ensure accurate isInCart check
      ref.read(cartControllerProvider.notifier).fetchCartData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productDetailsProvider);
    final controller = ref.read(productDetailsProvider.notifier);
    final reviewState = ref.watch(reviewControllerProvider(widget.product.id));
    //final wishlistState = ref.watch(wishlistControllerProvider);
    final wishlistController = ref.read(wishlistControllerProvider.notifier);
    final isInWishlist = wishlistController.isInWishlist(widget.product);

    final cartState = ref.watch(cartControllerProvider);
    //final cartController = ref.read(cartControllerProvider.notifier);
    final isInCart = cartState.items.any(
      (item) => item.product.id == widget.product.id,
    );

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
                      color: AppColors.bgColor,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Size Selector
                          if (widget.product.sizes.isNotEmpty) ...[
                            const Text(
                              "Size (Diameter)",
                              style: AppTextStyles.csubblack,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 10,
                              children:
                                  widget.product.sizes.map((size) {
                                    final isSelected =
                                        state.selectedSize == size;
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
                            const SizedBox(height: 10),
                          ],

                          // Width Selector
                          if (widget.product.widths.isNotEmpty) ...[
                            const Text("Width", style: AppTextStyles.csubblack),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 10,
                              children:
                                  widget.product.widths.map((width) {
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
                            const SizedBox(height: 20),
                          ],

                          // Quantity Selector
                          const Text("Quantity", style: AppTextStyles.csubblack),
                          const SizedBox(height: 8),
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

                              const Text(
                                'Shipping & Returns',
                                style: AppTextStyles.csubblack,
                              ),
                              SizedBox(height: SizeConfig.width(10)),
                              const Text(
                                'Free standard shipping and free 60-day returns',
                              ),
                              SizedBox(height: SizeConfig.width(30)),

                              // Suggested Products Section
                              const Text(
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
                                        return const SizedBox.shrink();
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
                                                context.push(
                                                  '/product-details',
                                                  extra: product,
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
                                                      offset: const Offset(0, 2),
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
                                                            const BorderRadius.vertical(
                                                              top:
                                                                  Radius.circular(
                                                                    12,
                                                                  ),
                                                            ),
                                                        color: Colors.grey[100],
                                                      ),
                                                      child: ClipRRect(
                                                        borderRadius:
                                                            const BorderRadius.vertical(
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
                                                              style: const TextStyle(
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
                                          child: const Center(
                                            child: CircularProgressIndicator(
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                    error: (error, stack) => const SizedBox.shrink(),
                                  );
                                },
                              ),
                              SizedBox(height: SizeConfig.width(30)),

                              const Text('Reviews', style: AppTextStyles.csubblack),
                              SizedBox(height: SizeConfig.width(10)),

                              // You can customize average rating and total count dynamically:
                              if (reviews.isNotEmpty) ...[
                                const Text(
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
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error:
                        (e, _) => Padding(
                          padding: EdgeInsets.all(SizeConfig.width(14)),
                          child: const Text(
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
                    decoration: const BoxDecoration(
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
                    child: const Icon(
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
                        decoration: const BoxDecoration(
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
                        child: const Icon(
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
                        // Check if user is authenticated
                        final authState = ref.read(authProvider);
                        if (!authState.isAuthenticated) {
                          // Show login dialog
                          final shouldLogin = await showDialog<bool>(
                            context: context,
                            barrierDismissible: false,
                            builder: (BuildContext context) {
                              return Dialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                elevation: 0,
                                backgroundColor: Colors.transparent,
                                child: Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 20,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Icon
                                      Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withOpacity(
                                            0.1,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.favorite_border_rounded,
                                          size: 40,
                                          color: AppColors.primary,
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      // Title
                                      Text(
                                        'Save for Later',
                                        style: AppTextStyles.cheading.copyWith(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black87,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),

                                      const SizedBox(height: 12),

                                      // Description
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0,
                                        ),
                                        child: Text(
                                          'Sign in to save items to your wishlist and access them anytime.',
                                          style: AppTextStyles.greybody
                                              .copyWith(
                                                fontSize: 15,
                                                height: 1.4,
                                                color: Colors.grey.shade600,
                                              ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),

                                      const SizedBox(height: 32),

                                      // Buttons
                                      Row(
                                        children: [
                                          // Cancel Button
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed:
                                                  () => Navigator.of(
                                                    context,
                                                  ).pop(false),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor:
                                                    Colors.grey.shade700,
                                                side: BorderSide(
                                                  color: Colors.grey.shade300,
                                                  width: 1.5,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 14,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              child: const Text(
                                                'Not Now',
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),

                                          const SizedBox(width: 12),

                                          // Sign In Button
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () {
                                                Navigator.of(context).pop(true);
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primary,
                                                foregroundColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 14,
                                                    ),
                                                elevation: 0,
                                                shadowColor: Colors.transparent,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              child: const Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.login_rounded,
                                                    size: 18,
                                                  ),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    'Sign In',
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );

                          if (shouldLogin == true && mounted) {
                            context.go('/login');
                          }
                          return;
                        }

                        // User is authenticated, toggle wishlist
                        try {
                          await wishlistController.toggleWishlist(
                            widget.product,
                          );
                        } catch (e) {
                          // Handle any errors
                        }
                      },
                      child: Container(
                        decoration: const BoxDecoration(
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
                bottom: MediaQuery.of(context).padding.bottom > 0 ? 32 : 16,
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
                        // Check if user is authenticated
                        final authState = ref.read(authProvider);
                        if (!authState.isAuthenticated) {
                          // Show login dialog
                          final shouldLogin = await showDialog<bool>(
                            context: context,
                            barrierDismissible: false,
                            builder: (BuildContext context) {
                              return Dialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                elevation: 0,
                                backgroundColor: Colors.transparent,
                                child: Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 20,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Icon
                                      Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withOpacity(
                                            0.1,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.shopping_cart_outlined,
                                          size: 40,
                                          color: AppColors.primary,
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      // Title
                                      Text(
                                        'Sign in to Continue',
                                        style: AppTextStyles.cheading.copyWith(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black87,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),

                                      const SizedBox(height: 12),

                                      // Description
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0,
                                        ),
                                        child: Text(
                                          'Please sign in to proceed with your purchase and enjoy a secure checkout experience.',
                                          style: AppTextStyles.greybody
                                              .copyWith(
                                                fontSize: 15,
                                                height: 1.4,
                                                color: Colors.grey.shade600,
                                              ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),

                                      const SizedBox(height: 32),

                                      // Buttons
                                      Row(
                                        children: [
                                          // Cancel Button
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed:
                                                  () => Navigator.of(
                                                    context,
                                                  ).pop(false),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor:
                                                    Colors.grey.shade700,
                                                side: BorderSide(
                                                  color: Colors.grey.shade300,
                                                  width: 1.5,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 14,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              child: const Text(
                                                'Cancel',
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),

                                          const SizedBox(width: 12),

                                          // Sign In Button
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () {
                                                Navigator.of(context).pop(true);
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primary,
                                                foregroundColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 14,
                                                    ),
                                                elevation: 0,
                                                shadowColor: Colors.transparent,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              child: const Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.login_rounded,
                                                    size: 18,
                                                  ),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    'Sign In',
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );

                          if (shouldLogin == true) {
                            if (mounted) {
                              context.go('/login');
                            }
                          }
                          return;
                        }

                        // 1. Check if size and width are required and selected
                        final needsSize = widget.product.sizes.isNotEmpty;
                        final needsWidth = widget.product.widths.isNotEmpty;

                        if ((needsSize && state.selectedSize.isEmpty) ||
                            (needsWidth && state.selectedWidth.isEmpty)) {
                          Fluttertoast.showToast(
                            msg: "Please select all options",
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.CENTER,
                          );
                          return;
                        }

                        // 2. Ensure we have detailed product data with shipping metadata.
                        final cartService = ref.read(cartServiceProvider);
                        Product productForCheckout = widget.product;
                        try {
                          final detailedProduct =
                              await cartService.fetchProductById(
                            widget.product.id,
                          );
                          if (detailedProduct != null) {
                            productForCheckout = detailedProduct;
                          }
                        } catch (_) {
                          // Ignore failures; fall back to existing product snapshot.
                        }

                        if (productForCheckout.pickupPostcode == null ||
                            productForCheckout.pickupPostcode!.isEmpty) {
                          Fluttertoast.showToast(
                            msg:
                                'Pickup postal code unavailable. Please try again later.',
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.CENTER,
                          );
                          return;
                        }

                        // 3. Create the item for the "Buy Now" flow.
                        final buyNowItem = CartItemState(
                          product: productForCheckout,
                          quantity: state.quantity,
                          selectedSize: state.selectedSize,
                          selectedWidth: state.selectedWidth,
                        );

                        // 4. Set the buyNowItemProvider and navigate.
                        ref.read(buyNowItemProvider.notifier).state =
                            buyNowItem;
                        if (mounted) {
                          context.push('/checkout');
                        }
                      },
                      child: const Text(
                        'Buy Now',
                        style: TextStyle(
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
                        // Check if user is authenticated
                        final authState = ref.read(authProvider);
                        if (!authState.isAuthenticated) {
                          // Show login dialog
                          await await showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (BuildContext context) {
                              return Dialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                elevation: 0,
                                backgroundColor: Colors.transparent,
                                child: Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 20,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Icon
                                      Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withOpacity(
                                            0.1,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.shopping_bag_outlined,
                                          size: 40,
                                          color: AppColors.primary,
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      // Title
                                      Text(
                                        'Sign in Required',
                                        style: AppTextStyles.cheading.copyWith(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black87,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),

                                      const SizedBox(height: 12),

                                      // Description
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8.0,
                                        ),
                                        child: Text(
                                          'Please sign in to add items to your bag and enjoy a personalized shopping experience.',
                                          style: AppTextStyles.greybody
                                              .copyWith(
                                                fontSize: 15,
                                                height: 1.4,
                                                color: Colors.grey.shade600,
                                              ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),

                                      const SizedBox(height: 32),

                                      // Buttons
                                      Row(
                                        children: [
                                          // Cancel Button
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed:
                                                  () =>
                                                      Navigator.of(
                                                        context,
                                                      ).pop(),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor:
                                                    Colors.grey.shade700,
                                                side: BorderSide(
                                                  color: Colors.grey.shade300,
                                                  width: 1.5,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 14,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              child: const Text(
                                                'Cancel',
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),

                                          const SizedBox(width: 12),

                                          // Sign In Button
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                                context.go('/login');
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.primary,
                                                foregroundColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 14,
                                                    ),
                                                elevation: 0,
                                                shadowColor: Colors.transparent,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              child: const Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.login_rounded,
                                                    size: 18,
                                                  ),
                                                  SizedBox(width: 8),
                                                  Text(
                                                    'Sign In',
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                          return;
                        }

                        if (isInCart) {
                          context.go('/cart');
                        } else {
                          final needsSize = widget.product.sizes.isNotEmpty;
                          final needsWidth = widget.product.widths.isNotEmpty;

                          if ((needsSize && state.selectedSize.isEmpty) ||
                              (needsWidth && state.selectedWidth.isEmpty)) {
                            Fluttertoast.showToast(
                              msg: "Please select all options",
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
                            // Handle any errors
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
