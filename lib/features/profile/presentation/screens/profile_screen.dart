import 'dart:convert';

import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
import 'package:caracess/features/profile/presentation/controller/profile_controller.dart';
import 'package:caracess/features/profile/presentation/widgets/profile_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh user data when profile screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authProvider.notifier).refreshUserData();
    });
  }

  Widget _buildProfileImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return Image.asset(
        'assets/images/interior.png',
        fit: BoxFit.cover,
      );
    }

    if (imageUrl.startsWith('data:image')) {
      try {
        final base64Data = imageUrl.split(',').last;
        final bytes = base64Decode(base64Data);
        return Image.memory(bytes, fit: BoxFit.cover);
      } catch (_) {
        return Image.asset(
          'assets/images/interior.png',
          fit: BoxFit.cover,
        );
      }
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Image.asset(
        'assets/images/interior.png',
        fit: BoxFit.cover,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileControllerProvider);
    // final auth = ref.watch(authProvider);

    void handleLogout() async {
      await ref.read(authProvider.notifier).logout();
      if (context.mounted) {
        context.go('/login');
      }
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(authProvider.notifier).refreshUserData();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: SizeConfig.width(20)),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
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
                  ),
                  SizedBox(height: SizeConfig.width(20)),
                  Center(
                    child: Container(
                      height: SizeConfig.width(80),
                      width: SizeConfig.width(80),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: ClipOval(
                        child: _buildProfileImage(profile.profileImageUrl),
                      ),
                    ),
                  ),
                  SizedBox(height: SizeConfig.width(20)),
                  Container(
                    width: SizeConfig.screenWidth,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Display Username/Name
                          Text(
                            profile.name.isNotEmpty ? profile.name : "Guest",
                            style: AppTextStyles.headingp,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Display Email
                              Expanded(
                                child: Text(
                                  profile.email.isNotEmpty
                                      ? profile.email
                                      : "No email",
                                  style: AppTextStyles.heading,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  context.push('/edit-profile');
                                },
                                child: const Text(
                                  'Edit',
                                  style: AppTextStyles.headingp,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // 🔧 FIXED: Proper phone number display logic
                          Row(
                            children: [
                              const SizedBox(width: 0),
                              Expanded(
                                child: Text(
                                  profile.phone.isNotEmpty
                                      ? profile.phone
                                      : "No phone number",
                                  style: AppTextStyles.heading,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  ProfileTile(
                    title: 'Address',
                    onClick: () => context.push('/address'),
                  ),
                  const SizedBox(height: 5),
                  ProfileTile(
                    title: 'Wishlist',
                    onClick: () => context.push('/wishlist'),
                  ),
                  const SizedBox(height: 5),
                  ProfileTile(
                    title: 'My Vehicle',
                    onClick: () => context.push('/vehicles'),
                  ),

                  const SizedBox(height: 5),
                  ProfileTile(
                    title: 'Help',
                    onClick: () => context.push('/help'),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: TextButton(
                      onPressed: handleLogout,
                      child: const Text(
                        'Sign Out',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
