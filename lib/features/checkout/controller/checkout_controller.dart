import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/checkout/controller/checkout_source_provider.dart';
import 'package:caracess/features/checkout/controller/checkout_state.dart';
import 'package:caracess/features/checkout/data/model/shipping_option.dart';
import 'package:caracess/features/checkout/data/service/shipping_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final checkoutControllerProvider =
    StateNotifierProvider<CheckoutController, CheckoutState>((ref) {
  // Depend on the checkoutSourceProvider to get the items and coupon info.
  final checkoutSource = ref.watch(checkoutSourceProvider);

  return CheckoutController(
    ref,
    checkoutSource.items,
    checkoutSource.couponDiscount,
    checkoutSource.couponName,
  );
});

class CheckoutController extends StateNotifier<CheckoutState> {
  final Ref ref;

  CheckoutController(
    this.ref,
    List<CartItemState> cartItems,
    double couponDiscount,
    String couponName,
  ) : super(
        CheckoutState(
          items: cartItems,
          selectedCouponDiscount: couponDiscount,
          selectedCouponName: couponName,
        ),
      );

  void setShippingAddress(String address, {int? addressId, String? postalCode}) {
    state = state.copyWith(
      shippingAddress: address,
      shippingAddressId: addressId,
      shippingPostalCode: postalCode,
      shippingOptions: [],
      shippingOptionsError: null,
      selectedShippingOption: null,
      isFetchingShippingOptions: false,
    );
  }

  void setPaymentMethod(String method) {
    state = state.copyWith(
      paymentMethod: method,
      shippingOptions: [],
      shippingOptionsError: null,
      selectedShippingOption: null,
      isFetchingShippingOptions: false,
    );
  }

  void applyCouponDiscount(double discount, String couponName) {
    state = state.copyWith(
      selectedCouponDiscount: discount,
      selectedCouponName: couponName,
    );
  }

  void removeCouponDiscount() {
    state = state.copyWith(selectedCouponDiscount: 0.0, selectedCouponName: '');
  }

  bool canPlaceOrder() {
    return state.shippingAddress.isNotEmpty &&
        state.paymentMethod.isNotEmpty &&
        state.items.isNotEmpty;
  }

  void placeOrder() {
    if (!canPlaceOrder()) {
      return;
    }

    // Actual order placement will be handled by the integrations layer.
  }

  // Method to sync with cart changes
  void updateCartItems(List<CartItemState> cartItems) {
    state = state.copyWith(items: cartItems);
  }

  void selectShippingOption(ShippingOption option) {
    state = state.copyWith(selectedShippingOption: option);
  }

  Future<void> fetchShippingOptions({required bool isCod}) async {
    final deliveryPostcode = state.shippingPostalCode;
    if (deliveryPostcode == null || deliveryPostcode.isEmpty) {
      state = state.copyWith(
        shippingOptionsError: 'Delivery postal code missing. Please select an address.',
        shippingOptions: [],
        selectedShippingOption: null,
      );
      return;
    }

    if (state.items.isEmpty) {
      state = state.copyWith(
        shippingOptionsError: 'Cart is empty. Add items before calculating shipping.',
        shippingOptions: [],
        selectedShippingOption: null,
      );
      return;
    }

    final pickupPostcode = state.items.first.product.pickupPostcode;
    if (pickupPostcode == null || pickupPostcode.isEmpty) {
      state = state.copyWith(
        shippingOptionsError:
            'Pickup postal code unavailable. Please try again later.',
        shippingOptions: [],
        selectedShippingOption: null,
      );
      return;
    }

    final shippingService = ref.read(shippingServiceProvider);

    final weightFromItems = state.items.fold<double>(
      0.0,
      (sum, item) =>
          sum + ((item.product.weight ?? 0.0) * item.quantity.toDouble()),
    );
    final baseWeight = weightFromItems > 0 ? weightFromItems : 2.0;
    final normalizedWeight = baseWeight.clamp(0.5, 2.0).toDouble();
    final declaredValue = state.subtotal;
    final requestPayload = {
      'pickup_postcode': pickupPostcode,
      'delivery_postcode': deliveryPostcode,
      'weight': normalizedWeight,
      'cod': isCod ? 1 : 0,
      'declared_value': declaredValue,
    };

    debugPrint('[ShippingOptions] Request: $requestPayload');

    state = state.copyWith(
      isFetchingShippingOptions: true,
      shippingOptionsError: null,
      shippingOptions: [],
      selectedShippingOption: null,
    );

    try {
      final response = await shippingService.fetchShippingOptions(
        pickupPostcode: pickupPostcode,
        deliveryPostcode: deliveryPostcode,
        weight: normalizedWeight,
        cod: isCod ? 1 : 0,
        declaredValue: declaredValue,
      );

      debugPrint(
        '[ShippingOptions] Response: ${response.options.length} options received',
      );

      if (response.options.isEmpty) {
        debugPrint('[ShippingOptions] No options available for payload: $requestPayload');
        state = state.copyWith(
          isFetchingShippingOptions: false,
          shippingOptionsError:
              'No shipping options available for ${pickupPostcode} → ${deliveryPostcode} at ${normalizedWeight.toStringAsFixed(2)} kg. Try adjusting address or payment method.',
          shippingOptions: [],
          selectedShippingOption: null,
        );
        return;
      }

      state = state.copyWith(
        isFetchingShippingOptions: false,
        shippingOptionsError: null,
        shippingOptions: response.options,
      );
    } on ShippingOptionsException catch (e) {
      state = state.copyWith(
        isFetchingShippingOptions: false,
        shippingOptionsError: e.message,
        shippingOptions: [],
        selectedShippingOption: null,
      );
    } catch (e) {
      state = state.copyWith(
        isFetchingShippingOptions: false,
        shippingOptionsError: 'Failed to fetch shipping options. Please try again.',
        shippingOptions: [],
        selectedShippingOption: null,
      );
    }
  }
}
