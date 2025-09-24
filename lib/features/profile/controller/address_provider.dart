import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/features/profile/controller/adress_controller.dart';
import 'package:caracess/features/profile/data/model/adress_model.dart';

// Simple FutureProvider for addresses (as mentioned in the feature document)
final addressesProvider = FutureProvider<List<AdressModel>>((ref) async {
  final addressController = ref.read(addressControllerProvider.notifier);
  await addressController.fetchAddresses();

  final state = ref.read(addressControllerProvider);
  if (state.error != null) {
    throw Exception(state.error);
  }

  return state.addresses;
});

// StateProvider for selected address (as mentioned in the feature document)
final selectedAddressProvider = StateProvider<AdressModel?>((ref) => null);

// Helper provider to get primary or first address
final primaryAddressProvider = Provider<AdressModel?>((ref) {
  final addressesAsync = ref.watch(addressesProvider);

  return addressesAsync.when(
    data: (addresses) {
      if (addresses.isEmpty) return null;

      // Find primary address or return first address
      try {
        return addresses.firstWhere((address) => address.isPrimary);
      } catch (e) {
        return addresses.first; // Return first if no primary found
      }
    },
    loading: () => null,
    error: (error, stack) => null,
  );
});
