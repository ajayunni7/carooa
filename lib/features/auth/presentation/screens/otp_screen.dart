import 'package:caracess/core/utils/size_config.dart';
import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
import 'package:caracess/shared/themes/colors.dart';
import 'package:caracess/shared/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String? email;
  const OtpScreen({super.key, this.email});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpControllers = List.generate(4, (_) => TextEditingController());
  final _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 4; i++) {
      _otpControllers[i].addListener(() {
        if (_otpControllers[i].text.length == 1 && i < 3) {
          _focusNodes[i + 1].requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _submit() async {
    final otp = _otpControllers.map((c) => c.text).join();
    if (otp.length == 4 && widget.email != null) {
      final success = await ref
          .read(authProvider.notifier)
          .verifyEmail(widget.email!, otp);
      if (success) {
        await showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text(
                  'Success!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1.8,
                  ),
                ),
                content: const Text(
                  'Your email has been verified successfully.',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('OK'),
                  ),
                ],
              ),
        );
        if (mounted) {
          context.go('/login');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    ref.listen<AuthState>(authProvider, (_, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(next.error!)));
      }
    });

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
          left: SizeConfig.width(20),
          right: SizeConfig.width(20),
        ),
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
            const Text('Verification', style: AppTextStyles.cheading),
            SizedBox(height: SizeConfig.width(20)),
            Text(
              widget.email != null
                  ? 'Enter the OTP sent to ${widget.email}'
                  : 'Enter the OTP sent to your email/mobile number.',
              style: AppTextStyles.greybody,
            ),
            SizedBox(height: SizeConfig.width(20)),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(4, (index) {
                    return SizedBox(
                      height: SizeConfig.width(52),
                      width: SizeConfig.width(48),
                      child: TextFormField(
                        controller: _otpControllers[index],
                        focusNode: _focusNodes[index],
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          filled: true,
                          fillColor: AppColors.white,
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.primary),
                          ),
                        ),
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(1),
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
            SizedBox(
              width: SizeConfig.screenWidth,
              child: ElevatedButton(
                onPressed: authState.isLoading ? null : _submit,
                child:
                    authState.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Continue', style: AppTextStyles.csub),
              ),
            ),
            SizedBox(height: SizeConfig.width(20)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Didn't receive the OTP? ",
                  style: AppTextStyles.blackbody,
                ),
                TextButton(
                  onPressed: () {},
                  // auth.isLoading ? null : _resendOtp,
                  child: const Text('Resend OTP', style: AppTextStyles.purplebody),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
