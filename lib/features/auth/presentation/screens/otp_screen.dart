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
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  String get _otpCode {
    return _otpControllers.map((controller) => controller.text).join();
  }

  void _onOtpChanged(int index, String value) {
    if (value.length == 1) {
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpCode.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter complete OTP')),
      );
      return;
    }

    final email = widget.email ?? ref.read(authProvider).pendingEmail;
    if (email == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Email not found')));
      return;
    }

    final success = await ref
        .read(authProvider.notifier)
        .verifyOtp(email, _otpCode);

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email verified successfully!')),
        );
        context.go('/home');
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ref.read(authProvider).error ?? 'OTP verification failed',
            ),
          ),
        );
      }
    }
  }

  Future<void> _resendOtp() async {
    final email = widget.email ?? ref.read(authProvider).pendingEmail;
    if (email == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Email not found')));
      return;
    }

    final success = await ref.read(authProvider.notifier).sendOtp(email);

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('OTP sent successfully!')));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ref.read(authProvider).error ?? 'Failed to resend OTP',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final email = widget.email ?? auth.pendingEmail ?? 'your email';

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
            Text('Verification', style: AppTextStyles.cheading),
            SizedBox(height: SizeConfig.width(20)),
            Text(
              'Enter the 6-digit code sent to $email',
              style: AppTextStyles.greybody,
            ),
            SizedBox(height: SizeConfig.width(20)),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    6,
                    (index) => SizedBox(
                      height: SizeConfig.width(52),
                      width: SizeConfig.width(48),
                      child: TextFormField(
                        controller: _otpControllers[index],
                        focusNode: _focusNodes[index],
                        onChanged: (value) => _onOtpChanged(index, value),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          filled: true,
                          fillColor: AppColors.white,
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: AppColors.primary),
                          ),
                        ),
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(1),
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: SizeConfig.screenWidth,
              child: ElevatedButton(
                onPressed: auth.isLoading ? null : _verifyOtp,
                child:
                    auth.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text('Verify OTP', style: AppTextStyles.csub),
              ),
            ),
            if (auth.error != null)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  auth.error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            SizedBox(height: SizeConfig.width(20)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Didn't receive the OTP? ",
                  style: AppTextStyles.blackbody,
                ),
                TextButton(
                  onPressed: auth.isLoading ? null : _resendOtp,
                  child: Text('Resend OTP', style: AppTextStyles.purplebody),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
