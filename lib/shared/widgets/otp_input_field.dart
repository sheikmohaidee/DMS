import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';

class OTPInputField extends StatelessWidget {
  final Function(String) onCompleted;
  final Function(String)? onChanged;
  final TextEditingController? controller;

  const OTPInputField({
    super.key,
    required this.onCompleted,
    this.onChanged,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 20,
        color: Colors.grey,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
    );

    return Pinput(
      length: 6,
      defaultPinTheme: defaultPinTheme,
      focusedPinTheme: defaultPinTheme.copyWith(
        decoration: defaultPinTheme.decoration!.copyWith(
          border: Border.all(color: const Color(0xFFF6AF67)),
        ),
      ),
      onCompleted: onCompleted,
      onChanged: onChanged,
      controller: controller,
      showCursor: true,
    );
  }
}
