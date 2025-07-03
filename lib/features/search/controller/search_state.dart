import 'package:caracess/features/search/data/models/product_model.dart';

class SearchState {
  final bool isLoading;
  final List<Product> results;
  final String? error;

  SearchState({required this.isLoading, required this.results, this.error});

  factory SearchState.initial() =>
      SearchState(isLoading: false, results: [], error: null);

  SearchState copyWith({
    bool? isLoading,
    List<Product>? results,
    String? error,
  }) {
    return SearchState(
      isLoading: isLoading ?? this.isLoading,
      results: results ?? this.results,
      error: error,
    );
  }
}
