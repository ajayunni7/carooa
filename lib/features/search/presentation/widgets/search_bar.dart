import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';

class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final void Function(String) onSearch;
  final void Function(String)? onChanged;

  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.onSearch,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search, // shows "Search" on keyboard
      onChanged: (query) {
        if (query.trim().isNotEmpty) {
          onSearch(query.trim()); // 🔁 Real-time search on each keystroke
        }
      },
      onSubmitted: (query) {
        if (query.trim().isNotEmpty) {
          onSearch(query.trim()); // only fires when Enter/Search is pressed
        }
      },
      decoration: InputDecoration(
        hintText: 'Search products...',
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(16),
        ),
        prefixIcon: Image.asset('assets/icons/search.png'),
        filled: true,
        fillColor: AppColors.white,

        // 🔥 No suffixIcon here
      ),
    );
  }
}
