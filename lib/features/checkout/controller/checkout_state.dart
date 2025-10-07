import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/checkout/data/model/shipping_option.dart';

class CheckoutState {
  static const Object _noChange = Object();

  final List<CartItemState> items;
  final String shippingAddress;
  final int? shippingAddressId; // Add address ID
  final String paymentMethod;
  final double selectedCouponDiscount; // Coupon discount amount
  final String selectedCouponName; // Coupon name for display
  final String? shippingPostalCode;
  final bool isFetchingShippingOptions;
  final String? shippingOptionsError;
  final List<ShippingOption> shippingOptions;
  final ShippingOption? selectedShippingOption;

  const CheckoutState({
    this.items = const [],
    this.shippingAddress = '',
    this.shippingAddressId,
    this.paymentMethod = '',
    this.selectedCouponDiscount = 0.0,
    this.selectedCouponName = '',
    this.shippingPostalCode,
    this.isFetchingShippingOptions = false,
    this.shippingOptionsError,
    this.shippingOptions = const [],
    this.selectedShippingOption,
  });

  CheckoutState copyWith({
    List<CartItemState>? items,
    String? shippingAddress,
    int? shippingAddressId,
    String? paymentMethod,
    double? selectedCouponDiscount,
    String? selectedCouponName,
    Object? shippingPostalCode = _noChange,
    bool? isFetchingShippingOptions,
    Object? shippingOptionsError = _noChange,
    List<ShippingOption>? shippingOptions,
    Object? selectedShippingOption = _noChange,
  }) {
    return CheckoutState(
      items: items ?? this.items,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      shippingAddressId: shippingAddressId ?? this.shippingAddressId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      selectedCouponDiscount:
          selectedCouponDiscount ?? this.selectedCouponDiscount,
      selectedCouponName: selectedCouponName ?? this.selectedCouponName,
      shippingPostalCode: shippingPostalCode == _noChange
          ? this.shippingPostalCode
          : shippingPostalCode as String?,
      isFetchingShippingOptions:
          isFetchingShippingOptions ?? this.isFetchingShippingOptions,
      shippingOptionsError: shippingOptionsError == _noChange
          ? this.shippingOptionsError
          : shippingOptionsError as String?,
      shippingOptions: shippingOptions ?? this.shippingOptions,
      selectedShippingOption: selectedShippingOption == _noChange
          ? this.selectedShippingOption
          : selectedShippingOption as ShippingOption?,
    );
  }

  // Standardized calculations matching Cart screen
  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.product.price * item.quantity);

  // Indian GST standard - 18% is common for most products
  double get tax => subtotal * 0.18;

  // Shipping cost based on selected option
  double get shipping => selectedShippingOption?.rate ?? 0.0;

  // Apply coupon discount if available
  double get discount => selectedCouponDiscount;

  // Total includes shipping when available
  double get total => subtotal + tax + shipping - discount;

  // Check if coupon is applied
  bool get hasCoupon =>
      selectedCouponDiscount > 0 && selectedCouponName.isNotEmpty;

  // Helper methods for Indian currency formatting
  String get formattedSubtotal => '₹${subtotal.toStringAsFixed(0)}';
  String get formattedTax => '₹${tax.toStringAsFixed(0)}';
  String get formattedShipping => selectedShippingOption != null
      ? '₹${selectedShippingOption!.rate.toStringAsFixed(2)}'
      : '-';
  String get formattedDiscount => '₹${discount.toStringAsFixed(0)}';
  String get formattedTotal => selectedShippingOption != null
      ? '₹${total.toStringAsFixed(2)}'
      : '-';

  bool get hasSelectedShippingOption => selectedShippingOption != null;
}
