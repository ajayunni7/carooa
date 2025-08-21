import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/features/cart/data/model/Coupon_model.dart';
import 'package:caracess/features/cart/data/services/coupon_service.dart';

// CouponService provider
final couponServiceProvider = Provider<CouponService>((ref) {
  return CouponService();
});

// State classes
class CouponState {
  final List<Coupon_Model> coupons;
  final bool isLoading;
  final String? error;
  final Coupon_Model? selectedCoupon;

  const CouponState({
    this.coupons = const [],
    this.isLoading = false,
    this.error,
    this.selectedCoupon,
  });

  CouponState copyWith({
    List<Coupon_Model>? coupons,
    bool? isLoading,
    String? error,
    Coupon_Model? selectedCoupon,
  }) {
    return CouponState(
      coupons: coupons ?? this.coupons,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedCoupon: selectedCoupon ?? this.selectedCoupon,
    );
  }
}

// Coupon Controller
class CouponController extends StateNotifier<CouponState> {
  final CouponService _couponService;

  CouponController(this._couponService) : super(const CouponState());

  // Fetch all coupons
  Future<void> fetchCoupons() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final coupons = await _couponService.fetchCoupons();
      state = state.copyWith(coupons: coupons, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Get active coupons only
  List<Coupon_Model> getActiveCoupons() {
    final now = DateTime.now();
    print('🔍 Current time: $now');

    return state.coupons.where((coupon) {
      print('🔍 Checking coupon: ${coupon.name}');
      print('  - activate: ${coupon.activate}');
      print('  - startDate: ${coupon.startDate}');
      print('  - endDate: ${coupon.endDate}');
      print('  - useageLimit: ${coupon.useageLimit}');

      // More lenient date checking for testing
      bool dateValid =
          coupon.startDate.isBefore(now.add(Duration(days: 1))) &&
          coupon.endDate.isAfter(now.subtract(Duration(days: 1)));

      print('  - Date valid: $dateValid');

      bool isActive = coupon.activate && dateValid && coupon.useageLimit > 0;

      print('  - Final result: $isActive');
      return isActive;
    }).toList();
  }

  // Get coupons for specific products
  List<Coupon_Model> getCouponsForProducts(List<int> productIds) {
    final activeCoupons = getActiveCoupons();
    return _couponService.getCouponsForProducts(activeCoupons, productIds);
  }

  // Get coupons for minimum amount
  List<Coupon_Model> getCouponsForMinAmount(double orderAmount) {
    final activeCoupons = getActiveCoupons();
    return _couponService.getCouponsForMinAmount(activeCoupons, orderAmount);
  }

  // Apply coupon
  Future<bool> applyCoupon(int couponId, int orderId) async {
    try {
      await _couponService.applyCoupon(couponId, orderId);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // Validate coupon
  Future<bool> validateCoupon(
    int couponId,
    double orderAmount,
    List<int> productIds,
  ) async {
    try {
      return await _couponService.validateCoupon(
        couponId,
        orderAmount,
        productIds,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // Select a coupon
  void selectCoupon(Coupon_Model coupon) {
    state = state.copyWith(selectedCoupon: coupon);
  }

  // Clear selected coupon
  void clearSelectedCoupon() {
    state = state.copyWith(selectedCoupon: null);
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Provider for CouponController
final couponControllerProvider =
    StateNotifierProvider<CouponController, CouponState>((ref) {
      final couponService = ref.read(couponServiceProvider);
      return CouponController(couponService);
    });

// Computed providers for convenience
final activeCouponsProvider = Provider<List<Coupon_Model>>((ref) {
  final controller = ref.read(couponControllerProvider.notifier);
  return controller.getActiveCoupons();
});

// Provider for coupons filtered by cart products (you'll need to pass productIds)
final couponsForCartProvider = Provider.family<List<Coupon_Model>, List<int>>((
  ref,
  productIds,
) {
  final controller = ref.read(couponControllerProvider.notifier);
  return controller.getCouponsForProducts(productIds);
});

// Provider for coupons filtered by minimum amount
final couponsForAmountProvider = Provider.family<List<Coupon_Model>, double>((
  ref,
  amount,
) {
  final controller = ref.read(couponControllerProvider.notifier);
  return controller.getCouponsForMinAmount(amount);
});
