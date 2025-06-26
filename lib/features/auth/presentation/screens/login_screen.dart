import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
import 'package:caracess/features/auth/presentation/screens/signup_screen.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: SizeConfig.width(100)),
                Text('Login', style: AppTextStyles.cheading),
                SizedBox(height: SizeConfig.width(10)),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    filled: true,
                    fillColor: AppColors.white,
                    labelText: 'Email or Phone',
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
                      onPressed: () {},
                      child: Text(
                        'Forgot Password?',
                        style: AppTextStyles.headingp,
                      ),
                    ),
                  ],
                ),
                Container(
                  width: SizeConfig.screenWidth,
                  height: SizeConfig.width(40),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Image.asset(),
                      Text(
                        'Continue With Apple',
                        style: AppTextStyles.csubblack,
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Text('Dont have an account?'),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SignupScreen(),
                          ),
                        );
                      },
                      child: Text('Sign UP'),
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
    );
  }
}
