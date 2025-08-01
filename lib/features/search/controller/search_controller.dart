import 'package:caracess/features/search/controller/search_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/services/search_service.dart';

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
        showFilters: true,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false, results: []);
    }
  }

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
}
