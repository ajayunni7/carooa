import 'package:caracess/features/profile/data/Service/vehicle_service.dart';
import 'package:caracess/features/profile/data/model/Vehicle_Model.dart';
import 'package:caracess/features/profile/data/model/saved_vehicles.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Service provider
final vehicleServiceProvider = Provider<VehicleService>((ref) {
  final apiService = ref.read(apiServiceProvider);
  return VehicleService(apiService.dio);
});

// Compatible vehicles provider
final compatibleVehiclesProvider = FutureProvider<List<CompatibleVehicle>>((
  ref,
) async {
  return ref.read(vehicleServiceProvider).fetchCompatibleVehicles();
});

// Saved vehicles provider
final savedVehiclesProvider = FutureProvider<List<SavedVehicle>>((ref) async {
  return ref.read(vehicleServiceProvider).fetchSavedVehicles();
});

// Vehicle actions provider
final vehicleActionsProvider = Provider<VehicleActions>((ref) {
  return VehicleActions(ref);
});

class VehicleActions {
  final Ref _ref;
  VehicleActions(this._ref);

  Future<void> saveVehicle(int variantId) async {
    await _ref.read(vehicleServiceProvider).saveVehicle(variantId);
    _ref.invalidate(savedVehiclesProvider);
  }

  Future<void> removeVehicle(int vehicleId) async {
    await _ref.read(vehicleServiceProvider).removeSavedVehicle(vehicleId);
    _ref.invalidate(savedVehiclesProvider);
  }
}
