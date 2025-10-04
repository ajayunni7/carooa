import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/home/presentation/widgets/category_items.dart';

import 'package:caracess/features/home/presentation/widgets/h_product_list.dart';
import 'package:caracess/features/home/presentation/widgets/home_carousel.dart';
import 'package:caracess/features/home/presentation/widgets/product_list_grid.dart';
import 'package:caracess/features/home/presentation/widgets/deals_for_you_list.dart';
import 'package:caracess/features/home/controller/dashboard_controller.dart';
import 'package:caracess/features/home/data/model/dashboard_model.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
import 'package:caracess/features/home/controller/categories_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load categories when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(categoriesControllerProvider.notifier).getCategories();
      ref.read(dashboardControllerProvider.notifier).loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final auth = ref.watch(authProvider);
    final categoriesState = ref.watch(categoriesControllerProvider);
    final dashboardState = ref.watch(dashboardControllerProvider);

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
                child: Container(
                  //FirstPortion
                  padding: EdgeInsets.symmetric(
                    horizontal: SizeConfig.width(16),
                    vertical: SizeConfig.width(16),
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (auth.isAuthenticated) {
                                context.push('/profile-screen');
                              } else {
                                context.push('/login');
                              }
                            },
                            child: Icon(
                              color: AppColors.primary,
                              PhosphorIcons.user(),
                            ),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => context.push('/wishlist'),
                                child: Icon(
                                  color: AppColors.primary,
                                  PhosphorIcons.heart(),
                                ),
                              ),
                              SizedBox(width: SizeConfig.width(8)),
                              GestureDetector(
                                onTap: () => context.push('/notification'),
                                child: PhosphorIcon(
                                  color: AppColors.primary,
                                  PhosphorIcons.bell(),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: SizeConfig.width(20)),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text('Categories', style: AppTextStyles.heading),
                        ],
                      ),
                      SizedBox(height: SizeConfig.width(10)),
                      _buildCategoriesSection(categoriesState),
                      SizedBox(height: SizeConfig.width(10)),
                      const HomeCarousel(),
                    ],
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Deals For You', style: AppTextStyles.heading),
                    GestureDetector(
                      onTap: () {
                        context.push('/products');
                      },
                      child: const Text(
                        'See All',
                        style: AppTextStyles.headingp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              DealsForYouList(
                products: dashboardState.sections.dealsForYou,
                isLoading: dashboardState.isLoading,
                onAdd: _handleAddProduct,
                onTap: _handleGoToProduct,
              ),
              SizedBox(height: SizeConfig.width(10)),
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Best Sellers & Top Rated',
                      style: AppTextStyles.heading,
                    ),
                    GestureDetector(
                      onTap: () {
                        context.push('/products');
                      },
                      child: const Text(
                        'See All',
                        style: AppTextStyles.headingp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: SizeConfig.width(14),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    color: AppColors.bgColor,
                    child: HProductList(
                      products:
                          dashboardState.sections.bestSellersTopRated,
                      isLoading: dashboardState.isLoading,
                      onTap: _handleGoToProduct,
                      emptyMessage:
                          'No top-rated products available right now.',
                    ),
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('New Products', style: AppTextStyles.heading),
                    GestureDetector(
                      onTap: () {
                        context.push('/products');
                      },
                      child: const Text(
                        'See All',
                        style: AppTextStyles.headingp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: SizeConfig.width(14),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    color: AppColors.bgColor,
                    child: ProductGridList(
                      products: dashboardState.sections.newProducts,
                      isLoading: dashboardState.isLoading,
                      onTap: _handleGoToProduct,
                      emptyMessage: 'No new products available.',
                    ),
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              if (auth.isAuthenticated) ...[
                Padding(
                  padding: EdgeInsets.only(
                    left: SizeConfig.width(14),
                    right: SizeConfig.width(14),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Smart Picks For Your Garage',
                        style: AppTextStyles.heading,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: SizeConfig.width(10)),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: SizeConfig.width(14),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      color: AppColors.bgColor,
                      child: ProductGridList(
                        products: dashboardState.sections.picksForYou,
                        isLoading: dashboardState.isLoading,
                        onTap: _handleGoToProduct,
                        emptyMessage:
                            'Save a vehicle in your garage to unlock smart picks.',
                      ),
                    ),
                  ),
                ),
                SizedBox(height: SizeConfig.width(10)),
              ],
              Padding(
                padding: EdgeInsets.only(
                  left: SizeConfig.width(14),
                  right: SizeConfig.width(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Big Savings', style: AppTextStyles.heading),
                    GestureDetector(
                      onTap: () {
                        context.push('/products');
                      },
                      child: const Text(
                        'See All',
                        style: AppTextStyles.headingp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: SizeConfig.width(14),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    color: AppColors.bgColor,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: DealsForYouList(
                      products: dashboardState.sections.bigSavings,
                      isLoading: dashboardState.isLoading,
                      onAdd: _handleAddProduct,
                      onTap: _handleGoToProduct,
                    ),
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.width(20)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesSection(CategoriesState categoriesState) {
    // Show loading indicator
    if (categoriesState.isLoading) {
      return SizedBox(
        height: SizeConfig.width(90),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          itemBuilder: (context, index) {
            return Container(
              margin: EdgeInsets.only(right: SizeConfig.width(12)),
              child: Column(
                children: [
                  Container(
                    width: SizeConfig.width(60),
                    height: SizeConfig.width(60),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: SizeConfig.width(8)),
                  Container(
                    width: SizeConfig.width(60),
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }

    // Show error state
    if (categoriesState.error != null) {
      return SizedBox(
        height: SizeConfig.width(90),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 24, color: Colors.red),
              const SizedBox(height: 4),
              const Text(
                'Failed to load categories',
                style: TextStyle(fontSize: 12, color: Colors.red),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  ref
                      .read(categoriesControllerProvider.notifier)
                      .getCategories();
                },
                child: const Text(
                  'Retry',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Show categories from API
    final availableCategories =
        categoriesState.categories
            .where((category) => category.available)
            .toList();

    if (availableCategories.isEmpty) {
      return SizedBox(
        height: SizeConfig.width(90),
        child: Center(
          child: Text(
            'No categories available',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ),
      );
    }

    return SizedBox(
      height: SizeConfig.width(90),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: availableCategories.length,
        itemBuilder: (context, index) {
          final category = availableCategories[index];
          return CategoryItem(
            label: category.name,
            imagePath:
                category.image ?? _getDefaultCategoryImage(category.name),
            onTap: () {
              print(
                'Tapped on category: ${category.name} (ID: ${category.id})',
              );
              // Navigate to category products screen
              context.push('/category-products/${category.id}');
            },
          );
        },
      ),
    );
  }

  String _getDefaultCategoryImage(String categoryName) {
    // Map category names to default images based on common category names
    final Map<String, String> categoryImageMap = {
      'interior': 'assets/images/interior.png',
      'exterior': 'assets/images/exterior.png',
      'electronics': 'assets/images/electronics.png',
      'cleaning': 'assets/images/cleaning.png',
      'performance': 'assets/images/perfomance.png',
      'brake': 'assets/images/fbp.png',
      'lighting': 'assets/images/ledhead.png',
      'filter': 'assets/images/af.png',
      'screen': 'assets/images/ts.png',
      'mirror': 'assets/images/mi.png',
      'floor': 'assets/images/awf.png',
    };

    final lowerCaseName = categoryName.toLowerCase();
    for (final entry in categoryImageMap.entries) {
      if (lowerCaseName.contains(entry.key)) {
        return entry.value;
      }
    }

    // Default fallback image
    return 'assets/images/interior.png';
  }

  void _handleAddProduct(DashboardProduct product) {
    _navigateToProduct(product);
  }

  void _handleGoToProduct(DashboardProduct product) {
    _navigateToProduct(product);
  }

  void _navigateToProduct(DashboardProduct product) {
    final productEntity = product.toProduct();
    context.push('/product-details', extra: productEntity);
  }
}
