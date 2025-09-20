import 'package:caracess/features/cart/controller/cart_controller.dart';
import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/cart/controller/coupon_controller.dart';
import 'package:caracess/features/checkout/controller/checkout_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final checkoutControllerProvider =
    StateNotifierProvider<CheckoutController, CheckoutState>((ref) {
      final cartState = ref.watch(cartControllerProvider);
      final couponState = ref.watch(couponControllerProvider);

      // Calculate discount from coupon
      double discount = 0.0;
      String couponName = '';

      if (couponState.selectedCoupon != null) {
        final subtotal = cartState.items.fold(
          0.0,
          (sum, item) => sum + (item.product.price * item.quantity),
        );
        final coupon = couponState.selectedCoupon!;

        // Calculate discount based on coupon type
        if (coupon.discountValue < 100) {
          discount = subtotal * (coupon.discountValue / 100);
        } else {
          discount = coupon.discountValue;
        }
        couponName = coupon.name;
      }

      return CheckoutController(ref, cartState.items, discount, couponName);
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
