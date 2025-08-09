import 'package:caracess/features/products/data/models/review_model.dart';
import 'package:caracess/features/products/data/service/review_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReviewController extends StateNotifier<AsyncValue<List<Review>>> {
  final ReviewService _reviewService;

  ReviewController(this._reviewService) : super(const AsyncValue.loading());

  Future<void> loadReviews(int productId) async {
    try {
      final reviews = await _reviewService.fetchReviews(productId);
      state = AsyncValue.data(reviews);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final reviewServiceProvider = Provider((ref) => ReviewService());

final reviewControllerProvider = StateNotifierProvider.autoDispose
    .family<ReviewController, AsyncValue<List<Review>>, int>((ref, productId) {
      final service = ref.watch(reviewServiceProvider);
      final controller = ReviewController(service);
      controller.loadReviews(productId);
      return controller;
    });
