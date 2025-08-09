import 'package:caracess/features/cart/controller/cart_controller.dart';
import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/checkout/controller/checkout_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final checkoutControllerProvider =
    StateNotifierProvider<CheckoutController, CheckoutState>((ref) {
      final cartState = ref.watch(cartControllerProvider);
      return CheckoutController(ref, cartState.items);
    });

class CheckoutController extends StateNotifier<CheckoutState> {
  final Ref ref;

  CheckoutController(this.ref, List<CartItemState> cartItems)
    : super(CheckoutState(items: cartItems));

  void setShippingAddress(String address) {
    state = state.copyWith(shippingAddress: address);
  }

  void setPaymentMethod(String method) {
    state = state.copyWith(paymentMethod: method);
  }

  bool canPlaceOrder() {
    return state.shippingAddress.isNotEmpty && state.paymentMethod.isNotEmpty;
  }

  void placeOrder() {
    if (canPlaceOrder()) {
      print('Order Placed!');
    } else {
      print('Fill shipping and payment info');
    }
  }
}
