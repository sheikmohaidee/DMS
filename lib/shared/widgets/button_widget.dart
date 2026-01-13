// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';

Widget ButtonWidget(
  BuildContext context, {
  required String text,
  required VoidCallback onPressed,
  required bool isEnabled,
}) {
  return ElevatedButton(
    style: ButtonStyle(
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      backgroundColor: WidgetStatePropertyAll(Colors.grey.shade800),
      foregroundColor: const WidgetStatePropertyAll(Colors.white),
    ),
    onPressed: isEnabled ? onPressed : null,
    child: Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: text.isEmpty
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: FittedBox(child: Text(text)),
            ),
    ),
  );
}
