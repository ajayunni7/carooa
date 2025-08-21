import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PlaceOrderScreen extends StatelessWidget {
  const PlaceOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Column(
        children: [
          // Top section (icon area)
          const Expanded(
            flex: 3,
            child: Center(
              child: Image(image: AssetImage('assets/images/orderplaced.png')),
            ),
          ),

          // Bottom curved container
          Container(
            width: double.infinity,
            height: 370,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Order Placed\nSuccessfully',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'You will receive an email/message\nconfirmation',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.black),
                  ),
                  const SizedBox(height: 35),

                  // Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        try {
                          // Option 1: Use go() to replace current route (RECOMMENDED)
                          context.go('/orders');
                        } catch (e) {
                          // Fallback: Clear stack and navigate
                          print('Navigation error: $e');
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/orders',
                            (route) => false,
                          );
                        }
                      },

                      child: const Text(
                        'See Order Details',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
