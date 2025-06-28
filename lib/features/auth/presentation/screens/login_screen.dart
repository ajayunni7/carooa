import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.only(
            left: SizeConfig.width(20),
            right: SizeConfig.width(20),
          ),
          child: SizedBox(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: SizeConfig.width(50)),
                  Text('Login', style: AppTextStyles.cheading),
                  SizedBox(height: SizeConfig.width(10)),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      filled: true,
                      fillColor: AppColors.white,
                      labelText: 'Email or Phone',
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
                    obscureText: true,
                  ),
                  SizedBox(height: SizeConfig.width(20)),
                  SizedBox(
                    width: SizeConfig.screenWidth,
                    child: ElevatedButton(
                      onPressed: () {
                        ref
                            .read(authProvider.notifier)
                            .login(
                              emailController.text.trim(),
                              passwordController.text.trim(),
                            );
                      },
                      child: Text('Continue', style: AppTextStyles.csub),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(),
                      TextButton(
                        onPressed: () {
                          context.push('/forgotpass');
                        },
                        child: Text(
                          'Forgot Password?',
                          style: AppTextStyles.headingp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: SizeConfig.width(30)),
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
                        Text(
                          'Continue With Apple',
                          style: AppTextStyles.csubblack,
                        ),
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
                  SizedBox(height: SizeConfig.width(30)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Dont have an account?',
                        style: AppTextStyles.blackbody,
                      ),
                      TextButton(
                        onPressed: () {
                          context.push('/signup');
                        },
                        child: Text('Sign UP', style: AppTextStyles.purplebody),
                      ),
                    ],
                  ),
                  if (auth.error != null)
                    Text(auth.error!, style: TextStyle(color: Colors.red)),
                  if (auth.isAuthenticated)
                    Text(
                      'Login successful!',
                      style: TextStyle(color: Colors.green),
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
