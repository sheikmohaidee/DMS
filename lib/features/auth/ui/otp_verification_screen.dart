import 'package:beez_dms/core/utils/session_manager.dart';
import 'package:beez_dms/core/utils/utility.dart';
import 'package:beez_dms/features/auth/provider/auth_providers.dart';
import 'package:beez_dms/features/auth/ui/login_screen.dart';
import 'package:beez_dms/features/users/models/user_model.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:beez_dms/shared/widgets/landing_screen.dart';
import 'package:beez_dms/shared/widgets/otp_input_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OTPVerificationScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final String verificationId;
  final UserModel userModel;
  final String deviceId;

  const OTPVerificationScreen({
    super.key,
    required this.phoneNumber,
    required this.verificationId,
    required this.userModel,
    required this.deviceId,
  });

  @override
  ConsumerState<OTPVerificationScreen> createState() =>
      _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends ConsumerState<OTPVerificationScreen> {
  final _otpController = TextEditingController();
  bool _isLoading = false;

  Future<void> _verifyOTP() async {
    final otp = _otpController.text;
    if (otp.length != 6) {
      showErrorToast('Please enter a valid 6-digit OTP');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = ref.read(authServiceProvider);
      final userCredential = await authService.verifyOTP(
        verificationId: widget.verificationId,
        smsCode: otp,
      );

      if (userCredential.user != null) {
        await authService.updateDeviceId(
            widget.userModel.userId, widget.deviceId);

        ref.read(userProvider.notifier).setUser(widget.userModel);

        showSuccessToast('Login successful!');
        SessionManager().setUserId(widget.userModel.userId);
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => const LandingScreen()));
      } else {
        showErrorToast('Verification failed');
      }
    } catch (e) {
      showErrorToast(e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6F6B6B),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment(1, -3),
            colors: <Color>[
              Color(0xDA212121),
              Color(0x54424242),
            ],
            tileMode: TileMode.mirror,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Verify OTP',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade300)),
              const SizedBox(height: 10),
              Text(
                'OTP sent to ${widget.phoneNumber}',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 30),
              Text(
                'Enter OTP',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.grey.shade300),
              ),
              const SizedBox(height: 20),
              OTPInputField(
                controller: _otpController,
                onCompleted: (code) => _verifyOTP(),
              ),
              const SizedBox(height: 30),
              _isLoading
                  ? const CircularProgressIndicator(color: Color(0xFFF6AF67))
                  : LoginButtonWidget(context,
                      title: 'Verify OTP', onPressed: _verifyOTP),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Don\'t received OTP?',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Resend'),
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
