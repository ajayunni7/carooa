import 'package:caracess/features/profile/data/Service/adress_services.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/features/profile/data/model/adress_model.dart';

// Provider for the AddressApiService
final addressApiServiceProvider = Provider<AddressApiService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  print(
    '🔧 Creating AddressApiService with Dio instance: ${apiService.dio.hashCode}',
  );
  print('🔧 Dio interceptors: ${apiService.dio.interceptors.length}');
  return AddressApiService(apiService.dio);
});

// State class for address management
class AddressState {
  final List<AdressModel> addresses;
  final bool isLoading;
  final String? error;

  const AddressState({
    this.addresses = const [],
    this.isLoading = false,
    this.error,
  });

  AddressState copyWith({
    List<AdressModel>? addresses,
    bool? isLoading,
    String? error,
  }) {
    return AddressState(
      addresses: addresses ?? this.addresses,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Address Controller using StateNotifier
class AddressController extends StateNotifier<AddressState> {
  final AddressApiService _apiService;

  AddressController(this._apiService) : super(const AddressState());

  // Fetch all addresses
  Future<void> fetchAddresses() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final addresses = await _apiService.fetchAddresses();
      state = state.copyWith(addresses: addresses, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Add new address
  Future<bool> addAddress(AdressModel address) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final newAddress = await _apiService.addAdress(address);
      final updatedAddresses = [...state.addresses, newAddress];
      state = state.copyWith(addresses: updatedAddresses, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // Delete address
  Future<bool> deleteAddress(int addressId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _apiService.deleteAddress(addressId);
      final updatedAddresses =
          state.addresses.where((address) => address.id != addressId).toList();
      state = state.copyWith(addresses: updatedAddresses, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // Update address
  Future<bool> updateAddress(AdressModel address) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedAddress = await _apiService.updateAddress(address);
      final updatedAddresses =
          state.addresses.map((addr) {
            return addr.id == updatedAddress.id ? updatedAddress : addr;
          }).toList();
      state = state.copyWith(addresses: updatedAddresses, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Provider for the AddressController
final addressControllerProvider =
    StateNotifierProvider<AddressController, AddressState>((ref) {
      final apiService = ref.read(addressApiServiceProvider);
      return AddressController(apiService);
    });
