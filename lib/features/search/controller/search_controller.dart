import 'package:caracess/features/search/data/services/search_service.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'search_state.dart';

final searchControllerProvider =
    StateNotifierProvider<SearchController, SearchState>(
      (ref) => SearchController(),
    );

class SearchController extends StateNotifier<SearchState> {
  final SearchApiService _apiService = SearchApiService();

  SearchController() : super(const SearchState());

  Future<void> search(String query) async {
    if (query.isEmpty) return;

    state = state.copyWith(isLoading: true, query: query);

    try {
      final results = await _apiService.searchProducts(query);
      state = state.copyWith(
        isLoading: false,
        results: results,
        showFilters: true, // ✅ Enable filter bar if results found
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, results: []);
    }
  }

  // Optional: Add setters for individual filters
  void updatePriceRange(RangeValues newRange) {
    state = state.copyWith(priceRange: newRange);
  }

  void updateSort(String sortBy) {
    state = state.copyWith(sortBy: sortBy);
  }

  void toggleOnSale() {
    state = state.copyWith(onSale: !state.onSale);
  }

  void selectCar(String carName) {
    state = state.copyWith(selectedCar: carName);
  }

  void clearFilters() {
    state = state.copyWith(
      selectedCar: '',
      priceRange: const RangeValues(0, 10000),
      sortBy: 'Recommended',
      onSale: false,
    );
  }

  void clearResults() {
    state = state.copyWith(results: []);
  }

  void openSortBy(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgColor,
      builder: (_) {
        return ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: const Text('Recommended', style: AppTextStyles.blackbody),
              onTap: () {
                state = state.copyWith(sortBy: 'Recommended');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text(
                'Price: Low to High',
                style: AppTextStyles.blackbody,
              ),
              onTap: () {
                state = state.copyWith(sortBy: 'Price: Low to High');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text(
                'Price: High to Low',
                style: AppTextStyles.blackbody,
              ),
              onTap: () {
                state = state.copyWith(sortBy: 'Price: High to Low');
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  void openPriceFilter(BuildContext context) {
    RangeValues tempRange = state.priceRange;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgColor,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Select Price Range", style: AppTextStyles.medium),
                  RangeSlider(
                    values: tempRange,
                    min: 0,
                    max: 10000,
                    divisions: 100,
                    labels: RangeLabels(
                      tempRange.start.toInt().toString(),
                      tempRange.end.toInt().toString(),
                    ),
                    onChanged: (RangeValues newRange) {
                      setModalState(() => tempRange = newRange);
                    },
                  ),
                  ElevatedButton(
                    onPressed: () {
                      state = state.copyWith(priceRange: tempRange);
                      Navigator.pop(context);
                    },
                    child: const Text("Apply"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void toggleCarFilter(BuildContext context) {
    final List<String> cars = ['Honda City', 'Creta', 'Swift', 'Baleno'];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgColor,
      builder: (_) {
        return ListView(
          shrinkWrap: true,
          children:
              cars.map((car) {
                return ListTile(
                  title: Text(car, style: AppTextStyles.blackbody),
                  trailing:
                      car == state.selectedCar ? const Icon(Icons.check) : null,
                  onTap: () {
                    state = state.copyWith(selectedCar: car);
                    Navigator.pop(context);
                  },
                );
              }).toList(),
        );
      },
    );
  }
}
