import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/search/controller/search_controller.dart';
import 'package:caracess/features/search/presentation/widgets/filter_bar.dart';
import 'package:caracess/features/search/presentation/widgets/product_tile.dart';
import 'package:caracess/features/search/presentation/widgets/search_bar.dart';
import 'package:caracess/features/search/presentation/widgets/vertical_category_item.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController queryController = TextEditingController();
  bool hasSearched = false;

  final List<Map<String, String>> categories = const [
    {'label': 'Interior', 'image': 'assets/images/interior.png'},
    {'label': 'Exterior', 'image': 'assets/images/exterior.png'},
    {'label': 'Electronics', 'image': 'assets/images/electronics.png'},
    {'label': 'Cleaning', 'image': 'assets/images/cleaning.png'},
    {'label': 'Performance', 'image': 'assets/images/perfomance.png'},
  ];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchControllerProvider);
    final controller = ref.read(searchControllerProvider.notifier);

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
                controller.search(query);
                setState(() {
                  hasSearched = true;
                });
              },
              onChanged: (_) {
                // This is only needed if you show a "clear" button in the search bar
                setState(() {});
              },
            ),
            SizedBox(height: SizeConfig.width(10)),
            Text('Shop by Categories', style: AppTextStyles.heading),
            SizedBox(height: SizeConfig.width(10)),

            /// ⬇️ Main body area
            Expanded(
              child: Builder(
                builder: (context) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state.results.isNotEmpty) {
                    return Column(
                      children: [
                        const FilterBar(),
                        Expanded(
                          child: GridView.builder(
                            itemCount: state.results.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 0.75,
                                ),
                            itemBuilder: (context, index) {
                              final product = state.results[index];
                              return ProductTile(product: product);
                            },
                          ),
                        ),
                      ],
                    );
                  } else if (state.error != null) {
                    return Center(child: Text(state.error!));
                  } else if (state.results.isEmpty && hasSearched) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset('assets/images/yellows.png', height: 120),
                          SizedBox(height: SizeConfig.width(10)),
                          Text(
                            "Sorry, we couldn't find any matching result for your search.",
                            style: AppTextStyles.medium,
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: SizeConfig.width(10)),
                          ElevatedButton(
                            onPressed: () {
                              queryController.clear();
                              ref
                                  .read(searchControllerProvider.notifier)
                                  .clearResults();
                              setState(() {});
                            },
                            child: const Text('Explore Categories'),
                          ),
                        ],
                      ),
                    );
                  } else {
                    // Default view with categories
                    return ListView.separated(
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return VerticalCategoryItem(
                          label: category['label']!,
                          imagePath: category['image']!,
                          onTap: () => print('Tapped ${category['label']}'),
                        );
                      },
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
