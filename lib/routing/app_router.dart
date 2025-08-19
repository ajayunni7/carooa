import 'package:caracess/features/Orders/presentation/screens/order_details_with_orderNumber.dart';
import 'package:caracess/features/home/presentation/screens/category_Product_List_Screen.dart';
import 'package:caracess/features/profile/data/model/adress_model.dart';
import 'package:caracess/features/profile/presentation/screens/edit_adress_screen.dart';
import 'package:caracess/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:caracess/test_token_screen.dart';
import 'package:caracess/features/Orders/presentation/screens/orders_screen.dart';
import 'package:caracess/features/Orders/presentation/widgets/OrdersScreenWithOrderNumber.dart';
import 'package:caracess/features/auth/presentation/screens/forgotpass_screen.dart';
import 'package:caracess/features/auth/presentation/screens/login_screen.dart';
import 'package:caracess/features/auth/presentation/screens/otp_screen.dart';
import 'package:caracess/features/auth/presentation/screens/signup_screen.dart';
import 'package:caracess/features/checkout/presentation/checkout_screen.dart';
import 'package:caracess/features/checkout/presentation/PlaceOrderScreen.dart';
import 'package:caracess/features/checkout/presentation/widgets/successpopup.dart';
import 'package:caracess/features/common/presentation/splash_screen.dart';
import 'package:caracess/features/notifications/presentation/screens/notification_screen.dart';
import 'package:caracess/features/products/presentation/screens/product_details_screen.dart';
import 'package:caracess/features/profile/presentation/screens/add_adrress_screen.dart';
import 'package:caracess/features/profile/presentation/screens/address_screen.dart';
import 'package:caracess/data/models/product_model.dart';
import 'package:caracess/features/search/presentation/screens/search_screen.dart';
import 'package:caracess/features/wishlist/presentation/wishlist_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/common/presentation/screens/main_navigation_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/cart/presentation/screens/cart_screen.dart';
import '../features/products/presentation/screens/product_list_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/profile/presentation/screens/vehicles.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => LoginScreen()),
      GoRoute(path: '/signup', builder: (context, state) => SignupScreen()),
      GoRoute(
        path: '/forgotpass',
        builder: (context, state) => ForgotpassScreen(),
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/wishlist',
        builder: (context, state) => const WishlistScreen(),
      ),
      GoRoute(
        path: '/notification',
        builder: (context, state) => NotificationsScreen(),
      ),
      GoRoute(path: '/otp', builder: (context, state) => OtpScreen()),
      GoRoute(
        path: '/product-details',
        builder: (context, state) {
          final product = state.extra as Product;
          return ProductDetailsScreen(product: product);
        },
      ),
      GoRoute(
        path: '/address',
        builder: (context, state) {
          return AddressScreen();
        },
      ),
      GoRoute(
        path: '/add-address',
        builder: (context, state) {
          return AddAdrressScreen();
        },
      ),
      GoRoute(
        path: '/vehicles',
        builder: (context, state) {
          return const Vehicles();
        },
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) {
          return const EditProfilePage();
        },
      ),
      GoRoute(
        path: '/payment',
        builder:
            (context, state) => Scaffold(
              appBar: AppBar(title: const Text('Payment')),
              body: const Center(child: Text('Payment screen coming soon...')),
            ),
      ),
      GoRoute(
        path: '/help',
        builder:
            (context, state) => Scaffold(
              appBar: AppBar(title: const Text('Help')),
              body: const Center(child: Text('Help screen coming soon...')),
            ),
      ),
      GoRoute(
        path: '/placeOrder',
        builder: (context, state) => const PlaceOrderScreen(),
      ),
      GoRoute(
        path: '/profile-screen',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/order-with-orderNumber',
        builder: (context, state) => const OrdersScreenWithOrderNumber(),
      ),
      GoRoute(
        path: '/category-products/:categoryId',
        name: 'category-products',
        builder: (context, state) {
          final categoryId = state.pathParameters['categoryId']!;
          return CategoryProductsScreen(categoryId: categoryId);
        },
      ),

      // Add this route to your GoRouter configuration
      GoRoute(
        path: '/edit-address',
        name: 'edit-address',
        builder: (context, state) {
          final address = state.extra as AdressModel;
          return EditAddressScreen(address: address);
        },
      ),

      // If you prefer using named routes with parameters, you can also do:
      // GoRoute(
      //   path: '/edit-address/:id',
      //   name: 'edit-address',
      //   builder: (context, state) {
      //     final address = state.extra as AdressModel;
      //     return EditAddressScreen(address: address);
      //   },
      // ),

      // And then navigate like this:
      // context.pushNamed('edit-address', extra: address);
      // GoRoute(
      //   path: '/test-token',
      //   builder: (context, state) => const TestTokenScreen(),
      // ),
      ShellRoute(
        builder: (context, state, child) => MainNavigationScreen(child: child),
        routes: [
          GoRoute(path: '/home', builder: (context, state) => HomeScreen()),
          GoRoute(
            path: '/cart',
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: '/search',
            builder: (context, state) => const SearchScreen(),
          ),

          GoRoute(
            path: '/products',
            builder: (context, state) => const ProductListScreen(),
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const OrdersScreen(),
          ),
        ],
      ),
    ],
  );
});
