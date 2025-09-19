import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SignupScreen extends ConsumerWidget {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmpasswordController =
      TextEditingController();

  SignupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
          left: SizeConfig.width(20),
          right: SizeConfig.width(20),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: SizeConfig.width(50)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                  height: SizeConfig.width(50),
                  width: SizeConfig.width(50),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    size: 20,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.width(20)),
              Text('Sign Up', style: AppTextStyles.cheading),

              SizedBox(height: SizeConfig.width(10)),
              TextField(
                controller: usernameController,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  filled: true,
                  fillColor: AppColors.white,
                  labelText: 'Name',
                  labelStyle: AppTextStyles.csubheading,
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  filled: true,
                  fillColor: AppColors.white,
                  labelText: 'Email',
                  labelStyle: AppTextStyles.csubheading,
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              TextField(
                controller: phoneController,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  filled: true,
                  fillColor: AppColors.white,
                  labelText: 'Phone',
                  labelStyle: AppTextStyles.csubheading,
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              TextField(
                controller: passwordController,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  filled: true,
                  fillColor: AppColors.white,
                  labelText: 'Password',
                  labelStyle: AppTextStyles.csubheading,
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              TextField(
                controller: confirmpasswordController,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  filled: true,
                  fillColor: AppColors.white,
                  labelText: 'Confirm Password',
                  labelStyle: AppTextStyles.csubheading,
                ),
              ),
              SizedBox(height: SizeConfig.width(20)),
              SizedBox(
                width: SizeConfig.screenWidth,
                child: ElevatedButton(
                  onPressed:
                      auth.isLoading
                          ? null
                          : () async {
                            // Validate inputs
                            if (usernameController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Username is required'),
                                ),
                              );
                              return;
                            }

                            if (emailController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Email is required'),
                                ),
                              );
                              return;
                            }

                            if (phoneController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Phone is required'),
                                ),
                              );
                              return;
                            }

                            if (passwordController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Password is required'),
                                ),
                              );
                              return;
                            }

                            if (passwordController.text.trim() !=
                                confirmpasswordController.text.trim()) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Passwords do not match'),
                                ),
                              );
                              return;
                            }

                            // Call register with new API structure
                            final success = await ref
                                .read(authProvider.notifier)
                                .register(
                                  usernameController.text.trim(),
                                  emailController.text.trim(),
                                  phoneController.text.trim(),
                                  passwordController.text.trim(),
                                );

                            if (success) {
                              // Send OTP for email verification
                              final otpSent = await ref
                                  .read(authProvider.notifier)
                                  .sendOtp(emailController.text.trim());

                              if (otpSent && context.mounted) {
                                // Navigate to OTP verification screen
                                context.push(
                                  '/otp',
                                  extra: emailController.text.trim(),
                                );
                              } else if (context.mounted) {
                                // If OTP sending fails, still navigate to home
                                context.go('/home');
                              }
                            }
                          },
                  child:
                      auth.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text('Continue', style: AppTextStyles.csub),
                ),
              ),
              if (auth.error != null)
                Text(auth.error!, style: TextStyle(color: Colors.red)),
              SizedBox(height: SizeConfig.width(20)),
              Row(
                children: [
                  const Expanded(
                    child: Divider(
                      thickness: 1,
                      color: Colors.black54,
                      endIndent: 12,
                    ),
                  ),
                  const Text('Or Sign Up with', style: AppTextStyles.heading),
                  const Expanded(
                    child: Divider(
                      thickness: 1,
                      color: Colors.black54,
                      indent: 12,
                    ),
                  ),
                ],
              ),
              SizedBox(height: SizeConfig.width(20)),
              Container(
                width: SizeConfig.screenWidth,
                height: SizeConfig.width(40),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    SizedBox(width: SizeConfig.width(20)),
                    Image.asset('assets/icons/apple.png'),
                    SizedBox(width: SizeConfig.width(50)),
                    Text('Continue With Apple', style: AppTextStyles.csubblack),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.width(10)),
              Container(
                width: SizeConfig.screenWidth,
                height: SizeConfig.width(40),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    SizedBox(width: SizeConfig.width(20)),
                    Image.asset('assets/icons/google.png'),
                    SizedBox(width: SizeConfig.width(50)),
                    Text(
                      'Continue With Google',
                      style: AppTextStyles.csubblack,
                    ),
                  ],
                ),
              ),
              SizedBox(height: SizeConfig.width(20)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account?',
                    style: AppTextStyles.blackbody,
                  ),
                  TextButton(
                    onPressed: () {
                      context.push('/login');
                    },
                    child: Text('Login', style: AppTextStyles.purplebody),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
