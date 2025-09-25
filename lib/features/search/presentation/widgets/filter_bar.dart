import 'package:caracess/features/search/controller/search_controller.dart';
import 'package:caracess/features/search/presentation/widgets/bottomsheets.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FilterBar extends ConsumerWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(searchControllerProvider);
    final controller = ref.read(searchControllerProvider.notifier);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Row(
        children: [
          // ✅ Car Filter
          FilterChip(
            label: Row(
              children: [
                Text(
                  "Choose Your Car",
                  style: TextStyle(
                    color:
                        state.selectedCar.isNotEmpty
                            ? Colors.white
                            : Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color:
                      state.selectedCar.isNotEmpty
                          ? Colors.white
                          : Colors.black,
                ),
              ],
            ),
            onSelected: (_) async {
              final selectedCar = await FilterBottomSheets.toggleCarFilter(
                context,
                initialCar: state.selectedCar,
              );
              if (selectedCar != null) controller.selectCar(selectedCar);
            },
            selected: state.selectedCar.isNotEmpty,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.white,
            side: BorderSide.none,
          ),

          const SizedBox(width: 8),

          // ✅ Category Filter
          FilterChip(
            label: Row(
              children: [
                Text(
                  "Category",
                  style: TextStyle(
                    color:
                        state.selectedCategoryId != null
                            ? Colors.white
                            : Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color:
                      state.selectedCategoryId != null
                          ? Colors.white
                          : Colors.black,
                ),
              ],
            ),
            onSelected: (_) async {
              final selectedCategory =
                  await FilterBottomSheets.openCategoryFilter(
                    context,
                    initialCategoryId: state.selectedCategoryId,
                  );
              // Handle both null (All Categories) and specific category selection
              print(
                '🔍 FilterBar: Selected category from bottom sheet: $selectedCategory',
              );
              print(
                '🔍 FilterBar: Current selectedCategoryId before update: ${state.selectedCategoryId}',
              );
              controller.selectCategory(selectedCategory);
              print(
                '🔍 FilterBar: Called selectCategory with: $selectedCategory',
              );
            },
            selected: state.selectedCategoryId != null,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.white,
            side: BorderSide.none,
          ),

          const SizedBox(width: 8),

          // ✅ On Sale
          FilterChip(
            label: Text(
              "On Sale",
              style: TextStyle(
                color: state.onSale ? Colors.white : Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
            onSelected: (_) => controller.toggleOnSale(),
            selected: state.onSale,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.white,
            side: BorderSide.none,
          ),

          const SizedBox(width: 8),

          // ✅ Price Filter
          FilterChip(
            label: Row(
              children: [
                Text(
                  "Price",
                  style: TextStyle(
                    color:
                        state.priceRange != const RangeValues(0, 100000)
                            ? Colors.white
                            : Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color:
                      state.priceRange != const RangeValues(0, 100000)
                          ? Colors.white
                          : Colors.black,
                ),
              ],
            ),
            onSelected: (_) async {
              final priceRange = await FilterBottomSheets.openPriceFilter(
                context,
                initialRange: state.priceRange,
              );
              if (priceRange != null) controller.updatePriceRange(priceRange);
            },
            selected: state.priceRange != const RangeValues(0, 100000),
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.white,
            side: BorderSide.none,
          ),

          const SizedBox(width: 8),

          // ✅ Clear All Filters Button
          if (state.priceRange != const RangeValues(0, 100000) ||
              state.sortBy != 'Recommended' ||
              state.onSale ||
              state.selectedCar.isNotEmpty ||
              state.selectedCategoryId != null)
            FilterChip(
              label: const Text(
                "Clear All",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onSelected: (_) => controller.clearFilters(),
              selected: true,
              selectedColor: Colors.red,
              backgroundColor: AppColors.white,
              side: BorderSide.none,
            ),

          if (state.priceRange != const RangeValues(0, 100000) ||
              state.sortBy != 'Recommended' ||
              state.onSale ||
              state.selectedCar.isNotEmpty ||
              state.selectedCategoryId != null)
            const SizedBox(width: 8),

          // ✅ Sort By
          FilterChip(
            label: Row(
              children: [
                Text(
                  "Sort by",
                  style: TextStyle(
                    color:
                        state.sortBy != 'Recommended'
                            ? Colors.white
                            : Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  color:
                      state.sortBy != 'Recommended'
                          ? Colors.white
                          : Colors.black,
                ),
              ],
            ),
            onSelected: (_) async {
              final sort = await FilterBottomSheets.openSortBy(
                context,
                initialSort: state.sortBy,
              );
              if (sort != null) controller.updateSort(sort);
            },
            selected: state.sortBy != 'Recommended',
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.white,
            side: BorderSide.none,
          ),
        ],
      ),
    );
  }
}
