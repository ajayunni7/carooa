import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  Future<void> _handleLogin() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please fill in all fields',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      return;
    }

    // Basic email validation
    final email = emailController.text.trim();
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email) && !RegExp(r'^\d{10}$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter a valid email or phone number',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      return;
    }

    // Clear any previous errors
    ref.read(authProvider.notifier).clearError();

    await ref
        .read(authProvider.notifier)
        .login(emailController.text.trim(), passwordController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    // Handle navigation and error display
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (auth.isAuthenticated) {
        // Navigate to home screen on successful login
        context.go('/home');
      } else if (auth.error != null &&
          auth.error!.isNotEmpty &&
          !auth.isLoading) {
        // Prevent multiple SnackBars
        final messenger = ScaffoldMessenger.of(context);
        // messenger.clearSnackBars();
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              auth.error!,
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: AppColors.primary,
            duration: const Duration(seconds: 3),
          ),
        );
        ref.read(authProvider.notifier).clearError();
        // Dismiss keyboard to avoid repeated submissions
        FocusScope.of(context).unfocus();
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.go('/home');
          },
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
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
                  const Text('Login', style: AppTextStyles.cheading),
                  SizedBox(height: SizeConfig.width(10)),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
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
                    decoration: const InputDecoration(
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
                      onPressed: auth.isLoading ? null : _handleLogin,
                      child:
                          auth.isLoading
                              ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : const Text('Continue', style: AppTextStyles.csub),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(),
                      TextButton(
                        onPressed: () {
                          context.push('/forgotpass');
                        },
                        child: const Text(
                          'Forgot Password?',
                          style: AppTextStyles.headingp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: SizeConfig.width(30)),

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
                        Image.asset('assets/icons/apple.png'),
                        SizedBox(width: SizeConfig.width(50)),
                        const Text(
                          'Continue With Apple',
                          style: AppTextStyles.csubblack,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: SizeConfig.width(10)),
                  GestureDetector(
                    onTap: () async {
                      // Clear old error state
                      ref.read(authProvider.notifier).clearError();

                      // Start Google Sign-In
                      await ref.read(authProvider.notifier).loginWithGoogle();

                      final authState = ref.read(authProvider);

                      if (authState.isAuthenticated) {
                        // Navigate to home after successful sign-in
                        context.go('/home');
                      } else if (authState.error != null &&
                          authState.error!.isNotEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(authState.error!),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      }
                    },
                    child: Container(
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
                  ),

                  SizedBox(height: SizeConfig.width(30)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Dont have an account?',
                        style: AppTextStyles.blackbody,
                      ),
                      TextButton(
                        onPressed: () {
                          context.push('/signup');
                        },
                        child: const Text('Sign UP', style: AppTextStyles.purplebody),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
