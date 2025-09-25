import 'package:caracess/features/home/controller/categories_controller.dart';
import 'package:caracess/features/search/presentation/widgets/bottomsheets.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoryFilterBar extends ConsumerWidget {
  const CategoryFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(categoriesControllerProvider);
    final controller = ref.read(categoriesControllerProvider.notifier);

    return Container(
      color: AppColors.bgColor,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Row(
          children: [
            // On Sale Filter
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

            // Price Filter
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
              selected: state.priceRange != const RangeValues(0, 10000),
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.white,
              side: BorderSide.none,
            ),

            const SizedBox(width: 8),

            // Sort By Filter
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

            const SizedBox(width: 8),

            // Clear Filters Button
            if (state.priceRange != const RangeValues(0, 10000) ||
                state.sortBy != 'Recommended' ||
                state.onSale)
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
          ],
        ),
      ),
    );
  }
}
