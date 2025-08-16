// import 'package:caracess/features/profile/controller/vehicles_controller.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class AddVehicleBottomSheet extends ConsumerWidget {
//   const AddVehicleBottomSheet({super.key, required this.onVehicleAdded});

//   final Future<void> Function() onVehicleAdded;

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final compatibleVehicles = ref.watch(compatibleVehiclesProvider);

//     return Container(
//       height: MediaQuery.of(context).size.height * 0.7,
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 'Add Vehicle',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               IconButton(
//                 onPressed: () => Navigator.pop(context),
//                 icon: const Icon(Icons.close),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Expanded(
//             child: compatibleVehicles.when(
//               data:
//                   (vehicles) => ListView.builder(
//                     itemCount: vehicles.length,
//                     itemBuilder: (context, index) {
//                       final vehicle = vehicles[index];
//                       return Card(
//                         child: ListTile(
//                           title: Text(
//                             '${vehicle.year} ${vehicle.make} ${vehicle.model}',
//                             style: const TextStyle(fontWeight: FontWeight.w600),
//                           ),
//                           subtitle: Text('Variant: ${vehicle.variant}'),
//                           trailing: const Icon(Icons.add_circle_outline),
//                           onTap: () async {
//                             try {
//                               // Show loading indicator
//                               showDialog(
//                                 context: context,
//                                 barrierDismissible: false,
//                                 builder:
//                                     (context) => const Center(
//                                       child: CircularProgressIndicator(),
//                                     ),
//                               );

//                               // Option 1: Using VehicleActions (recommended)
//                               await ref
//                                   .read(vehicleActionsProvider)
//                                   .saveVehicle(vehicle.id);

//                               // Option 2: Using SavedVehiclesNotifier (alternative)
//                               // await ref.read(savedVehiclesNotifierProvider.notifier).saveVehicle(vehicle.id);

//                               // Close loading dialog
//                               Navigator.pop(context);

//                               // Close bottom sheet
//                               Navigator.pop(context);

//                               // Call the callback
//                               await onVehicleAdded();

//                               // Show success message
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(
//                                   content: Text('Vehicle added successfully!'),
//                                   backgroundColor: Colors.green,
//                                 ),
//                               );
//                             } catch (e) {
//                               // Close loading dialog if it's still open
//                               Navigator.pop(context);

//                               // Show error message
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: Text('Failed to add vehicle: $e'),
//                                   backgroundColor: Colors.red,
//                                 ),
//                               );
//                             }
//                           },
//                         ),
//                       );
//                     },
//                   ),
//               loading: () => const Center(child: CircularProgressIndicator()),
//               error:
//                   (err, stack) => Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Icon(Icons.error, color: Colors.red, size: 48),
//                         const SizedBox(height: 16),
//                         Text('Error loading vehicles: $err'),
//                         const SizedBox(height: 16),
//                         ElevatedButton(
//                           onPressed:
//                               () => ref.invalidate(compatibleVehiclesProvider),
//                           child: const Text('Retry'),
//                         ),
//                       ],
//                     ),
//                   ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Alternative version using the SavedVehiclesNotifier approach
// class AddVehicleBottomSheetWithNotifier extends ConsumerWidget {
//   const AddVehicleBottomSheetWithNotifier({
//     super.key,
//     required this.onVehicleAdded,
//   });

//   final Future<void> Function() onVehicleAdded;

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final compatibleVehicles = ref.watch(compatibleVehiclesProvider);

//     return Container(
//       height: MediaQuery.of(context).size.height * 0.7,
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 'Add Vehicle',
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               IconButton(
//                 onPressed: () => Navigator.pop(context),
//                 icon: const Icon(Icons.close),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Expanded(
//             child: compatibleVehicles.when(
//               data:
//                   (vehicles) => ListView.builder(
//                     itemCount: vehicles.length,
//                     itemBuilder: (context, index) {
//                       final vehicle = vehicles[index];
//                       return Card(
//                         child: ListTile(
//                           title: Text(
//                             '${vehicle.year} ${vehicle.make} ${vehicle.model}',
//                             style: const TextStyle(fontWeight: FontWeight.w600),
//                           ),
//                           subtitle: Text('Variant: ${vehicle.variant}'),
//                           trailing: const Icon(Icons.add_circle_outline),
//                           onTap: () async {
//                             try {
//                               // Using the SavedVehiclesNotifier approach
//                               await ref
//                                   .read(savedVehiclesNotifierProvider.notifier)
//                                   .saveVehicle(vehicle.id);

//                               Navigator.pop(context);
//                               await onVehicleAdded();

//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(
//                                   content: Text('Vehicle added successfully!'),
//                                   backgroundColor: Colors.green,
//                                 ),
//                               );
//                             } catch (e) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: Text('Failed to add vehicle: $e'),
//                                   backgroundColor: Colors.red,
//                                 ),
//                               );
//                             }
//                           },
//                         ),
//                       );
//                     },
//                   ),
//               loading: () => const Center(child: CircularProgressIndicator()),
//               error:
//                   (err, stack) => Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Icon(Icons.error, color: Colors.red, size: 48),
//                         const SizedBox(height: 16),
//                         Text('Error loading vehicles: $err'),
//                         const SizedBox(height: 16),
//                         ElevatedButton(
//                           onPressed:
//                               () => ref.invalidate(compatibleVehiclesProvider),
//                           child: const Text('Retry'),
//                         ),
//                       ],
//                     ),
//                   ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
