// widgets/signature_pad.dart
import 'dart:typed_data';
import 'dart:convert';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:signature/signature.dart';

import '../repositories/delivery_confirmation_repository.dart';

class SignaturePad extends ConsumerStatefulWidget {
  final String orderId;

  const SignaturePad({super.key, required this.orderId});

  @override
  ConsumerState<SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends ConsumerState<SignaturePad> {
  final SignatureController _controller = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<String?> _exportSignature() async {
    if (_controller.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a signature first')),
      );
      return null;
    }

    final Uint8List? data = await _controller.toPngBytes(height: 300);
    if (data == null) return null;

    return 'data:image/png;base64,${base64Encode(data)}';
  }

  Future<void> _saveSignature() async {
    final signature = await _exportSignature();
    if (signature == null) return;

    try {
      await ref.read(deliveryConfirmationRepositoryProvider).saveConfirmation(
            orderId: widget.orderId,
            signatureImage: signature,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Signature saved successfully')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving signature: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(
        title: 'Signature Pad',
        isVisibleBackArrow: false,
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Please sign below to confirm delivery',
              style: TextStyle(fontSize: 18),
            ),
          ),
          Expanded(
            child: Signature(
              controller: _controller,
              backgroundColor: Colors.white,
              height: 300,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _controller.clear,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                  ),
                  child: const Text('Clear'),
                ),
                ElevatedButton(
                  onPressed: _saveSignature,
                  child: const Text('Confirm'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
