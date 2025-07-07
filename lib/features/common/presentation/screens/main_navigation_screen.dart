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
    '/profile',
  ];

  @override
  Widget build(BuildContext context) {
    final currentLocation = GoRouterState.of(context).uri.toString();
    final selectedIndex = _tabs.indexWhere(
      (tab) => currentLocation.startsWith(tab),
    );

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
            selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
            onTabChange: (index) {
              context.go(_tabs[index]);
            },
            tabs: const [
              GButton(icon: Icons.home_outlined, text: 'Home'),
              GButton(icon: Icons.shopping_cart_outlined, text: 'Cart'),
              GButton(icon: Icons.search_outlined),
              GButton(icon: Icons.store, text: 'Products'),
              GButton(icon: Icons.person_2_rounded, text: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}
