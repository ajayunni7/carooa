import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/profile/presentation/controller/profile_controller.dart';
import 'package:caracess/features/profile/presentation/widgets/profile_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    final controller = ref.read(profileControllerProvider.notifier);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child:
            profile.isLoggedIn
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
                          child: Icon(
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
                          decoration: BoxDecoration(shape: BoxShape.circle),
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
                              Text(profile.name, style: AppTextStyles.headingp),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    profile.email,
                                    style: AppTextStyles.heading,
                                  ),
                                  Text('Edit', style: AppTextStyles.headingp),
                                ],
                              ),
                              Text('8796256321'),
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
                      ProfileTile(title: 'Wishlist'),
                      const SizedBox(height: 5),
                      ProfileTile(title: 'Payment'),
                      const SizedBox(height: 5),
                      ProfileTile(title: 'Help'),

                      const SizedBox(height: 20),
                      Center(
                        child: TextButton(
                          onPressed: () => context.push('/login'),
                          child: Text(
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
                : Center(
                  child: TextButton(
                    onPressed: () => context.push('/login'),
                    child: Text('Login', style: AppTextStyles.csubblack),
                  ),
                ),
      ),
    );
  }
}
