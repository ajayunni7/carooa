import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/profile/controller/adress_controller.dart';
import 'package:caracess/features/profile/presentation/widgets/%20adressTile.dart';

import 'package:caracess/features/profile/presentation/widgets/button.dart';

import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AddressScreen extends ConsumerStatefulWidget {
  const AddressScreen({super.key});

  @override
  ConsumerState<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends ConsumerState<AddressScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch addresses when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(addressControllerProvider.notifier).fetchAddresses();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final addressState = ref.watch(addressControllerProvider);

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
                        'Address',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.csubblack,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Show error message if there's an error
              if (addressState.error != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          addressState.error!,
                          style: const TextStyle(color: AppColors.primary),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          ref
                              .read(addressControllerProvider.notifier)
                              .clearError();
                        },
                        icon: const Icon(Icons.close, color: Colors.red),
                      ),
                    ],
                  ),
                ),

              // Show loading indicator
              if (addressState.isLoading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              else
                // Show addresses list
                Expanded(
                  child:
                      addressState.addresses.isEmpty
                          ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.location_off_outlined,
                                  size: 64,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No addresses found',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Add your first address to get started',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          )
                          : RefreshIndicator(
                            onRefresh: () async {
                              await ref
                                  .read(addressControllerProvider.notifier)
                                  .fetchAddresses();
                            },
                            child: ListView.builder(
                              itemCount: addressState.addresses.length,
                              itemBuilder: (context, index) {
                                final address = addressState.addresses[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: AdressTile(address: address),
                                );
                              },
                            ),
                          ),
                ),

              // Add New Address Button
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: RoundedButton(
                  text: 'Add New Address',
                  onPressed: () => context.push('/add-address'),
                  backgroundcolor: Colors.transparent,
                  textcolor: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
