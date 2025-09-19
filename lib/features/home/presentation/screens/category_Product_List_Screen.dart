import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:caracess/features/home/controller/categories_controller.dart';
import 'package:caracess/features/search/presentation/widgets/product_tile.dart';
import 'package:caracess/features/home/presentation/widgets/category_filter_bar.dart';
import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:caracess/shared/widgets/optimized_list_view.dart';
import 'package:caracess/features/common/presentation/screens/main_navigation_screen.dart';

class CategoryProductsScreen extends ConsumerStatefulWidget {
  final String categoryId;

  const CategoryProductsScreen({super.key, required this.categoryId});

  @override
  ConsumerState<CategoryProductsScreen> createState() =>
      _CategoryProductsScreenState();
}

class _CategoryProductsScreenState
    extends ConsumerState<CategoryProductsScreen> {
  @override
  void initState() {
    super.initState();
    // Load products when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final categoryId = int.tryParse(widget.categoryId);
      if (categoryId != null) {
        // First ensure we have categories loaded
        if (ref.read(categoriesControllerProvider).categories.isEmpty) {
          ref.read(categoriesControllerProvider.notifier).getCategories();
        }
        // Then load products for this category
        ref
            .read(categoriesControllerProvider.notifier)
            .getProductsByCategory(categoryId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final categoriesState = ref.watch(categoriesControllerProvider);
    final categoryId = int.tryParse(widget.categoryId);

    // Get category name
    final category =
        categoryId != null
            ? ref
                .read(categoriesControllerProvider.notifier)
                .getCategoryById(categoryId)
            : null;

    return MainNavigationScreen(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            category?.name ?? 'Products',
            style: AppTextStyles.heading,
          ),
          backgroundColor: AppColors.bgColor,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.primary),
            onPressed: () => context.pop(),
          ),
          elevation: 0,
          actions: [
            IconButton(
              icon: Icon(Icons.search, color: AppColors.primary),
              onPressed: () {
                // Navigate to search screen
                context.push('/search');
              },
            ),
          ],
        ),
        backgroundColor: AppColors.bgColor,
        body: _buildBody(categoriesState, categoryId),
      ),
    );
  }

  Widget _buildBody(CategoriesState categoriesState, int? categoryId) {
    // Show loading indicator
    if (categoriesState.isLoadingProducts) {
      return const Center(child: CircularProgressIndicator());
    }

    // Show error message
    if (categoriesState.error != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(SizeConfig.width(20)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
              SizedBox(height: SizeConfig.width(16)),
              Text(
                'Oops! Something went wrong',
                style: AppTextStyles.heading.copyWith(
                  color: Colors.red[600],
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: SizeConfig.width(8)),
              Text(
                categoriesState.error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              SizedBox(height: SizeConfig.width(24)),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: SizeConfig.width(24),
                    vertical: SizeConfig.width(12),
                  ),
                ),
                onPressed: () {
                  if (categoryId != null) {
                    ref
                        .read(categoriesControllerProvider.notifier)
                        .getProductsByCategory(categoryId);
                  }
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    // Get products for this category
    final products = categoriesState.categoryProducts;

    // Show empty state
    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(SizeConfig.width(20)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 80,
                color: Colors.grey[400],
              ),
              SizedBox(height: SizeConfig.width(16)),
              Text(
                'No products found',
                style: AppTextStyles.heading.copyWith(
                  color: Colors.grey[600],
                  fontSize: 20,
                ),
              ),
              SizedBox(height: SizeConfig.width(8)),
              Text(
                'This category doesn\'t have any products yet.\nCheck back later!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[500], fontSize: 14),
              ),
              SizedBox(height: SizeConfig.width(24)),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => context.pop(),
                child: const Text('Browse Other Categories'),
              ),
            ],
          ),
        ),
      );
    }

    // Show products grid with filters
    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          if (categoryId != null) {
            await ref
                .read(categoriesControllerProvider.notifier)
                .getProductsByCategory(categoryId);
          }
        },
        child: Column(
          children: [
            // Filter bar
            const CategoryFilterBar(),
            // Products content
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // Category info header
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.1),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.category_outlined,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${products.length} products in ${categoriesState.categories.firstWhere((c) => c.id == categoryId, orElse: () => categoriesState.categories.first).name}',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Products grid
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: OptimizedSliverGrid(
                      itemCount: products.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.75, // Same as ProductListScreen
                          ),
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return ProductTile(product: product);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Clear category products when leaving the screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(categoriesControllerProvider.notifier).clearCategoryProducts();
    });
    super.dispose();
  }
}
