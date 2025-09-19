import 'package:caracess/features/products/data/models/review_model.dart';
import 'package:caracess/features/products/data/service/review_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReviewController extends StateNotifier<AsyncValue<List<Review>>> {
  final ReviewService _reviewService;
  final int _productId;

  ReviewController(this._reviewService, this._productId)
    : super(const AsyncValue.loading());

  Future<void> loadReviews() async {
    try {
      state = const AsyncValue.loading();
      final reviews = await _reviewService.fetchReviews(_productId);
      state = AsyncValue.data(reviews);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  /// Submit a new review and refresh the list
  Future<bool> submitReview({
    required double rating,
    required String comment,
  }) async {
    try {
      if (kDebugMode) {
        print('🚀 ===== REVIEW CONTROLLER SUBMIT START =====');
        print('🚀 Product ID: $_productId');
        print('🚀 Rating: $rating');
        print('🚀 Comment: $comment');
      }

      final newReview = await _reviewService.submitReview(
        productId: _productId,
        rating: rating,
        comment: comment,
      );

      if (kDebugMode) {
        print('🚀 Review submitted successfully');
        print('🚀 New review: ${newReview.id}');
      }

      // Refresh the reviews list
      await loadReviews();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Review submission failed: $e');
      }
      return false;
    }
  }
}

final reviewServiceProvider = Provider((ref) => ReviewService());

final reviewControllerProvider = StateNotifierProvider.autoDispose
    .family<ReviewController, AsyncValue<List<Review>>, int>((ref, productId) {
      final service = ref.watch(reviewServiceProvider);
      final controller = ReviewController(service, productId);
      controller.loadReviews();
      return controller;
    });
