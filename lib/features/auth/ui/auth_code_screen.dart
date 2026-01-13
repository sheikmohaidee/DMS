// ignore_for_file: non_constant_identifier_names

import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/core/utils/session_manager.dart';
import 'package:beez_dms/core/utils/utility.dart';
import 'package:beez_dms/features/auth/ui/login_screen.dart';
import 'package:beez_dms/features/customerConfig/model/customer_app_config_model.dart';
import 'package:beez_dms/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthCodeScreen extends ConsumerStatefulWidget {
  const AuthCodeScreen({super.key});

  @override
  ConsumerState<AuthCodeScreen> createState() => _AuthCodeScreenState();
}

class _AuthCodeScreenState extends ConsumerState<AuthCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  String _authCode = '';
  bool _isLoading = false;

  Future<void> _validateAuthCode() async {
    final authCode = _authCode.trim().toUpperCase();
    var authorizedCustomer = CustomerAppConfig.allCustomerList
        .where((customer) => customer.authCode == authCode);
    if (authorizedCustomer.isNotEmpty) {
      setState(() {
        AUTH_CODE = authCode;
      });
      await SessionManager().setAuthCode(authCode);
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (context) => MyApp()), (route) => false);
    } else {
      showErrorToast('Invalid Auth Code');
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
                const Text('Enter your Auth Code to continue',
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 40),
                TextFormField(
                  decoration: const InputDecoration(
                      helperStyle: const TextStyle(color: Colors.white),
                      errorStyle: const TextStyle(color: Colors.grey),
                      fillColor: Colors.white,
                      filled: true,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                        borderSide: BorderSide(color: Colors.grey, width: 1),
                      ),
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                        borderSide: BorderSide(
                          color: Colors.black,
                        ),
                      ),
                      hintText: 'Auth Code'),
                  keyboardType: TextInputType.text,
                  onChanged: (value) {
                    _authCode = value.trim().toUpperCase();
                    setState(() {});
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter valid Auth Code';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                _isLoading
                    ? const CircularProgressIndicator(color: Color(0xFFF6AF67))
                    : LoginButtonWidget(
                        context,
                        title: 'Verify Auth Code',
                        onPressed: _validateAuthCode,
                      )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
