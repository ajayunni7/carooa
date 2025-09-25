import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/profile/controller/vehicles_controller.dart';
import 'package:caracess/features/profile/data/Service/vehicle_service.dart';

import 'package:caracess/features/profile/presentation/widgets/button.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Import the bottom sheet we created
// import 'vehicle_selection_bottom_sheet.dart'; // Adjust import path as needed

class Vehicles extends ConsumerWidget {
  const Vehicles({super.key});

  void _showVehicleSelectionBottomSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const VehicleSelectionBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedVehiclesAsync = ref.watch(savedVehiclesProvider);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: SizeConfig.width(20)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Row(
                  children: [
                    Container(
                      decoration: const BoxDecoration(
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
                    const Expanded(
                      child: Text(
                        'My Vehicles',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.csubblack,
                      ),
                    ),
                    // Add refresh button
                    Container(
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                      height: SizeConfig.width(40),
                      width: SizeConfig.width(40),
                      child: IconButton(
                        onPressed: () => ref.invalidate(savedVehiclesProvider),
                        icon: const Icon(
                          Icons.refresh,
                          size: 20,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Vehicle list section
              Expanded(
                child: savedVehiclesAsync.when(
                  data: (vehicles) {
                    if (vehicles.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.directions_car_outlined,
                              size: 64,
                              color: AppColors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No vehicles added yet',
                              style: AppTextStyles.cheading.copyWith(
                                color: AppColors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Tap "Add vehicles" to get started',
                              style: AppTextStyles.greybody,
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: vehicles.length,
                      itemBuilder: (context, index) {
                        final vehicle = vehicles[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.grey.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              // Vehicle icon
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.directions_car,
                                  color: AppColors.primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${vehicle.year} ${vehicle.make} ${vehicle.model}',
                                      style: AppTextStyles.cheading.copyWith(
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Variant: ${vehicle.variant}',
                                      style: AppTextStyles.greybody,
                                    ),
                                  ],
                                ),
                              ),
                              // Delete button
                              GestureDetector(
                                onTap: () {
                                  // Show delete confirmation dialog
                                  showDialog(
                                    context: context,
                                    builder:
                                        (context) => AlertDialog(
                                          title: const Text(
                                            'Delete Vehicle',
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w600,
                                              height: 1.8,
                                            ),
                                          ),
                                          content: Text(
                                            'Are you sure you want to remove "${vehicle.year} ${vehicle.make} ${vehicle.model}" from your list?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed:
                                                  () => Navigator.pop(context),
                                              child: const Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () async {
                                                Navigator.pop(context);

                                                try {
                                                  // Show loading indicator
                                                  showDialog(
                                                    context: context,
                                                    barrierDismissible: false,
                                                    builder:
                                                        (
                                                          context,
                                                        ) => const Center(
                                                          child:
                                                              CircularProgressIndicator(),
                                                        ),
                                                  );

                                                  // Delete the vehicle using VehicleActions
                                                  await ref
                                                      .read(
                                                        vehicleActionsProvider,
                                                      )
                                                      .removeVehicle(
                                                        vehicle.id,
                                                      );

                                                  // Close loading dialog
                                                  Navigator.pop(context);

                                                  // Show success message
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        '${vehicle.year} ${vehicle.make} ${vehicle.model} removed successfully',
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                      backgroundColor:
                                                          AppColors.primary,
                                                      duration: const Duration(
                                                        seconds: 2,
                                                      ),
                                                    ),
                                                  );
                                                } catch (e) {
                                                  // Close loading dialog if it's still open
                                                  Navigator.pop(context);

                                                  // Show error message
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Failed to remove vehicle: $e',
                                                      ),
                                                      backgroundColor:
                                                          Colors.red,
                                                      duration: const Duration(
                                                        seconds: 3,
                                                      ),
                                                    ),
                                                  );
                                                  debugPrint(
                                                    'Error removing vehicle: $e',
                                                  );
                                                }
                                              },
                                              style: TextButton.styleFrom(
                                                foregroundColor: Colors.red,
                                              ),
                                              child: const Text('Delete'),
                                            ),
                                          ],
                                        ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading:
                      () => const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text(
                              'Loading vehicles...',
                              style: AppTextStyles.greybody,
                            ),
                          ],
                        ),
                      ),
                  error:
                      (err, stack) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Error loading vehicles',
                              style: AppTextStyles.cheading.copyWith(
                                color: Colors.red,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              err.toString(),
                              style: AppTextStyles.greybody,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed:
                                  () => ref.invalidate(savedVehiclesProvider),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                ),
              ),

              const SizedBox(height: 20),
              RoundedButton(
                text: 'Add vehicles',
                onPressed: () => _showVehicleSelectionBottomSheet(context, ref),
                backgroundcolor: Colors.transparent,
                textcolor: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// The bottom sheet widget (include this in the same file or create a separate file)
class VehicleSelectionBottomSheet extends ConsumerWidget {
  const VehicleSelectionBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compatibleVehicles = ref.watch(compatibleVehiclesProvider);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Align(
                alignment: Alignment.center,
                child: Text('Select Vehicle', style: AppTextStyles.cheading),
              ),
              const SizedBox(height: 16),

              // Vehicle list
              compatibleVehicles.when(
                data:
                    (vehicles) => Column(
                      children:
                          vehicles
                              .map(
                                (vehicle) => GestureDetector(
                                  onTap: () async {
                                    try {
                                      // Show loading indicator
                                      showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder:
                                            (context) => const Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                      );

                                      // Save the vehicle
                                      await ref
                                          .read(vehicleActionsProvider)
                                          .saveVehicle(vehicle.id);

                                      // Close loading dialog
                                      Navigator.pop(context);

                                      // Close bottom sheet
                                      Navigator.pop(context);

                                      // Show success message
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Vehicle added successfully!',
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                          backgroundColor: AppColors.primary,
                                          duration: Duration(seconds: 2),
                                        ),
                                      );

                                      debugPrint(
                                        'Selected vehicle: ${vehicle.id}',
                                      );
                                    } on VehicleAlreadyAddedException catch (
                                      e
                                    ) {
                                      // Close loading dialog if it's still open
                                      Navigator.pop(context);

                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            e.message,
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                          backgroundColor: Colors.orange,
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                      debugPrint(
                                        'Vehicle already added: ${e.message}',
                                      );
                                    } catch (e) {
                                      // Close loading dialog if it's still open
                                      Navigator.pop(context);

                                      // Show error message
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Vehicle already added.',
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                          backgroundColor: Colors.red,
                                          duration: Duration(seconds: 3),
                                        ),
                                      );
                                      debugPrint('Error adding vehicle: $e');
                                    }
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.grey.withOpacity(0.2),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        // Vehicle icon
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary
                                                .withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.directions_car,
                                            color: AppColors.primary,
                                            size: 24,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${vehicle.year} ${vehicle.make} ${vehicle.model}',
                                                style: AppTextStyles.cheading
                                                    .copyWith(fontSize: 16),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Variant: ${vehicle.variant}',
                                                style: AppTextStyles.greybody,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                          Icons.chevron_right,
                                          color: AppColors.grey,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                loading:
                    () => Container(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: const Center(
                        child: Column(
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Loading vehicles...'),
                          ],
                        ),
                      ),
                    ),
                error:
                    (err, stack) => Container(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Error loading vehicles',
                              style: AppTextStyles.cheading.copyWith(
                                color: Colors.red,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              err.toString(),
                              style: AppTextStyles.greybody,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed:
                                  () => ref.invalidate(
                                    compatibleVehiclesProvider,
                                  ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
