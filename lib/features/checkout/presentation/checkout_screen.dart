import 'dart:async';
import 'dart:convert';

import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/features/cart/controller/cart_state.dart';
import 'package:caracess/features/checkout/controller/checkout_source_provider.dart';
import 'package:caracess/features/checkout/controller/payment_controller.dart';
import 'package:caracess/features/checkout/controller/user_service_provider.dart';
import 'package:caracess/features/checkout/data/model/payment_models.dart';
import 'package:caracess/features/checkout/data/service/payment_service.dart';
import 'package:caracess/features/checkout/data/service/razorpay_manager.dart';
import 'package:caracess/features/checkout/presentation/widgets/address_bottom_sheet.dart';
import 'package:caracess/features/checkout/presentation/widgets/payment_bottom_sheet.dart';
import 'package:caracess/features/profile/data/Service/edit_profile_service.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
import 'package:caracess/shared/services/api_service.dart';
// Add this import for address controller
import 'package:caracess/features/profile/controller/adress_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/checkout/controller/checkout_controller.dart';
import 'package:caracess/features/Orders/controller/order_controller.dart';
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
  bool _addressInitialized = false; // Track if address has been auto-selected

  @override
  void initState() {
    super.initState();

    print('🔧 CheckoutScreen initState called');

    // Initialize Razorpay manager immediately
    try {
      _razorpayManager = RazorpayManager();
      print('✅ RazorpayManager created successfully');
    } catch (e) {
      print('❌ Error creating RazorpayManager: $e');
    }

    // Set up Razorpay callbacks
    if (_razorpayManager != null) {
      _razorpayManager!.onPaymentSuccess = _handlePaymentSuccess;
      _razorpayManager!.onPaymentError = _handlePaymentError;
      _razorpayManager!.onExternalWallet = _handleExternalWallet;
      print('✅ Razorpay callbacks set up');
    }

    print('🔧 CheckoutScreen initialized with Razorpay');

    // Initialize payment service and auto-fetch addresses after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        _paymentService = ref.read(paymentServiceProvider);
        print('✅ Payment service initialized');
      } catch (e) {
        print('❌ Error initializing payment service: $e');
      }

      // Auto-fetch addresses when screen loads
      _autoFetchAndSelectAddress();
    });
  }

  /// Auto-fetch addresses and select primary address
  Future<void> _autoFetchAndSelectAddress() async {
    if (_addressInitialized) return; // Prevent multiple initializations

    try {
      print('🏠 Auto-fetching addresses...');

      // Trigger address fetch
      await ref.read(addressControllerProvider.notifier).fetchAddresses();

      // Get the current address state
      final addressState = ref.read(addressControllerProvider);

      if (addressState.addresses.isNotEmpty && !addressState.isLoading) {
        // Find primary address or use first address
        final primaryAddress = addressState.addresses.firstWhere(
          (address) => address.isPrimary,
          orElse: () => addressState.addresses.first,
        );

        // Format the address string
        final fullAddress =
            "${primaryAddress.line1}, ${primaryAddress.line2}, "
            "${primaryAddress.city}, ${primaryAddress.postalCode}, "
            "${primaryAddress.state}, ${primaryAddress.country}";

        // Auto-select the address in checkout controller
        ref
            .read(checkoutControllerProvider.notifier)
            .setShippingAddress(fullAddress, addressId: primaryAddress.id);

        print(
          '✅ Auto-selected ${primaryAddress.isPrimary ? 'primary' : 'first'} address: ${primaryAddress.id}',
        );
        _addressInitialized = true;
      } else if (addressState.addresses.isEmpty && !addressState.isLoading) {
        print('⚠️ No addresses found for user');
      }
    } catch (e) {
      print('❌ Error auto-fetching addresses: $e');
      // Don't show error toast here as it might be annoying on screen load
      // The user can still manually select address if auto-fetch fails
    }
  }

  @override
  void dispose() {
    // Reset the buyNowItemProvider when the screen is disposed.
    // This ensures the next checkout session starts fresh.
    Future.microtask(() => ref.read(buyNowItemProvider.notifier).state = null);
    _paymentTimeoutTimer?.cancel();
    _razorpayManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(checkoutControllerProvider);
    final addressState = ref.watch(
      addressControllerProvider,
    ); // Watch address state
    final isBuyNow = ref.watch(buyNowItemProvider) != null;

    SizeConfig.init(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(SizeConfig.width(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      if (isBuyNow) {
                        context.pop(); // Go back to the product details screen.
                      } else {
                        context.go('/cart'); // Go back to the cart screen.
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                      height: SizeConfig.width(40),
                      width: SizeConfig.width(40),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  SizedBox(width: SizeConfig.width(100)),
                  Text('Checkout', style: AppTextStyles.csubblack),
                ],
              ),
              SizedBox(height: SizeConfig.width(25)),

              // Shipping Address with loading state
              GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: AppColors.bgColor,
                    builder:
                        (_) => AddressBottomSheet(
                          onSubmit: (fullAddress, addressId) {
                            ref
                                .read(checkoutControllerProvider.notifier)
                                .setShippingAddress(
                                  fullAddress,
                                  addressId: addressId,
                                );
                          },
                        ),
                  );
                },
                child: _buildAddressFieldTile(
                  addressState: addressState,
                  selectedAddress: state.shippingAddress,
                ),
              ),
              const SizedBox(height: 16),

              // Payment Method
              GestureDetector(
                onTap: () async {
                  await showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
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
              SizedBox(height: SizeConfig.width(20)),

              // Cost Breakdown and Place Order
              Expanded(
                child: Column(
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

                    const Divider(thickness: 1),
                    _buildCostRow('Total', state.formattedTotal, bold: true),
                    SizedBox(height: SizeConfig.width(25)),

                    const Spacer(),

                    // Loading indicator for payment processing
                    if (_isProcessingPayment) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Processing Payment...',
                              style: AppTextStyles.csubblack.copyWith(
                                color: Colors.blue[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Place Order Button
                    Opacity(
                      opacity:
                          state.shippingAddress.isNotEmpty &&
                                  state.paymentMethod.isNotEmpty &&
                                  !_isProcessingPayment
                              ? 1.0
                              : 0.5,
                      child: ElevatedButton(
                        onPressed:
                            state.shippingAddress.isNotEmpty &&
                                    state.paymentMethod.isNotEmpty &&
                                    !_isProcessingPayment
                                ? () => _handlePlaceOrder(state)
                                : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child:
                            _isProcessingPayment
                                ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Processing...',
                                      style: AppTextStyles.medium.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                )
                                : Text(
                                  'Place Order - ₹${state.total.toStringAsFixed(2)}',
                                  style: AppTextStyles.medium.copyWith(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                      ),
                    ),
                    SizedBox(height: SizeConfig.width(10)),

                    // Security info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.security,
                          color: Colors.grey,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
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

  /// Build address field tile with loading state and error handling
  Widget _buildAddressFieldTile({
    required AddressState addressState,
    required String selectedAddress,
  }) {
    String displayText;
    bool showLoading = false;
    bool showError = false;

    if (addressState.isLoading && selectedAddress.isEmpty) {
      displayText = 'Loading addresses...';
      showLoading = true;
    } else if (addressState.error != null && selectedAddress.isEmpty) {
      displayText = 'Failed to load addresses. Tap to try again.';
      showError = true;
    } else if (selectedAddress.isEmpty && addressState.addresses.isEmpty) {
      displayText = 'No addresses found. Please add one.';
    } else if (selectedAddress.isEmpty) {
      displayText = 'Select Address';
    } else {
      displayText = selectedAddress;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: showError ? Border.all(color: Colors.orange, width: 1) : null,
      ),
      child: Row(
        children: [
          // Loading indicator or address icon
          if (showLoading)
            Container(
              width: 20,
              height: 20,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          else if (showError)
            const Icon(Icons.error_outline, color: Colors.red, size: 20)
          else if (selectedAddress.isNotEmpty)
            const Icon(
              Icons.location_on_outlined,
              color: AppColors.primary,
              size: 20,
            )
          else
            const Icon(
              Icons.location_on_outlined,
              color: Colors.grey,
              size: 20,
            ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Shipping Address', style: AppTextStyles.greybody),
                const SizedBox(height: 4),
                Text(
                  displayText,
                  style: AppTextStyles.csubblack.copyWith(
                    color: showError ? Colors.orange[700] : null,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ],
      ),
    );
  }

  // Rest of your existing methods remain the same...
  // (All the payment handling methods, helper methods, etc.)

  Future<void> _handlePlaceOrder(dynamic state) async {
    print('🚀 Place order button pressed');
    print('💳 Payment method: ${state.paymentMethod}');

    if (state.paymentMethod == 'RazorPay') {
      await _initiateRazorpayPayment(state);
    } else if (state.paymentMethod == 'Stripe') {
      _showToast('Stripe payment coming soon!', Colors.orange);
    } else if (state.paymentMethod == 'PayPal') {
      _showToast('PayPal payment coming soon!', Colors.orange);
    } else {
      // For other payment methods or direct navigation
      context.push('/placeOrder');
    }
  }

  Future<void> _initiateRazorpayPayment(dynamic state) async {
    if (_isProcessingPayment) return;

    try {
      // Check if user is authenticated
      final authState = ref.read(authProvider);
      if (!authState.isAuthenticated) {
        _showToast('Please login to continue with payment', Colors.red);
        context.pushReplacement('/login');
        return;
      }

      // Ensure payment service is initialized
      _paymentService ??= ref.read(paymentServiceProvider);

      print('🔧 Payment service initialized: ${_paymentService != null}');
      print('🔧 Razorpay manager initialized: ${_razorpayManager != null}');

      if (_paymentService == null || _razorpayManager == null) {
        _showToast('Payment services not initialized', Colors.red);
        return;
      }

      setState(() {
        _isProcessingPayment = true;
      });

      // Add timeout to prevent infinite loading - increased to 20 seconds
      _paymentTimeoutTimer?.cancel();
      _paymentTimeoutTimer = Timer(const Duration(seconds: 20), () {
        if (mounted && _isProcessingPayment) {
          print('⏰ Payment timeout - resetting processing state');
          setState(() {
            _isProcessingPayment = false;
          });
          _showToast('Payment timeout. Please try again.', Colors.orange);
        }
      });

      print('🛒 Initiating Razorpay payment');

      // Get cart items from your checkout controller/state
      final cartItems = _getCartItemsFromState(state);
      final shippingAddressId = _getShippingAddressId(state);

      print('🛒 Cart items: ${cartItems.length}');
      for (int i = 0; i < cartItems.length; i++) {
        print(
          '  Item $i: Product ${cartItems[i].product}, Qty ${cartItems[i].quantity}',
        );
      }
      print('🏠 Shipping address ID: $shippingAddressId');

      if (cartItems.isEmpty) {
        throw Exception('No items in cart');
      }

      // Create Razorpay order with increased timeout
      CheckoutResponse checkoutResponse;
      try {
        print('🔄 Creating Razorpay order...');
        print('📦 Cart items count: ${cartItems.length}');
        print('🏠 Shipping address ID: $shippingAddressId');

        checkoutResponse = await _paymentService!.createRazorpayOrder(
          items: cartItems,
          shippingAddressId: shippingAddressId,
        );

        print('✅ Order creation successful!');
      } catch (e) {
        print('❌ Payment order creation failed: $e');
        print('❌ Error type: ${e.runtimeType}');

        // Backend doesn't support order creation, use direct payment
        print(
          '🔄 Backend order creation not available, using direct payment...',
        );
        final directAmount = state.total;

        checkoutResponse = CheckoutResponse(
          amount: directAmount,
          orderId: DateTime.now().millisecondsSinceEpoch,
          paymentGatewayResponse: PaymentGatewayResponse(
            orderId: '', // Empty for direct payment
            amount: (directAmount * 100).toInt(), // Convert to paise
            currency: 'INR',
            keyId: 'rzp_test_1DP5mmOlF5G5ag',
          ),
        );
        print('✅ Direct payment response created');
      }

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

      // Allow empty order ID for direct payment mode
      if (checkoutResponse.paymentGatewayResponse.orderId.isEmpty) {
        print('⚠️ Using direct payment mode (no order ID)');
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
      print('🚀 About to open Razorpay checkout...');
      print('📋 Final parameters:');
      print('  - Order ID: ${checkoutResponse.paymentGatewayResponse.orderId}');
      print('  - Amount: $razorpayAmount');
      print('  - Key ID: $keyId');
      print(
        '  - Currency: ${checkoutResponse.paymentGatewayResponse.currency}',
      );
      print('  - Name: ${userInfo['name'] ?? 'Customer'}');
      print('  - Email: ${userInfo['email'] ?? 'customer@example.com'}');
      print('  - Contact: ${userInfo['phone'] ?? ''}');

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

      print('✅ Razorpay checkout call completed');
    } catch (e) {
      print('❌ Error initiating payment: $e');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Stack trace: ${StackTrace.current}');

      // Handle specific error types
      String errorMessage = 'Error initiating payment';
      if (e.toString().contains('Order creation timed out')) {
        errorMessage = 'Order creation timed out. Please try again.';
      } else if (e.toString().contains('401') ||
          e.toString().contains('Unauthorized') ||
          e.toString().contains('Token is expired') ||
          e.toString().contains('token_not_valid') ||
          e.toString().contains('Given token not valid')) {
        errorMessage = 'Authentication failed. Please login again.';
        // Redirect to login for auth errors
        context.pushReplacement('/login');
        return;
      } else if (e.toString().contains('400') ||
          e.toString().contains('Bad Request')) {
        errorMessage = 'Invalid request. Please check your cart and try again.';
      } else if (e.toString().contains('Connection') ||
          e.toString().contains('timeout')) {
        errorMessage =
            'Network error. Please check your connection and try again.';
      } else {
        errorMessage = 'Payment initialization failed. Please try again.';
      }

      _showToast(errorMessage, Colors.red);

      // Show retry dialog for certain errors
      if (e.toString().contains('Connection') ||
          e.toString().contains('Order creation timed out') ||
          e.toString().contains('Network error') ||
          e.toString().contains('timeout')) {
        _showRetryDialog();
      }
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
    print('📦 Order ID: ${response.paymentId}');
    print('🔐 Signature: ${response.signature}');

    if (_currentCheckoutResponse == null) {
      _showToast('Error: Missing order information', Colors.red);
      return;
    }

    // Ensure payment service is initialized
    _paymentService ??= ref.read(paymentServiceProvider);

    if (_paymentService == null) {
      _showToast('Payment service not initialized', Colors.red);
      return;
    }

    // Validate required fields before making the API call
    if (response.paymentId == null || response.paymentId!.isEmpty) {
      print('❌ Payment ID is null or empty');
      _showToast('Error: Payment ID is missing', Colors.red);
      return;
    }

    // Allow null order ID for direct payments
    if (response.paymentId == null || response.paymentId!.isEmpty) {
      print('⚠️ Order ID is null or empty - using direct payment mode');
    }

    // Allow null signature for direct payments
    if (response.signature == null || response.signature!.isEmpty) {
      print('⚠️ Signature is null or empty - using direct payment mode');
    }

    // Payment successful - create order in backend
    print('✅ Payment successful - creating order in backend');
    _showLoadingDialog('Creating order...');

    // Create order in backend after successful payment
    _createOrderAfterPayment(response)
        .then((_) {
          if (mounted) {
            Navigator.pop(context); // Close loading dialog
            _showToast('Payment Successful!', AppColors.primary);

            // Navigate to success page
            context.pushReplacement(
              '/placeOrder',
              extra: {
                'paymentId': response.paymentId,
                'orderId': _currentCheckoutResponse?.orderId ?? 0,
                'amount': _currentCheckoutResponse?.amount ?? 0.0,
              },
            );
          }
        })
        .catchError((e) {
          if (mounted) {
            Navigator.pop(context); // Close loading dialog
            print('❌ Error creating order after payment: $e');

            // Check if it's an authentication error
            if (e.toString().contains('401') ||
                e.toString().contains('Authentication')) {
              _showToast(
                'Payment successful! Please login to view your order.',
                Colors.orange,
              );
            } else {
              _showToast(
                'Payment successful but order creation failed',
                Colors.orange,
              );
            }

            // Still navigate to success page since payment was successful
            context.pushReplacement(
              '/placeOrder',
              extra: {
                'paymentId': response.paymentId,
                'orderId': _currentCheckoutResponse?.orderId ?? 0,
                'amount': _currentCheckoutResponse?.amount ?? 0.0,
              },
            );
          }
        });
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
      _showToast('Payment cancelled', Colors.orange);
    } else if (response.code == 0 &&
        (response.message?.contains('NSURLErrorDomain error -999') ?? false)) {
      // iOS Simulator webview error
      print(
        '💡 This is a known iOS Simulator issue. Try testing on a real device.',
      );
      _showToast(
        'iOS Simulator webview error. Try on a real device.',
        Colors.orange,
      );
    } else if (response.message?.contains('Webview error') ?? false) {
      _showToast('Webview error occurred. Please try again.', Colors.red);
    } else if (response.message?.contains('timeout') ?? false) {
      // Android timeout error
      print('⏰ Android payment timeout detected');
      _showToast('Payment timeout. Please try again.', Colors.orange);
      _showRetryDialog();
    } else if (response.message?.contains('Payment timeout') ?? false) {
      // Generic timeout error
      print('⏰ Payment timeout detected');
      _showToast('Payment timeout. Please try again.', Colors.orange);
      _showRetryDialog();
    } else {
      _showToast('Payment Failed: ${response.message}', Colors.red);
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print('💳 External wallet: ${response.walletName}');
    _showToast('External Wallet: ${response.walletName}', Colors.blue);
  }

  void _showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Processing',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                height: 1.8,
              ),
            ),
            content: Row(
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 20),
                Text(message),
              ],
            ),
          ),
    );
  }

  void _showToast(String message, Color backgroundColor) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: backgroundColor,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  void _showRetryDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Payment Timeout',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                height: 1.8,
              ),
            ),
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
                  // Retry payment with token refresh
                  final state = ref.read(checkoutControllerProvider);
                  _retryPaymentWithTokenRefresh(state);
                },
                child: const Text('Retry'),
              ),
            ],
          ),
    );
  }

  /// Retry payment with token refresh
  Future<void> _retryPaymentWithTokenRefresh(dynamic state) async {
    try {
      // Check if user is still authenticated
      final authState = ref.read(authProvider);
      if (!authState.isAuthenticated) {
        _showToast('Please login to continue with payment', Colors.red);
        context.pushReplacement('/login');
        return;
      }

      // Force a token refresh by making a simple API call
      print('🔄 Attempting token refresh before retry...');
      final apiService = ref.read(apiServiceProvider);
      try {
        await apiService.getCurrentUserFromMeEndpoint(authState.token!);
        print('✅ Token refresh successful, retrying payment...');
      } catch (e) {
        print('❌ Token refresh failed: $e');
        _showToast('Session expired. Please login again.', Colors.red);
        context.pushReplacement('/login');
        return;
      }

      // Retry the payment
      _initiateRazorpayPayment(state);
    } catch (e) {
      print('❌ Error during payment retry: $e');
      _showToast('Failed to retry payment. Please try again.', Colors.red);
    }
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
          price: item.product.price, // Add the price field
        );
      }).toList();
    }

    // Fallback for testing - remove this in production
    return [
      CheckoutItem(product: 13, quantity: 2, price: 7999.0),
      CheckoutItem(product: 7, quantity: 1, price: 12997.0),
    ];
  }

  int _getShippingAddressId(dynamic state) {
    // Get the address ID from the checkout state
    if (state.shippingAddressId != null) {
      print(
        '🏠 Using shipping address ID from state: ${state.shippingAddressId}',
      );
      return state.shippingAddressId!;
    }

    // Fallback to address ID 4 if no address is selected
    print('🏠 No address ID in state, using fallback: 4');
    return 4;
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
      _showToast('Please login to continue with payment', Colors.red);
      context.pushReplacement('/login');
      return {'name': '', 'email': '', 'phone': ''};
    }
  }

  Widget _buildFieldTile({
    required String title,
    required String value,
    bool showPaymentIcon = false,
    String paymentMethod = '',
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            showPaymentIcon && paymentMethod == 'RazorPay'
                ? Border.all(color: Colors.blue, width: 1)
                : null,
      ),
      child: Row(
        children: [
          if (showPaymentIcon) ...[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _getPaymentMethodColor(paymentMethod).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                _getPaymentMethodIcon(paymentMethod),
                size: 20,
                color: _getPaymentMethodColor(paymentMethod),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.greybody),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppTextStyles.csubblack,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ],
      ),
    );
  }

  IconData _getPaymentMethodIcon(String method) {
    switch (method) {
      case 'RazorPay':
        return Icons.payment;
      case 'Stripe':
        return Icons.credit_card;
      case 'PayPal':
        return Icons.account_balance_wallet;
      default:
        return Icons.payment;
    }
  }

  Color _getPaymentMethodColor(String method) {
    switch (method) {
      case 'RazorPay':
        return Colors.blue;
      case 'Stripe':
        return Colors.purple;
      case 'PayPal':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  // Updated _buildCostRow method with discount styling
  Widget _buildCostRow(
    String label,
    String value, {
    bool bold = false,
    bool isDiscount = false,
  }) {
    final style =
        bold
            ? AppTextStyles.csubblack.copyWith(fontWeight: FontWeight.w600)
            : isDiscount
            ? AppTextStyles.csubblack.copyWith(color: AppColors.primary)
            : AppTextStyles.csubblack;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: style), Text(value, style: style)],
      ),
    );
  }

  /// Create order in backend after successful payment
  Future<void> _createOrderAfterPayment(PaymentSuccessResponse response) async {
    try {
      print('🔄 Creating order in backend after successful payment');

      // Check authentication status before creating order
      final authState = ref.read(authProvider);
      print(
        '🔐 Auth status before order creation: ${authState.isAuthenticated}',
      );

      if (!authState.isAuthenticated) {
        throw Exception('User not authenticated - cannot create order');
      }

      // Validate response
      if (response.paymentId == null || response.paymentId!.isEmpty) {
        throw Exception('Payment ID is null or empty');
      }

      // Get the current checkout state safely
      final checkoutState = ref.read(checkoutControllerProvider);

      final cartItems = _getCartItemsFromState(checkoutState);
      if (cartItems.isEmpty) {
        throw Exception('No items in cart');
      }

      final shippingAddressId = _getShippingAddressId(checkoutState);

      // Create order data using original cart items for price and size info
      final orderData = {
        'items':
            checkoutState.items
                .map(
                  (item) => {
                    'product': item.product.id,
                    'quantity': item.quantity,
                    'price':
                        item.product.price, // Include individual item price
                    'size': item.selectedSize, // Include size if available
                    'width': item.selectedWidth, // Include width if available
                  },
                )
                .toList(),
        'shipping_address': shippingAddressId,
        'payment_method': 'razorpay',
        'status': 'paid',
        'payment_id': response.paymentId,
        'total_amount': checkoutState.total,
        'subtotal': checkoutState.subtotal, // Include subtotal
        'shipping_cost': checkoutState.shipping, // Include shipping cost
        'tax': checkoutState.tax, // Include tax
      };

      print('📋 Order data: ${jsonEncode(orderData)}');
      print('💰 Checkout total being sent: ${checkoutState.total}');
      print('💰 Cart items count: ${checkoutState.items.length}');
      print('💰 Cart items details:');
      for (var item in checkoutState.items) {
        print(
          '  - Product ${item.product.id}: ${item.quantity}x ₹${item.product.price} = ₹${item.quantity * item.product.price}',
        );
      }
      print(
        '💰 Checkout breakdown: subtotal=${checkoutState.subtotal}, shipping=${checkoutState.shipping}, tax=${checkoutState.tax}, total=${checkoutState.total}',
      );

      // Verify payment and create order
      print('🔄 Payment successful - verifying payment and creating order...');

      try {
        // Implement payment verification
        print('🔄 Verifying payment...');

        if (_paymentService != null && _currentCheckoutResponse != null) {
          try {
            final verificationResponse = await _paymentService!.verifyPayment(
              razorpayPaymentId: response.paymentId ?? '',
              razorpayOrderId: response.paymentId ?? '',
              razorpaySignature: response.signature ?? '',
              internal_order_id: _currentCheckoutResponse!.orderId,
              payment_method: 'razorpay',
            );

            if (verificationResponse.success) {
              print('✅ Payment verification successful');
            } else {
              print(
                '❌ Payment verification failed: ${verificationResponse.message}',
              );
            }
          } catch (verificationError) {
            print('❌ Payment verification error: $verificationError');
          }
        } else {
          print(
            '⚠️ Payment service or checkout response not available for verification',
          );
        }

        // Add a small delay to allow backend webhook to process
        print('⏳ Waiting 2 seconds for backend webhook to process order...');
        await Future.delayed(const Duration(seconds: 2));

        final orderController = ref.read(orderControllerProvider.notifier);
        await orderController.refreshOrders();
        print('✅ Orders refreshed successfully');
      } catch (e) {
        print('❌ Error in payment processing: $e');
        print('⚠️ This might be why orders are being cancelled');
      }

      // Update the checkout response with a temporary order ID
      _currentCheckoutResponse = CheckoutResponse(
        amount: checkoutState.total,
        orderId: DateTime.now().millisecondsSinceEpoch, // Temporary ID
        paymentGatewayResponse: PaymentGatewayResponse(
          orderId: response.paymentId ?? '',
          amount: (checkoutState.total * 100).toInt(),
          currency: 'INR',
          keyId: 'rzp_test_1DP5mmOlF5G5ag',
        ),
      );
    } catch (e) {
      print('❌ Error creating order: $e');
      print('❌ Error type: ${e.runtimeType}');
      print('❌ Stack trace: ${StackTrace.current}');
      rethrow;
    }
  }
}
