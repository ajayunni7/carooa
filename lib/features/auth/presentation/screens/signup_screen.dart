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
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                  height: SizeConfig.width(50),
                  width: SizeConfig.width(50),
                  child: const Icon(
                    Icons.arrow_back_ios_new,
                    size: 20,
                    color: Colors.black,
                  ),
                ),
              ),
              SizedBox(height: SizeConfig.width(20)),
              const Text('Sign Up', style: AppTextStyles.cheading),

              SizedBox(height: SizeConfig.width(10)),
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(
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
                decoration: const InputDecoration(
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
                decoration: const InputDecoration(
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
                decoration: const InputDecoration(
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
                decoration: const InputDecoration(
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
                  onPressed: () async {
                    final success = await ref
                        .read(authProvider.notifier)
                        .register(
                          usernameController.text.trim(),
                          emailController.text.trim(),
                          phoneController.text.trim(),
                          passwordController.text.trim(),
                        );
                    if (success) {
                      context.pushNamed(
                        'email-verification',
                        extra: emailController.text.trim(),
                      );
                    }
                  },
                  child: const Text('Continue', style: AppTextStyles.csub),
                ),
              ),
              if (auth.error != null)
                Text(auth.error!, style: const TextStyle(color: Colors.red)),
              SizedBox(height: SizeConfig.width(20)),
              const Row(
                children: [
                  Expanded(
                    child: Divider(
                      thickness: 1,
                      color: Colors.black54,
                      endIndent: 12,
                    ),
                  ),
                  Text('Or Sign Up with', style: AppTextStyles.heading),
                  Expanded(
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
                    const Text('Continue With Apple', style: AppTextStyles.csubblack),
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
                    const Text(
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
                  const Text(
                    'Already have an account?',
                    style: AppTextStyles.blackbody,
                  ),
                  TextButton(
                    onPressed: () {
                      context.push('/login');
                    },
                    child: const Text('Login', style: AppTextStyles.purplebody),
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
