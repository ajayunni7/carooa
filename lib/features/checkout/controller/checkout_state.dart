import 'package:caracess/features/cart/controller/cart_state.dart';

class CheckoutState {
  final List<CartItemState> items;
  final String shippingAddress;
  final String paymentMethod;

  const CheckoutState({
    this.items = const [],
    this.shippingAddress = '',
    this.paymentMethod = '',
  });

  CheckoutState copyWith({
    List<CartItemState>? items,
    String? shippingAddress,
    String? paymentMethod,
  }) {
    return CheckoutState(
      items: items ?? this.items,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }

  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.product.price * item.quantity);

  double get tax => subtotal * 0.18;

  double get shipping => 50.0;

  double get total => subtotal + tax + shipping;
}
