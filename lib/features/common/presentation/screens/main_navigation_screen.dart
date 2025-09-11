import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:go_router/go_router.dart';

class MainNavigationScreen extends StatelessWidget {
  final Widget child;

  const MainNavigationScreen({super.key, required this.child});

  static final List<String> _tabs = [
    '/home',
    '/cart',
    '/search',
    '/products',
    '/orders',
  ];

  int _getSelectedIndex(String currentLocation) {
    // Debug print to see what location we're getting
    debugPrint('Current location: $currentLocation');

    // Check for exact matches first
    for (int i = 0; i < _tabs.length; i++) {
      if (currentLocation == _tabs[i]) {
        debugPrint('Exact match found at index: $i');
        return i;
      }
    }

    // Check for startsWith matches
    for (int i = 0; i < _tabs.length; i++) {
      if (currentLocation.startsWith(_tabs[i])) {
        debugPrint('StartsWith match found at index: $i');
        return i;
      }
    }

    debugPrint('No match found, defaulting to 0');
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final currentLocation = GoRouterState.of(context).uri.toString();
    final selectedIndex = _getSelectedIndex(currentLocation);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        color: AppColors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: GNav(
            gap: 8,
            color: AppColors.grey,
            backgroundColor: AppColors.white,
            padding: const EdgeInsets.all(12),
            tabBackgroundColor: Colors.deepPurple.withOpacity(0.1),
            activeColor: Colors.deepPurple,
            selectedIndex: selectedIndex,
            onTabChange: (index) {
              debugPrint('Navigating to: ${_tabs[index]}');
              context.go(_tabs[index]);
            },
            tabs: const [
              GButton(icon: Icons.home_outlined, text: 'Home'),
              GButton(icon: Icons.shopping_cart_outlined, text: 'Cart'),
              GButton(icon: Icons.search_outlined, text: 'Search'),
              GButton(icon: Icons.store, text: 'Products'),
              GButton(icon: Icons.list, text: 'Orders'),
            ],
          ),
        ),
      ),
    );
  }
}
