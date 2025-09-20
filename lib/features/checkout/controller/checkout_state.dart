import 'package:caracess/features/cart/controller/cart_state.dart';

class CheckoutState {
  final List<CartItemState> items;
  final String shippingAddress;
  final int? shippingAddressId; // Add address ID
  final String paymentMethod;
  final double selectedCouponDiscount; // Coupon discount amount
  final String selectedCouponName; // Coupon name for display

  const CheckoutState({
    this.items = const [],
    this.shippingAddress = '',
    this.shippingAddressId,
    this.paymentMethod = '',
    this.selectedCouponDiscount = 0.0,
    this.selectedCouponName = '',
  });

  CheckoutState copyWith({
    List<CartItemState>? items,
    String? shippingAddress,
    int? shippingAddressId,
    String? paymentMethod,
    double? selectedCouponDiscount,
    String? selectedCouponName,
  }) {
    return CheckoutState(
      items: items ?? this.items,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      shippingAddressId: shippingAddressId ?? this.shippingAddressId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      selectedCouponDiscount:
          selectedCouponDiscount ?? this.selectedCouponDiscount,
      selectedCouponName: selectedCouponName ?? this.selectedCouponName,
    );
  }

  // Standardized calculations matching Cart screen
  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.product.price * item.quantity);

  // Indian GST standard - 18% is common for most products
  double get tax => 230.0; // Fixed tax as shown in cart screen

  // Standard shipping cost across India
  double get shipping => 1143.0; // Fixed shipping as shown in cart screen

  // Apply coupon discount if available
  double get discount => selectedCouponDiscount;

  // Total calculation matching Cart screen logic
  double get total => subtotal + shipping + tax - discount;

  // Check if coupon is applied
  bool get hasCoupon =>
      selectedCouponDiscount > 0 && selectedCouponName.isNotEmpty;

  // Helper methods for Indian currency formatting
  String get formattedSubtotal => '₹${subtotal.toStringAsFixed(0)}';
  String get formattedTax => '₹${tax.toStringAsFixed(0)}';
  String get formattedShipping => '₹${shipping.toStringAsFixed(0)}';
  String get formattedDiscount => '₹${discount.toStringAsFixed(0)}';
  String get formattedTotal => '₹${total.toStringAsFixed(0)}';
}
