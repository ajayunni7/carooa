import 'package:caracess/features/profile/controller/vehicles_controller.dart';
import 'package:caracess/features/home/controller/categories_controller.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FilterBottomSheets {
  /// Sort By Modal
  static Future<String?> openSortBy(
    BuildContext context, {
    String initialSort = 'Recommended',
  }) async {
    List<String> sortOptions = [
      'Recommended',
      'Newest',
      'Lowest - Highest Price',
      'Highest - Lowest Price',
    ];
    String selectedSort = initialSort;

    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFFF3F3F7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _header(
                    context,
                    'Sort by',
                    () => selectedSort = "",
                    setModalState,
                  ),
                  const SizedBox(height: 20),
                  ...sortOptions.map((option) {
                    final bool isSelected = option == selectedSort;
                    return _selectableItem(
                      title: option,
                      isSelected: isSelected,
                      onTap: () => Navigator.pop(context, option),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Price Filter Modal
  static Future<RangeValues?> openPriceFilter(
    BuildContext context, {
    RangeValues initialRange = const RangeValues(0, 100000),
  }) async {
    // Ensure the initial range is within bounds
    RangeValues tempRange = RangeValues(
      initialRange.start.clamp(0.0, 100000.0),
      initialRange.end.clamp(0.0, 100000.0),
    );

    return showModalBottomSheet<RangeValues>(
      context: context,
      backgroundColor: const Color(0xFFF3F3F7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _header(
                    context,
                    'Price',
                    () => tempRange = const RangeValues(0, 100000),
                    setModalState,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _priceInput(tempRange.start.toInt().toString()),
                      _priceInput(tempRange.end.toInt().toString()),
                    ],
                  ),
                  const SizedBox(height: 30),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      thumbShape: const OutlinedThumbShape(
                        thumbRadius: 32,
                        outlineWidth: 5,
                        outlineColor: Color(0xFF6C3EEC),
                        fillColor: Colors.white,
                      ),
                    ),
                    child: RangeSlider(
                      values: tempRange,
                      min: 0,
                      max: 100000,
                      divisions: 100,
                      onChanged:
                          (newRange) =>
                              setModalState(() => tempRange = newRange),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context, tempRange),
                    child: const Text(
                      'Apply',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Car Selection Modal
  static Future<String?> toggleCarFilter(
    BuildContext context, {
    Color titleColor = Colors.black,
    String initialCar = '',
  }) async {
    String selectedCar = initialCar;

    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFFF3F3F7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Consumer(
          builder: (context, ref, child) {
            final compatibleVehiclesAsync = ref.watch(
              compatibleVehiclesProvider,
            );

            return compatibleVehiclesAsync.when(
              data: (compatibleVehicles) {
                if (compatibleVehicles.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _header(
                          context,
                          'Choose Your Car',
                          () => selectedCar = "",
                          (setModalState) {},
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'No vehicles found.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                }

                return StatefulBuilder(
                  builder: (context, setModalState) {
                    return Container(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.7,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: _header(
                              context,
                              'Choose Your Car',
                              () => selectedCar = "",
                              setModalState,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: compatibleVehicles.length,
                              itemBuilder: (context, index) {
                                final vehicle = compatibleVehicles[index];
                                final carName =
                                    '${vehicle.year} ${vehicle.make} ${vehicle.model} ${vehicle.variant}';
                                final bool isSelected = carName == selectedCar;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 4,
                                  ),
                                  child: _selectableItem(
                                    title: carName,
                                    isSelected: isSelected,
                                    onTap:
                                        () => Navigator.pop(context, carName),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              loading:
                  () => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _header(
                          context,
                          'Choose Your Car',
                          () => selectedCar = "",
                          (setModalState) {},
                        ),
                        const SizedBox(height: 20),
                        const CircularProgressIndicator(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
              error:
                  (error, stack) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _header(
                          context,
                          'Choose Your Car',
                          () => selectedCar = "",
                          (setModalState) {},
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Error loading vehicles: $error',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  ),
            );
          },
        );
      },
    );
  }

  /// Category Filter Modal
  static Future<int?> openCategoryFilter(
    BuildContext context, {
    int? initialCategoryId,
  }) async {
    int? selectedCategoryId = initialCategoryId;

    return showModalBottomSheet<int>(
      context: context,
      backgroundColor: const Color(0xFFF3F3F7),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Consumer(
          builder: (context, ref, child) {
            final categoriesState = ref.watch(categoriesControllerProvider);

            // Trigger categories loading if not already loaded
            if (categoriesState.categories.isEmpty &&
                !categoriesState.isLoading) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ref.read(categoriesControllerProvider.notifier).getCategories();
              });
            }

            // Handle loading state
            if (categoriesState.isLoading) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _header(
                      context,
                      'Select Category',
                      () => selectedCategoryId = null,
                      (setModalState) {},
                    ),
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            }

            // Handle error state
            if (categoriesState.error != null) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _header(
                      context,
                      'Select Category',
                      () => selectedCategoryId = null,
                      (setModalState) {},
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Error loading categories: ${categoriesState.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: Colors.red),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            }

            // Handle empty categories
            if (categoriesState.categories.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _header(
                      context,
                      'Select Category',
                      () => selectedCategoryId = null,
                      (setModalState) {},
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'No categories found.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            }

            // Show categories
            return StatefulBuilder(
              builder: (context, setModalState) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _header(context, 'Select Category', () {
                        print(
                          '🔍 BottomSheet: Clear button tapped, returning null',
                        );
                        Navigator.pop(context, null);
                      }, setModalState),
                      const SizedBox(height: 20),
                      // Add "All Categories" option
                      _selectableItem(
                        title: 'All Categories',
                        isSelected: selectedCategoryId == null,
                        onTap: () {
                          print(
                            '🔍 BottomSheet: All Categories tapped, returning null',
                          );
                          Navigator.pop(context, null);
                        },
                      ),
                      ...categoriesState.categories.map((category) {
                        final bool isSelected =
                            category.id == selectedCategoryId;
                        return _selectableItem(
                          title: category.name,
                          isSelected: isSelected,
                          onTap: () {
                            print(
                              '🔍 BottomSheet: Category ${category.name} (ID: ${category.id}) tapped',
                            );
                            Navigator.pop(context, category.id);
                          },
                        );
                      }),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  /// Shared Header Widget
  static Widget _header(
    BuildContext context,
    String title,
    VoidCallback onClear,
    Function setModalState,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => setModalState(onClear),
          child: const Text(
            'Clear',
            style: TextStyle(fontSize: 16, color: Colors.black54),
          ),
        ),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: const Icon(Icons.close, color: Colors.black54),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  /// Shared Item Widget
  static Widget _selectableItem({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
            if (isSelected) const Icon(Icons.check, color: Colors.white),
          ],
        ),
      ),
    );
  }

  /// Price Input Widget
  static Widget _priceInput(String value) {
    return Container(
      width: 170,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        value,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: Colors.black,
        ),
      ),
    );
  }
}

class OutlinedThumbShape extends SliderComponentShape {
  final double thumbRadius;
  final double outlineWidth;
  final Color outlineColor;
  final Color fillColor;

  const OutlinedThumbShape({
    this.thumbRadius = 60,
    this.outlineWidth = 15,
    this.outlineColor = AppColors.primary,
    this.fillColor = Colors.white,
  });

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      Size.fromRadius(thumbRadius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    // Draw outline
    final Paint outlinePaint =
        Paint()
          ..color = outlineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = outlineWidth;

    // Draw fill
    final Paint fillPaint =
        Paint()
          ..color = fillColor
          ..style = PaintingStyle.fill;

    canvas.drawCircle(center, thumbRadius, fillPaint);
    canvas.drawCircle(center, thumbRadius, outlinePaint);
  }
}
