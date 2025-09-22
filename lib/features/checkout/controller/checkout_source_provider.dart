import 'package:caracess/features/cart/controller/cart_controller.dart';
import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/cart/controller/coupon_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A provider to hold the single item being purchased via the "Buy Now" flow.
///
/// This is a simple [StateProvider] that holds a [CartItemState]. It is null by
/// default, indicating a standard cart-based checkout. When a user initiates a
/// "Buy Now" action, this provider is populated with the item they wish to purchase.
/// The [checkoutSourceProvider] watches this provider to determine its behavior.
final buyNowItemProvider = StateProvider<CartItemState?>((ref) => null);

/// A record to hold the structured data required for the checkout process.
typedef CheckoutSource = ({
  List<CartItemState> items,
  double couponDiscount,
  String couponName
});

/// A provider that supplies the source of data for the checkout process.
///
/// This provider is "mode-aware" and determines its output based on the state of
/// the [buyNowItemProvider].
///
/// - If [buyNowItemProvider] contains an item, it returns a [CheckoutSource]
///   with just that single item, bypassing the main cart and any coupons.
/// - If [buyNowItemProvider] is null, it defaults to watching the [cartControllerProvider]
///   and [couponControllerProvider] to supply data from the user's shopping cart.
///
/// This approach decouples the checkout logic from its data source without requiring
/// nested [ProviderScope]s, leading to a more stable and predictable state management flow.
final checkoutSourceProvider = Provider<CheckoutSource>((ref) {
  // Watch the buyNowItemProvider to see if we are in a "Buy Now" flow.
  final buyNowItem = ref.watch(buyNowItemProvider);

  if (buyNowItem != null) {
    // If buyNowItem is not null, we are in a "Buy Now" flow.
    // Return a source with only that item and no coupon.
    return (
      items: [buyNowItem],
      couponDiscount: 0.0,
      couponName: '',
    );
  } else {
    // Otherwise, use the default logic based on the main shopping cart.
    final cartState = ref.watch(cartControllerProvider);
    final couponState = ref.watch(couponControllerProvider);

    double discount = 0.0;
    String couponName = '';

    // Calculate discount from the selected coupon, if any.
    if (couponState.selectedCoupon != null) {
      final subtotal = cartState.items.fold(
        0.0,
        (sum, item) => sum + (item.product.price * item.quantity),
      );
      final coupon = couponState.selectedCoupon!;

      // Calculate discount based on coupon type (percentage or fixed value).
      if (coupon.discountValue < 100) {
        discount = subtotal * (coupon.discountValue / 100);
      } else {
        discount = coupon.discountValue;
      }
      couponName = coupon.name;
    }

    // Return the structured checkout data from the cart.
    return (
      items: cartState.items,
      couponDiscount: discount,
      couponName: couponName,
    );
  }
});