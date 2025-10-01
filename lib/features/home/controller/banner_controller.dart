import 'package:caracess/features/home/data/model/banner_model.dart';
import 'package:caracess/features/home/data/service/banner_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bannerServiceProvider = Provider<BannerService>((ref) {
  return BannerService();
});

class BannerState {
  final List<BannerModel> banners;
  final bool isLoading;
  final String? error;

  const BannerState({
    this.banners = const [],
    this.isLoading = false,
    this.error,
  });

  BannerState copyWith({
    List<BannerModel>? banners,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return BannerState(
      banners: banners ?? this.banners,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class BannerController extends StateNotifier<BannerState> {
  final BannerService _bannerService;

  BannerController(this._bannerService) : super(const BannerState());

  Future<void> fetchBanners() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final banners = await _bannerService.fetchBanners();
      state = state.copyWith(banners: banners, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final bannerControllerProvider =
    StateNotifierProvider<BannerController, BannerState>((ref) {
  final bannerService = ref.read(bannerServiceProvider);
  return BannerController(bannerService);
});
