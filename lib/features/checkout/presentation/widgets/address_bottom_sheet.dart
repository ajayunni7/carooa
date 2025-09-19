import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/profile/controller/adress_controller.dart';
import 'package:caracess/features/profile/data/model/adress_model.dart';
import 'package:caracess/features/profile/presentation/widgets/%20adressTile.dart';
import 'package:caracess/features/profile/presentation/widgets/adress_tile_selection.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AddressBottomSheet extends ConsumerStatefulWidget {
  final Function(String address, int addressId) onSubmit;

  const AddressBottomSheet({super.key, required this.onSubmit});

  @override
  ConsumerState<AddressBottomSheet> createState() => _AddressBottomSheetState();
}

class _AddressBottomSheetState extends ConsumerState<AddressBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedAddressId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(addressControllerProvider.notifier).fetchAddresses();
      }
    });
  }

  String? _selectedCountry;
  String? _selectedState;

  final List<String> countries = ['India', 'USA', 'UK'];
  final List<String> states = ['Kerala', 'Tamil Nadu', 'Maharashtra'];

  @override
  Widget build(BuildContext context) {
    final addressState = ref.watch(addressControllerProvider);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with title and close button
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey, width: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 32), // Balance the close button
                      Text(
                        "Shipping Address",
                        style: AppTextStyles.medium.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, size: 24),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Saved Addresses Section
                      if (addressState.isLoading)
                        Container(
                          height: SizeConfig.height(100),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (addressState.error != null)
                        Container(
                          height: SizeConfig.height(80),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Center(
                            child: Text(
                              'Error loading addresses: ${addressState.error}',
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        )
                      else if (addressState.addresses.isNotEmpty) ...[
                        Text(
                          'Saved Addresses',
                          style: AppTextStyles.medium.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          constraints: BoxConstraints(
                            maxHeight: SizeConfig.height(200),
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: addressState.addresses.length,
                            separatorBuilder:
                                (context, index) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final address = addressState.addresses[index];
                              return AddressSelectionTile(
                                address: address,
                                isSelected: _selectedAddressId == address.id,
                                onTap: () {
                                  setState(() {
                                    _selectedAddressId = address.id;
                                  });
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Location assistance text
                      Center(
                        child: Text(
                          'May be used to assist delivery',
                          style: AppTextStyles.csubheading.copyWith(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Action Buttons
                      Column(
                        children: [
                          // Use My Location Button
                          _buildActionButton(
                            text: 'Use My Location',
                            icon: Icons.my_location,
                            onTap: () {
                              // Add your location logic here
                            },
                            isPrimary: false,
                          ),
                          const SizedBox(height: 12),

                          // Add New Address Button
                          _buildActionButton(
                            text: 'Add New Address',
                            icon: Icons.add_location_alt,
                            onTap: () {
                              context.push('/add-address');
                            },
                            isPrimary: false,
                          ),
                          const SizedBox(height: 20),

                          // Confirm Button
                          _buildActionButton(
                            text: 'Confirm',
                            onTap: () {
                              if (_selectedAddressId != null) {
                                final selectedAddress = addressState.addresses
                                    .firstWhere(
                                      (addr) => addr.id == _selectedAddressId,
                                    );

                                final fullAddress =
                                    "${selectedAddress.line1}, ${selectedAddress.line2}, "
                                    "${selectedAddress.city}, ${selectedAddress.postalCode}, "
                                    "${selectedAddress.state}, ${selectedAddress.country}";

                                widget.onSubmit(
                                  fullAddress,
                                  selectedAddress.id ?? 0,
                                );
                                Navigator.pop(context);
                              } else {
                                // Show snackbar or dialog to select an address
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Please select an address or add a new one',
                                    ),
                                    backgroundColor: Colors.orange,
                                  ),
                                );
                              }
                            },
                            isPrimary: true,
                          ),
                        ],
                      ),

                      // Bottom padding for better spacing
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String text,
    required VoidCallback onTap,
    IconData? icon,
    bool isPrimary = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: SizeConfig.height(50),
      child:
          isPrimary
              ? ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shadowColor: AppColors.primary.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: Text(
                  text,
                  style: AppTextStyles.csub.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
              : OutlinedButton(
                onPressed: onTap,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.primary, width: 2.0),
                  foregroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      text,
                      style: AppTextStyles.headingp.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelStyle: AppTextStyles.csubheading,
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          fillColor: AppColors.white,
          filled: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        validator:
            (value) => value == null || value.isEmpty ? 'Enter $label' : null,
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    List<String> items,
    String? value,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelStyle: AppTextStyles.csubheading,
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          filled: true,
          fillColor: AppColors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        items:
            items
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
        onChanged: onChanged,
        validator: (value) => value == null ? 'Select $label' : null,
      ),
    );
  }
}
