import 'package:caracess/features/search/controller/search_state.dart';
import 'package:caracess/features/search/data/services/search_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final searchControllerProvider =
    StateNotifierProvider<SearchController, SearchState>((ref) {
      return SearchController(SearchApiService());
    });

class SearchController extends StateNotifier<SearchState> {
  final SearchApiService _searchApiService;

  SearchController(this._searchApiService) : super(SearchState.initial());

  Future<void> search(String query) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final results = await _searchApiService.searchProducts(query);
      state = state.copyWith(isLoading: false, results: results);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}
