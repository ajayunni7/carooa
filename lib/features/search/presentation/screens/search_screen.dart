import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/search/controller/search_controller.dart';
import 'package:caracess/features/search/presentation/widgets/filter_bar.dart';
import 'package:caracess/features/search/presentation/widgets/product_tile.dart';
import 'package:caracess/features/search/presentation/widgets/search_bar.dart';
import 'package:caracess/features/search/presentation/widgets/vertical_category_item.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/features/home/controller/categories_controller.dart';
import 'package:go_router/go_router.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController queryController = TextEditingController();
  bool hasSearched = false;

  @override
  void initState() {
    super.initState();
    // Load categories when search screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(categoriesControllerProvider).categories.isEmpty) {
        ref.read(categoriesControllerProvider.notifier).getCategories();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchControllerProvider);
    final searchController = ref.read(searchControllerProvider.notifier);
    final categoriesState = ref.watch(categoriesControllerProvider);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: SizeConfig.width(30)),
            SearchBarWidget(
              controller: queryController,
              onSearch: (query) {
                searchController.search(query);
                setState(() {
                  hasSearched = true;
                });
              },
              onChanged: (_) {
                setState(() {});
              },
            ),
            SizedBox(height: SizeConfig.width(10)),
            const Text('Shop by Categories', style: AppTextStyles.heading),
            SizedBox(height: SizeConfig.width(10)),

            /// ⬇️ Main body area
            Expanded(
              child: Builder(
                builder: (context) {
                  // Show search results when user has searched
                  if (searchState.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (hasSearched) {
                    // Show filter bar and results (even if empty) when user has searched
                    return Column(
                      children: [
                        const FilterBar(),
                        Expanded(
                          child:
                              searchState.results.isNotEmpty
                                  ? RefreshIndicator(
                                    color: AppColors.primary,
                                    onRefresh: () async {
                                      // Refresh search results
                                      await searchController.refreshSearch();
                                    },
                                    child: GridView.builder(
                                      itemCount: searchState.results.length,
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 2,
                                            mainAxisSpacing: 12,
                                            crossAxisSpacing: 12,
                                            childAspectRatio: 0.75,
                                          ),
                                      itemBuilder: (context, index) {
                                        final product =
                                            searchState.results[index];
                                        return ProductTile(product: product);
                                      },
                                    ),
                                  )
                                  : RefreshIndicator(
                                    color: AppColors.primary,
                                    onRefresh: () async {
                                      // Refresh search results
                                      await searchController.refreshSearch();
                                    },
                                    child: SingleChildScrollView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      child: Container(
                                        height:
                                            MediaQuery.of(context).size.height *
                                            0.6,
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Image.asset(
                                                'assets/images/yellows.png',
                                                height: 120,
                                              ),
                                              SizedBox(
                                                height: SizeConfig.width(10),
                                              ),
                                              const Text(
                                                "No products found matching your filters.",
                                                style: AppTextStyles.medium,
                                                textAlign: TextAlign.center,
                                              ),
                                              SizedBox(
                                                height: SizeConfig.width(10),
                                              ),
                                              ElevatedButton(
                                                onPressed: () {
                                                  searchController
                                                      .clearFilters();
                                                },
                                                child: const Text(
                                                  'Clear Filters',
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                        ),
                      ],
                    );
                  } else if (searchState.error != null) {
                    return Center(child: Text(searchState.error!));
                  } else {
                    // Default view with dynamic categories
                    return _buildCategoriesView(categoriesState);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesView(CategoriesState categoriesState) {
    // Show loading indicator
    if (categoriesState.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: SizeConfig.width(16)),
            Text(
              'Loading categories...',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    // Show error state
    if (categoriesState.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            SizedBox(height: SizeConfig.width(16)),
            const Text(
              'Failed to load categories',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            SizedBox(height: SizeConfig.width(8)),
            Text(
              categoriesState.error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            SizedBox(height: SizeConfig.width(16)),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                ref.read(categoriesControllerProvider.notifier).getCategories();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    // Show categories from API
    final availableCategories =
        categoriesState.categories
            .where((category) => category.available)
            .toList();

    if (availableCategories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.category_outlined, size: 48, color: Colors.grey),
            SizedBox(height: SizeConfig.width(16)),
            Text(
              'No categories available',
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        await ref
            .read(categoriesControllerProvider.notifier)
            .refreshCategories();
      },
      child: ListView.separated(
        itemCount: availableCategories.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final category = availableCategories[index];
          return VerticalCategoryItem(
            label: category.name,
            imagePath:
                category.image ?? _getDefaultCategoryImage(category.name),
            onTap: () {
              print('Tapped ${category.name} (ID: ${category.id})');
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

  @override
  void dispose() {
    queryController.dispose();
    super.dispose();
  }
}
