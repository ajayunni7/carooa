import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('AutoParts', style: TextStyle(color: Colors.white)),
        actions: const [
          Icon(Icons.person, color: Colors.white),
          SizedBox(width: 12),
          Icon(Icons.shopping_cart, color: Colors.white),
          SizedBox(width: 12),
        ],
        leading: const Icon(Icons.menu, color: Colors.white),
      ),
      body: Text(''),
    );
  }
}
