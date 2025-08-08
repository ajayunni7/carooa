import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/products/presentation/screens/product_details_screen.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/features/wishlist/controller/wishlist_controller.dart';
import 'package:caracess/features/wishlist/controller/wishlist_state.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';

class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});

  @override
  ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasInitialized) {
        _hasInitialized = true;
        _loadWishlistData();
      }
    });
  }

  void _loadWishlistData() {
    final authState = ref.read(authProvider);
    if (authState.isAuthenticated) {
      ref.read(wishlistControllerProvider.notifier).fetchWishlistData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final wishlistState = ref.watch(wishlistControllerProvider);
    final wishlistController = ref.read(wishlistControllerProvider.notifier);
    final authState = ref.watch(authProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: SizeConfig.width(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: SizeConfig.width(20)),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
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
                  SizedBox(width: SizeConfig.width(100)),
                  Text('Wishlist', style: AppTextStyles.csubblack),
                  const Spacer(),
                  if (wishlistState.status == WishlistStatus.loaded &&
                      authState.isAuthenticated)
                    IconButton(
                      onPressed: () => wishlistController.fetchWishlistData(),
                      icon: const Icon(Icons.refresh),
                    ),
                ],
              ),
              SizedBox(height: SizeConfig.width(20)),

              // Loading state
              if (wishlistState.status == WishlistStatus.initial ||
                  wishlistState.isLoading)
                const Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Loading wishlist...',
                          style: AppTextStyles.medium,
                        ),
                      ],
                    ),
                  ),
                )
              // Error state
              else if (wishlistState.status == WishlistStatus.error)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading wishlist',
                          style: AppTextStyles.medium.copyWith(
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          wishlistState.errorMessage?.contains(
                                    'No authentication token',
                                  ) ==
                                  true
                              ? 'Please login to view your wishlist'
                              : wishlistState.errorMessage ?? 'Unknown error',
                          style: AppTextStyles.greybody.copyWith(
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        if (authState.isAuthenticated)
                          ElevatedButton(
                            onPressed:
                                () => wishlistController.fetchWishlistData(),
                            child: const Text('Retry'),
                          )
                        else
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/login');
                            },
                            child: const Text('Login'),
                          ),
                      ],
                    ),
                  ),
                )
              // Not authenticated state
              else if (!authState.isAuthenticated)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.lock_outline,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Login Required',
                          style: AppTextStyles.medium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please login to view your wishlist',
                          style: AppTextStyles.greybody.copyWith(
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/login');
                          },
                          child: const Text('Login'),
                        ),
                      ],
                    ),
                  ),
                )
              // Empty state
              else if (wishlistState.status == WishlistStatus.loaded &&
                  wishlistState.items.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.favorite_border,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Your wishlist is empty',
                          style: AppTextStyles.medium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add some products to your wishlist to see them here',
                          style: AppTextStyles.greybody.copyWith(
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              // Wishlist items
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => wishlistController.fetchWishlistData(),
                    child: ListView.separated(
                      itemCount: wishlistState.items.length,
                      separatorBuilder:
                          (_, __) => SizedBox(height: SizeConfig.height(12)),
                      itemBuilder: (context, index) {
                        final product = wishlistState.items[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) =>
                                        ProductDetailsScreen(product: product),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    product.thumbnail,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.image,
                                          color: Colors.grey[600],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.title,
                                        style: AppTextStyles.csubblack,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '₹${product.price}',
                                        style: AppTextStyles.purplebody,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    final shouldRemove = await showDialog<bool>(
                                      context: context,
                                      builder:
                                          (context) => AlertDialog(
                                            title: const Text(
                                              'Remove from Wishlist',
                                            ),
                                            content: Text(
                                              'Remove "${product.title}" from your wishlist?',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed:
                                                    () => Navigator.pop(
                                                      context,
                                                      false,
                                                    ),
                                                child: const Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed:
                                                    () => Navigator.pop(
                                                      context,
                                                      true,
                                                    ),
                                                child: const Text('Remove'),
                                              ),
                                            ],
                                          ),
                                    );
                                    if (shouldRemove == true) {
                                      await ref
                                          .read(
                                            wishlistControllerProvider.notifier,
                                          )
                                          .removeFromWishlist(product);
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.favorite,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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
