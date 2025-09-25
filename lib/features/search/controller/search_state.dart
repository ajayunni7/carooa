import 'package:caracess/data/models/product_model.dart';
import 'package:flutter/material.dart';

class SearchState {
  final bool isLoading;
  final List<Product> results;
  final String query;
  final String? error;

  final bool showFilters;
  final String selectedCar;
  final RangeValues priceRange;
  final String sortBy;
  final bool onSale;
  final int? selectedCategoryId;

  const SearchState({
    this.isLoading = false,
    this.results = const [],
    this.query = '',
    this.error,
    this.showFilters = false,
    this.selectedCar = '',
    this.priceRange = const RangeValues(0, 100000),
    this.sortBy = 'Recommended',
    this.onSale = false,
    this.selectedCategoryId,
  });
  factory SearchState.initial() =>
      const SearchState(isLoading: false, results: [], error: null);

  SearchState copyWith({
    bool? isLoading,
    List<Product>? results,
    String? query,
    String? error,
    bool? showFilters,
    String? selectedCar,
    RangeValues? priceRange,
    String? sortBy,
    bool? onSale,
    int? selectedCategoryId,
    bool clearSelectedCategoryId = false,
  }) {
    return SearchState(
      isLoading: isLoading ?? this.isLoading,
      results: results ?? this.results,
      query: query ?? this.query,
      error: error ?? this.error,
      showFilters: showFilters ?? this.showFilters,
      selectedCar: selectedCar ?? this.selectedCar,
      priceRange: priceRange ?? this.priceRange,
      sortBy: sortBy ?? this.sortBy,
      onSale: onSale ?? this.onSale,
      selectedCategoryId:
          clearSelectedCategoryId
              ? null
              : (selectedCategoryId ?? this.selectedCategoryId),
    );
  }
}
