import 'dart:async';
import 'package:caracess/features/checkout/controller/payment_controller.dart';
import 'package:caracess/features/checkout/controller/user_service_provider.dart';
import 'package:caracess/features/checkout/data/model/payment_models.dart';
import 'package:caracess/features/checkout/data/service/payment_service.dart';
import 'package:caracess/features/checkout/data/service/razorpay_manager.dart';
import 'package:caracess/features/checkout/presentation/widgets/address_bottom_sheet.dart';
import 'package:caracess/features/checkout/presentation/widgets/payment_bottom_sheet.dart';
import 'package:caracess/features/profile/data/Service/edit_profile_service.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/checkout/controller/checkout_controller.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:go_router/go_router.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  PaymentService? _paymentService;
  RazorpayManager? _razorpayManager;

  bool _isProcessingPayment = false;
  CheckoutResponse? _currentCheckoutResponse;
  Timer? _paymentTimeoutTimer;

  @override
  void initState() {
    super.initState();

    // Initialize Razorpay manager immediately
    _razorpayManager = RazorpayManager();

    // Set up Razorpay callbacks
    _razorpayManager!.onPaymentSuccess = _handlePaymentSuccess;
    _razorpayManager!.onPaymentError = _handlePaymentError;
    _razorpayManager!.onExternalWallet = _handleExternalWallet;

    print('🔧 CheckoutScreen initialized with Razorpay');

    // Initialize payment service after first frame
    material.WidgetsBinding.instance.addPostFrameCallback((_) {
      _paymentService = ref.read(paymentServiceProvider);
    });
  }

  @override
  void dispose() {
    _paymentTimeoutTimer?.cancel();
    _razorpayManager?.dispose();
    super.dispose();
  }

  @override
  material.Widget build(material.BuildContext context) {
    final state = ref.watch(checkoutControllerProvider);

    SizeConfig.init(context);

    return material.Scaffold(
      body: material.SafeArea(
        child: material.Padding(
          padding: material.EdgeInsets.all(SizeConfig.width(16)),
          child: material.Column(
            crossAxisAlignment: material.CrossAxisAlignment.start,
            children: [
              // Header
              material.Row(
                mainAxisAlignment: material.MainAxisAlignment.start,
                children: [
                  material.GestureDetector(
                    onTap: () => material.Navigator.of(context).pop(),
                    child: material.Container(
                      decoration: material.BoxDecoration(
                        color: AppColors.white,
                        shape: material.BoxShape.circle,
                      ),
                      height: SizeConfig.width(40),
                      width: SizeConfig.width(40),
                      child: const material.Icon(
                        material.Icons.arrow_back_ios_new,
                        size: 20,
                        color: material.Colors.black,
                      ),
                    ),
                  ),
                  material.SizedBox(width: SizeConfig.width(100)),
                  material.Text('Checkout', style: AppTextStyles.csubblack),
                ],
              ),
              material.SizedBox(height: SizeConfig.width(25)),

              // Shipping Address
              material.GestureDetector(
                onTap: () {
                  material.showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: AppColors.bgColor,
                    builder:
                        (_) => AddressBottomSheet(
                          onSubmit: (fullAddress) {
                            ref
                                .read(checkoutControllerProvider.notifier)
                                .setShippingAddress(fullAddress);
                          },
                        ),
                  );
                },
                child: _buildFieldTile(
                  title: 'Shipping Address',
                  value:
                      state.shippingAddress.isEmpty
                          ? 'Select Address'
                          : state.shippingAddress,
                ),
              ),
              const material.SizedBox(height: 16),

              // Payment Method
              material.GestureDetector(
                onTap: () async {
                  await material.showModalBottomSheet(
                    context: context,
                    backgroundColor: material.Colors.transparent,
                    builder:
                        (_) => PaymentBottomSheet(
                          onSelected: (method) {
                            ref
                                .read(checkoutControllerProvider.notifier)
                                .setPaymentMethod(method);
                          },
                        ),
                  );
                },
                child: _buildFieldTile(
                  title: 'Payment Method',
                  value:
                      state.paymentMethod.isEmpty
                          ? 'Select Method'
                          : state.paymentMethod,
                  showPaymentIcon: state.paymentMethod.isNotEmpty,
                  paymentMethod: state.paymentMethod,
                ),
              ),
              material.SizedBox(height: SizeConfig.width(20)),

              // Cost Breakdown and Place Order
              material.Expanded(
                child: material.Column(
                  children: [
                    // Cost breakdown with discount support
                    _buildCostRow('Subtotal', state.formattedSubtotal),
                    _buildCostRow('Shipping Cost', state.formattedShipping),
                    _buildCostRow('Tax', state.formattedTax),

                    // Show discount if coupon is applied
                    if (state.hasCoupon)
                      _buildCostRow(
                        'Discount (${state.selectedCouponName})',
                        '-${state.formattedDiscount}',
                        isDiscount: true,
                      ),

                    const material.Divider(thickness: 1),
                    _buildCostRow('Total', state.formattedTotal, bold: true),
                    material.SizedBox(height: SizeConfig.width(25)),

                    const material.Spacer(),

                    // Loading indicator for payment processing
                    if (_isProcessingPayment) ...[
                      material.Container(
                        padding: const material.EdgeInsets.all(16),
                        decoration: material.BoxDecoration(
                          color: material.Colors.blue.withOpacity(0.1),
                          borderRadius: material.BorderRadius.circular(12),
                        ),
                        child: material.Row(
                          mainAxisAlignment: material.MainAxisAlignment.center,
                          children: [
                            const material.SizedBox(
                              width: 20,
                              height: 20,
                              child: material.CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            ),
                            const material.SizedBox(width: 12),
                            material.Text(
                              'Processing Payment...',
                              style: AppTextStyles.csubblack.copyWith(
                                color: material.Colors.blue[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const material.SizedBox(height: 16),
                    ],

                    // Place Order Button
                    material.Opacity(
                      opacity:
                          state.shippingAddress.isNotEmpty &&
                                  state.paymentMethod.isNotEmpty &&
                                  !_isProcessingPayment
                              ? 1.0
                              : 0.5,
                      child: material.ElevatedButton(
                        onPressed:
                            state.shippingAddress.isNotEmpty &&
                                    state.paymentMethod.isNotEmpty &&
                                    !_isProcessingPayment
                                ? () => _handlePlaceOrder(state)
                                : null,
                        style: material.ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: material.Colors.white,
                          padding: const material.EdgeInsets.symmetric(
                            vertical: 16,
                          ),
                          minimumSize: const material.Size.fromHeight(50),
                          shape: material.RoundedRectangleBorder(
                            borderRadius: material.BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child:
                            _isProcessingPayment
                                ? material.Row(
                                  mainAxisAlignment:
                                      material.MainAxisAlignment.center,
                                  children: [
                                    const material.SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: material.CircularProgressIndicator(
                                        color: material.Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    const material.SizedBox(width: 12),
                                    material.Text(
                                      'Processing...',
                                      style: AppTextStyles.medium.copyWith(
                                        color: material.Colors.white,
                                      ),
                                    ),
                                  ],
                                )
                                : material.Text(
                                  'Place Order - ₹${state.total.toStringAsFixed(2)}',
                                  style: AppTextStyles.medium.copyWith(
                                    color: material.Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                      ),
                    ),
                    material.SizedBox(height: SizeConfig.width(10)),

                    // Security info
                    material.Row(
                      mainAxisAlignment: material.MainAxisAlignment.center,
                      children: [
                        const material.Icon(
                          material.Icons.security,
                          color: material.Colors.grey,
                          size: 16,
                        ),
                        const material.SizedBox(width: 6),
                        material.Text(
                          'Secured by 256-bit SSL encryption',
                          style: AppTextStyles.greybody.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handlePlaceOrder(dynamic state) async {
    print('🚀 Place order button pressed');
    print('💳 Payment method: ${state.paymentMethod}');

    if (state.paymentMethod == 'RazorPay') {
      await _initiateRazorpayPayment(state);
    } else if (state.paymentMethod == 'Stripe') {
      _showToast('Stripe payment coming soon!', material.Colors.orange);
    } else if (state.paymentMethod == 'PayPal') {
      _showToast('PayPal payment coming soon!', material.Colors.orange);
    } else {
      // For other payment methods or direct navigation
      context.push('/placeOrder');
    }
  }

  Future<void> _initiateRazorpayPayment(dynamic state) async {
    if (_isProcessingPayment) return;

    try {
      // Ensure payment service is initialized
      _paymentService ??= ref.read(paymentServiceProvider);

      if (_paymentService == null || _razorpayManager == null) {
        _showToast('Payment services not initialized', material.Colors.red);
        return;
      }

      setState(() {
        _isProcessingPayment = true;
      });

      // Add timeout to prevent infinite loading on Android
      _paymentTimeoutTimer?.cancel();
      _paymentTimeoutTimer = Timer(const Duration(seconds: 20), () {
        if (mounted && _isProcessingPayment) {
          print('⏰ Payment timeout - resetting processing state');
          setState(() {
            _isProcessingPayment = false;
          });
          _showToast(
            'Payment timeout. Please try again.',
            material.Colors.orange,
          );
        }
      });

      print('🛒 Initiating Razorpay payment');

      // Get cart items from your checkout controller/state
      final cartItems = _getCartItemsFromState(state);
      final shippingAddressId = _getShippingAddressId(state);

      if (cartItems.isEmpty) {
        throw Exception('No items in cart');
      }

      // Create Razorpay order with timeout
      final checkoutResponse = await _paymentService!
          .createRazorpayOrder(
            items: cartItems,
            shippingAddressId: shippingAddressId,
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Order creation timed out. Please try again.');
            },
          );

      _currentCheckoutResponse = checkoutResponse;

      // Debug the checkout response
      print('🔍 Checkout Response Debug:');
      print('  - Amount: ${checkoutResponse.amount}');
      print('  - Order ID: ${checkoutResponse.orderId}');
      print('  - Payment Gateway Response:');
      print(
        '    - Razorpay Order ID: ${checkoutResponse.paymentGatewayResponse.orderId}',
      );
      print('    - Key ID: ${checkoutResponse.paymentGatewayResponse.keyId}');
      print(
        '    - Currency: ${checkoutResponse.paymentGatewayResponse.currency}',
      );
      print('    - Amount: ${checkoutResponse.paymentGatewayResponse.amount}');

      // Validate required fields
      if (checkoutResponse.paymentGatewayResponse.orderId.isEmpty) {
        throw Exception('Razorpay order ID is empty');
      }

      // Get the key ID, use test key if empty
      String keyId = checkoutResponse.paymentGatewayResponse.keyId;
      if (keyId.isEmpty) {
        print('⚠️ Warning: Razorpay key ID is empty, using test key');
        keyId = 'rzp_test_1DP5mmOlF5G5ag'; // Test key for development
      }

      // Validate key ID format
      if (!keyId.startsWith('rzp_test_') && !keyId.startsWith('rzp_live_')) {
        print('⚠️ Warning: Invalid Razorpay key ID format: $keyId');
        keyId = 'rzp_test_1DP5mmOlF5G5ag'; // Fallback to test key
      }

      print('🔑 Using Razorpay Key ID: $keyId');

      if (checkoutResponse.amount <= 0) {
        throw Exception('Invalid amount: ${checkoutResponse.amount}');
      }

      // Get user info
      final userInfo = await _getUserInfo();

      // Use the amount from payment gateway response to ensure consistency
      final razorpayAmount =
          checkoutResponse.paymentGatewayResponse.amount /
          100.0; // Convert from paise to rupees

      print('🔍 Amount consistency check:');
      print('  - CheckoutResponse amount: ${checkoutResponse.amount}');
      print(
        '  - PaymentGateway amount (paise): ${checkoutResponse.paymentGatewayResponse.amount}',
      );
      print('  - Razorpay amount (rupees): $razorpayAmount');

      // Open Razorpay checkout
      _razorpayManager!.openCheckout(
        orderId: checkoutResponse.paymentGatewayResponse.orderId,
        amount: razorpayAmount, // Use the amount from payment gateway response
        keyId: keyId,
        currency: checkoutResponse.paymentGatewayResponse.currency,
        name: userInfo['name'] ?? 'Customer',
        email: userInfo['email'] ?? 'customer@example.com',
        contact: userInfo['phone'] ?? '',
        description: 'Order #${checkoutResponse.orderId}',
      );
    } catch (e) {
      print('❌ Error initiating payment: $e');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Stack trace: ${StackTrace.current}');

      _showToast('Error initiating payment: $e', material.Colors.red);
    } finally {
      _paymentTimeoutTimer?.cancel();
      setState(() {
        _isProcessingPayment = false;
      });
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    print('🎉 Payment success callback');

    // Reset processing state immediately
    if (mounted) {
      setState(() {
        _isProcessingPayment = false;
      });
    }

    // Cancel timeout timer
    _paymentTimeoutTimer?.cancel();

    // Debug print all response fields to identify null values
    print('💳 PaymentID: ${response.paymentId}');

    print('🔐 Signature: ${response.signature}');

    if (_currentCheckoutResponse == null) {
      _showToast('Error: Missing order information', material.Colors.red);
      return;
    }

    // Ensure payment service is initialized
    _paymentService ??= ref.read(paymentServiceProvider);

    if (_paymentService == null) {
      _showToast('Payment service not initialized', material.Colors.red);
      return;
    }

    // Validate required fields before making the API call
    if (response.paymentId == null || response.paymentId!.isEmpty) {
      print('❌ Payment ID is null or empty');
      _showToast('Error: Payment ID is missing', material.Colors.red);
      return;
    }

    if (response.signature == null || response.signature!.isEmpty) {
      print('❌ Signature is null or empty');
      _showToast('Error: Payment signature is missing', material.Colors.red);
      return;
    }

    _showLoadingDialog('Verifying payment...');

    try {
      // Use null-aware operators and provide fallbacks
      final verificationResponse = await _paymentService!.verifyPayment(
        razorpayPaymentId: response.paymentId!,
        razorpayOrderId:
            _currentCheckoutResponse!.paymentGatewayResponse.orderId,
        razorpaySignature: response.signature!,
        internal_order_id: _currentCheckoutResponse!.orderId,
        payment_method: 'razorpay', // Provide fallback
      );

      material.Navigator.of(context).pop(); // Close loading dialog

      if (verificationResponse.success) {
        print('✅ Payment verified successfully');
        _showToast('Payment Successful!', material.Colors.green);

        // Navigate to success page or place order screen
        context.pushReplacement(
          '/placeOrder',
          extra: {
            'paymentId': response.paymentId,
            'orderId': _currentCheckoutResponse!.orderId,
            'amount': _currentCheckoutResponse!.amount,
          },
        );
      } else {
        _showToast(
          'Payment verification failed: ${verificationResponse.message}',
          material.Colors.red,
        );
      }
    } catch (e) {
      material.Navigator.of(context).pop(); // Close loading dialog
      print('❌ Payment verification error: $e');
      _showToast('Payment verification error: $e', material.Colors.red);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print('❌ Payment failed: ${response.code} - ${response.message}');

    // Reset processing state immediately
    if (mounted) {
      setState(() {
        _isProcessingPayment = false;
      });
    }

    // Cancel timeout timer
    _paymentTimeoutTimer?.cancel();

    // Check if user cancelled the payment
    if (response.code == Razorpay.PAYMENT_CANCELLED) {
      _showToast('Payment cancelled', material.Colors.orange);
    } else if (response.code == 0 &&
        (response.message?.contains('NSURLErrorDomain error -999') ?? false)) {
      // iOS Simulator webview error
      print(
        '💡 This is a known iOS Simulator issue. Try testing on a real device.',
      );
      _showToast(
        'iOS Simulator webview error. Try on a real device.',
        material.Colors.orange,
      );
    } else if (response.message?.contains('Webview error') ?? false) {
      _showToast(
        'Webview error occurred. Please try again.',
        material.Colors.red,
      );
    } else {
      _showToast('Payment Failed: ${response.message}', material.Colors.red);
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print('💳 External wallet: ${response.walletName}');
    _showToast('External Wallet: ${response.walletName}', material.Colors.blue);
  }

  void _showLoadingDialog(String message) {
    material.showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => material.AlertDialog(
            content: material.Row(
              children: [
                const material.CircularProgressIndicator(),
                const material.SizedBox(width: 20),
                material.Text(message),
              ],
            ),
          ),
    );
  }

  void _showToast(String message, material.Color backgroundColor) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: backgroundColor,
      textColor: material.Colors.white,
      fontSize: 16.0,
    );
  }

  void _showRetryDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Payment Timeout'),
            content: const Text(
              'The payment took too long to process. Would you like to try again?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Retry payment
                  final state = ref.read(checkoutControllerProvider);
                  _initiateRazorpayPayment(state);
                },
                child: const material.Text('Retry'),
              ),
            ],
          ),
    );
  }

  // Helper methods - adapt these based on your data structure
  List<CheckoutItem> _getCartItemsFromState(dynamic state) {
    // Convert your cart items to CheckoutItem format
    // This assumes state has items property with product and quantity
    if (state.items != null && state.items.isNotEmpty) {
      return state.items.map<CheckoutItem>((item) {
        return CheckoutItem(
          product: item.product.id, // Assuming product has an id field
          quantity: item.quantity,
        );
      }).toList();
    }

    // Fallback for testing - remove this in production
    return [
      CheckoutItem(product: 13, quantity: 2),
      CheckoutItem(product: 7, quantity: 1),
    ];
  }

  int _getShippingAddressId(dynamic state) {
    // TODO: Implement based on your address structure
    // You might need to parse the address ID from the selected address
    // or maintain a separate addressId field in your state

    // For now, returning a default value - update this based on your implementation
    return 1;
  }

  Future<Map<String, String>> _getUserInfo() async {
    try {
      // First try to get user info from basic user service
      final userService = ref.read(userServiceProvider);
      final userInfo = await userService.getCurrentUserInfo();

      // Debug the phone number from basic service
      print('🔍 Raw user phone from basic service: "${userInfo['phone']}"');

      String phone = userInfo['phone'] ?? '';

      // ALWAYS try to get the latest phone from profile service first
      // This ensures we get the most up-to-date phone number
      print('🔄 Fetching latest phone from profile service...');
      try {
        final editProfileService = ref.read(editProfileServiceProvider);
        final profile = await editProfileService.getCurrentProfile();
        if (profile != null &&
            profile.phoneNumber != null &&
            profile.phoneNumber!.isNotEmpty) {
          phone = profile.phoneNumber!;
          print('✅ Got updated phone from profile service: $phone');
        } else {
          print(
            '⚠️ Profile service has empty phone, using basic service phone: $phone',
          );
        }
      } catch (profileError) {
        print(
          '❌ Error getting profile, using basic service phone: $profileError',
        );
        // Keep the phone from basic service if profile service fails
      }

      // If still empty, leave it empty (Razorpay will ask user to enter)
      if (phone.isEmpty) {
        print('⚠️ Phone number is still empty, Razorpay will prompt user');
      } else {
        print('📱 Final phone number for Razorpay: $phone');
      }

      return {
        'name': userInfo['name'] ?? 'Customer',
        'email': userInfo['email'] ?? '',
        'phone': phone,
      };
    } catch (e) {
      print('❌ Error getting user info: $e');
      _showToast('Please login to continue with payment', material.Colors.red);
      context.pushReplacement('/login');
      return {'name': '', 'email': '', 'phone': ''};
    }
  }

  material.Widget _buildFieldTile({
    required String title,
    required String value,
    bool showPaymentIcon = false,
    String paymentMethod = '',
  }) {
    return material.Container(
      width: double.infinity,
      padding: const material.EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: material.BoxDecoration(
        color: material.Colors.white,
        borderRadius: material.BorderRadius.circular(12),
        border:
            showPaymentIcon && paymentMethod == 'RazorPay'
                ? material.Border.all(color: material.Colors.blue, width: 1)
                : null,
      ),
      child: material.Row(
        children: [
          if (showPaymentIcon) ...[
            material.Container(
              padding: const material.EdgeInsets.all(6),
              decoration: material.BoxDecoration(
                color: _getPaymentMethodColor(paymentMethod).withOpacity(0.1),
                borderRadius: material.BorderRadius.circular(6),
              ),
              child: material.Icon(
                _getPaymentMethodIcon(paymentMethod),
                size: 20,
                color: _getPaymentMethodColor(paymentMethod),
              ),
            ),
            const material.SizedBox(width: 12),
          ],
          material.Expanded(
            child: material.Column(
              crossAxisAlignment: material.CrossAxisAlignment.start,
              children: [
                material.Text(title, style: AppTextStyles.greybody),
                const material.SizedBox(height: 4),
                material.Text(
                  value,
                  style: AppTextStyles.csubblack,
                  overflow: material.TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const material.Icon(
            material.Icons.arrow_forward_ios,
            size: 16,
            color: material.Colors.grey,
          ),
        ],
      ),
    );
  }

  material.IconData _getPaymentMethodIcon(String method) {
    switch (method) {
      case 'RazorPay':
        return material.Icons.payment;
      case 'Stripe':
        return material.Icons.credit_card;
      case 'PayPal':
        return material.Icons.account_balance_wallet;
      default:
        return material.Icons.payment;
    }
  }

  material.Color _getPaymentMethodColor(String method) {
    switch (method) {
      case 'RazorPay':
        return material.Colors.blue;
      case 'Stripe':
        return material.Colors.purple;
      case 'PayPal':
        return material.Colors.orange;
      default:
        return material.Colors.grey;
    }
  }

  // Updated _buildCostRow method with discount styling
  material.Widget _buildCostRow(
    String label,
    String value, {
    bool bold = false,
    bool isDiscount = false,
  }) {
    final style =
        bold
            ? AppTextStyles.csubblack.copyWith(
              fontWeight: material.FontWeight.w600,
            )
            : isDiscount
            ? AppTextStyles.csubblack.copyWith(color: material.Colors.green)
            : AppTextStyles.csubblack;

    return material.Padding(
      padding: const material.EdgeInsets.symmetric(vertical: 6.0),
      child: material.Row(
        mainAxisAlignment: material.MainAxisAlignment.spaceBetween,
        children: [
          material.Text(label, style: style),
          material.Text(value, style: style),
        ],
      ),
    );
  }
}
