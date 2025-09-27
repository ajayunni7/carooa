import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/profile/controller/adress_controller.dart';
import 'package:caracess/features/profile/data/model/adress_model.dart';

import 'package:caracess/features/profile/presentation/widgets/button.dart';
import 'package:caracess/features/profile/presentation/widgets/custom_form_field.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddAdrressScreen extends ConsumerStatefulWidget {
  const AddAdrressScreen({super.key});

  @override
  ConsumerState<AddAdrressScreen> createState() => _AddAdrressScreenState();
}

class _AddAdrressScreenState extends ConsumerState<AddAdrressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _streetController = TextEditingController();
  final _line2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipCodeController = TextEditingController();
  bool _isPrimary = false;

  @override
  void dispose() {
    _streetController.dispose();
    _line2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipCodeController.dispose();
    super.dispose();
  }

  void _saveAddress() async {
    if (_formKey.currentState!.validate()) {
      final address = AdressModel(
        line1: _streetController.text.trim(),
        line2: _line2Controller.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        postalCode: _zipCodeController.text.trim(),
        country: 'India', // You can make this dynamic if needed
        isPrimary: _isPrimary,
      );

      final success = await ref
          .read(addressControllerProvider.notifier)
          .addAddress(address);

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Address added successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          final error = ref.read(addressControllerProvider).error;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error ?? 'Failed to add address'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final addressState = ref.watch(addressControllerProvider);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: Form(
            key: _formKey,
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
                          'Add Address',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.csubblack,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Street Address field
                        CustomFormField(
                          controller: _streetController,
                          hintText: 'Street Address *',
                          width: double.infinity,
                          height: 60,
                          isRequired: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter street address';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Address Line 2 field (optional)
                        CustomFormField(
                          controller: _line2Controller,
                          hintText: 'Address Line 2 (Optional)',
                          width: double.infinity,
                          height: 60,
                        ),

                        const SizedBox(height: 16),

                        // City field
                        CustomFormField(
                          controller: _cityController,
                          hintText: 'City',
                          width: double.infinity,
                          height: 60,
                          isRequired: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter city';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            // State field
                            Expanded(
                              child: CustomFormField(
                                controller: _stateController,
                                hintText: 'State',
                                width: double.infinity,
                                height: 60,
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter state';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 20),
                            // Zip Code field
                            Expanded(
                              child: CustomFormField(
                                controller: _zipCodeController,
                                hintText: 'Zip Code',
                                width: double.infinity,
                                height: 60,
                                isRequired: true,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(6),
                                ],
                                validator: (value) {
                                  final zip = value?.trim() ?? '';
                                  if (zip.isEmpty) {
                                    return 'Please enter zip code';
                                  }
                                  final pinCodeRegex = RegExp(r'^\d{6}$');
                                  if (!pinCodeRegex.hasMatch(zip)) {
                                    return 'Enter a valid 6-digit zip code';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Primary address checkbox
                        Row(
                          children: [
                            Checkbox(
                              value: _isPrimary,
                              onChanged: (value) {
                                setState(() {
                                  _isPrimary = value ?? false;
                                });
                              },
                              activeColor: AppColors.primary,
                            ),
                            const Text(
                              'Set as primary address',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),

                // Save Button
                RoundedButton(
                  text: addressState.isLoading ? 'Saving...' : 'Save',
                  onPressed: addressState.isLoading ? null : _saveAddress,
                  backgroundcolor: AppColors.primary,
                  textcolor: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
