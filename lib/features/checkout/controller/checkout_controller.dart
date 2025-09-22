import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/checkout/controller/checkout_source_provider.dart';
import 'package:caracess/features/checkout/controller/checkout_state.dart';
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

  void setShippingAddress(String address, {int? addressId}) {
    state = state.copyWith(
      shippingAddress: address,
      shippingAddressId: addressId,
    );
  }

  void setPaymentMethod(String method) {
    state = state.copyWith(paymentMethod: method);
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
    if (canPlaceOrder()) {
      print('Order Placed!');
      print('Subtotal: ${state.formattedSubtotal}');
      print('Shipping: ${state.formattedShipping}');
      print('Tax: ${state.formattedTax}');
      if (state.discount > 0) {
        print('Discount: ${state.formattedDiscount}');
      }
      print('Total: ${state.formattedTotal}');
    } else {
      print('Please fill all required information');
    }
  }

  // Method to sync with cart changes
  void updateCartItems(List<CartItemState> cartItems) {
    state = state.copyWith(items: cartItems);
  }
}
