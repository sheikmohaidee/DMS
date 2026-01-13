// ignore_for_file: non_constant_identifier_names

import 'package:beez_dms/core/utils/utility.dart';
import 'package:beez_dms/features/auth/provider/auth_providers.dart';
import 'package:beez_dms/features/auth/ui/otp_verification_screen.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:beez_dms/shared/widgets/phone_input_field.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String _phoneNumber = '';
  bool _isLoading = false;

  Future<void> _checkAndSendOTP() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authService = ref.read(authServiceProvider);

      // First check if phone number exists
      final user = await authService.getUserByPhone(_phoneNumber);

      if (user == null) {
        showErrorToast("This phone number is not registered");
        return;
      }

      // const bool noCheck = true;

      // Get current device ID
      final currentDeviceId = kIsWeb ? '' : await authService.getDeviceId();

      // Check deviceId
      if (!kIsWeb && user.deviceId.isNotEmpty) {
        showErrorToast("User already logged in on another device");
        if (user.role == 'admin') {
          await showDialog<bool>(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text("Device already logged in"),
                content: const Text(
                    "Are you sure you want to reset this device login?"),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                    child: const Text("Cancel"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      ref
                          .read(userRepositoryProvider)
                          .adminForceLogout(_phoneNumber);
                      Navigator.of(context).pop(true);
                    },
                    child: const Text("Reset"),
                  ),
                ],
              );
            },
          );
        }
        return;
      }

      final verificationId = await authService.sendOTP(_phoneNumber);

      // Navigate to OTP verification screen
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OTPVerificationScreen(
              phoneNumber: _phoneNumber,
              verificationId: verificationId,
              userModel: user,
              deviceId: currentDeviceId,
            ),
          ),
        );
      }

      showSuccessToast("OTP sent to $_phoneNumber");
    } catch (e) {
      showErrorToast(e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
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
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('images/DMS.png', height: 120),
                const SizedBox(height: 60),
                Text('Welcome Back',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade300)),
                const SizedBox(height: 6),
                const Text('Login to your account',
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 40),
                PhoneInputField(
                  onChanged: (phone) => _phoneNumber = phone,
                  validator: (phone) {
                    if (phone == null || phone.isEmpty) {
                      return 'Please enter a phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                _isLoading
                    ? const CircularProgressIndicator(color: Color(0xFFF6AF67))
                    : LoginButtonWidget(
                        context,
                        title: 'Login',
                        onPressed: _checkAndSendOTP,
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget LoginButtonWidget(
  BuildContext context, {
  required String title,
  required VoidCallback onPressed,
}) {
  return ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFFF6AF67),
      minimumSize: const Size(double.infinity, 50),
    ),
    child: Text(title, style: const TextStyle(color: Colors.black)),
  );
}
