import 'package:caracess/features/search/controller/search_controller.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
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
          FilterChip(
            label: Row(
              children: const [
                Text("Choose Your Car", style: AppTextStyles.blackbody),
                Icon(Icons.keyboard_arrow_down, color: AppColors.black),
              ],
            ),
            onSelected: (_) => controller.toggleCarFilter(context),
            selected: state.selectedCar.isNotEmpty,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.white,
            side: BorderSide.none,
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: const Text("On Sale", style: AppTextStyles.blackbody),
            onSelected: (_) => controller.toggleOnSale(),
            selected: state.onSale,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.white,
            side: BorderSide.none,
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Row(
              children: const [Text("Price"), Icon(Icons.keyboard_arrow_down)],
            ),
            onSelected: (_) => controller.openPriceFilter(context),
            selected: true,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.white,
            side: BorderSide.none,
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Row(
              children: const [
                Text("Sort by", style: AppTextStyles.blackbody),
                Icon(Icons.keyboard_arrow_down),
              ],
            ),
            onSelected: (_) => controller.openSortBy(context),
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
