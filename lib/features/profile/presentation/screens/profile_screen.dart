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

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileControllerProvider);
    final auth = ref.watch(authProvider);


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
            child:
                auth.isAuthenticated
                    ? SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: SizeConfig.width(20)),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              decoration: BoxDecoration(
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
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                              ),
                              child: Image.asset('assets/images/interior.png'),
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
                                    profile.name.isNotEmpty
                                        ? profile.name
                                        : "Guest",
                                    style: AppTextStyles.headingp,
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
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
                                        child: Text(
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
                            title: 'Payment',
                            onClick: () => context.push('/payment'),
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
                    )
                    : _buildGuestUI(context),
          ),
        ),
      ),
    );
  }

  Widget _buildGuestUI(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue[100],
                border: Border.all(color: Colors.blue, width: 3),
              ),
              child: Icon(Icons.person, size: 60, color: Colors.blue[700]),
            ),
            const SizedBox(height: 40),
            _buildButton(
              context,
              'Login',
              Colors.blue,
              Icons.login,
              () => context.push('/login'),
            ),
            const SizedBox(height: 16),
            _buildButton(
              context,
              'Sign Up',
              Colors.red,
              Icons.person_add,
              () => context.push('/signup'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(
    BuildContext context,
    String label,
    Color color,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
