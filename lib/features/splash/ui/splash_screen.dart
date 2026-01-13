// ignore_for_file: library_private_types_in_public_api

import 'dart:async';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/core/utils/session_manager.dart';
import 'package:beez_dms/features/auth/provider/auth_providers.dart';
import 'package:beez_dms/features/auth/ui/auth_code_screen.dart';
import 'package:beez_dms/features/auth/ui/login_screen.dart';
import 'package:beez_dms/features/users/models/user_model.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:beez_dms/shared/widgets/landing_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  String id = '';

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _initUserData();
  }

  void _initAnimations() {
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();
  }

  void _initUserData() async {
    await getUserData();
    Timer(const Duration(seconds: 3), () async {
      // 🔧 NEW FLOW: Navigate directly to Orders List (Order-First Architecture)
      if (mounted) {
        try {
          // Create a dummy user to avoid null errors
          final dummyUser = UserModel(
            userId: 'admin123',
            name: 'Admin User',
            role: 'admin',
            phoneNo: '+919999999999',
            deviceId: '',
            printers: [],
          );
          
          // Set the dummy user in the provider
          ref.read(userProvider.notifier).setUser(dummyUser);
        } catch (e) {
          debugPrint('Error setting dummy user: $e');
        }
        
        // Navigate to Customer Home as main screen
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LandingScreen()),
          );
        }
        return;
      }
      // 🔧 END NEW FLOW
      
      try {
        if (id.isNotEmpty) {
          final authService = ref.read(authServiceProvider);
          final user = await authService.fetchUserById(id);

          if (user != null && mounted) {
            ref.read(userProvider.notifier).setUser(user);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LandingScreen()),
            );
            return;
          }
        }
        // Fallback to login if any condition fails
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) =>
                    AUTH_CODE == "" ? AuthCodeScreen() : LoginScreen()),
          );
        }
      } catch (e) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) =>
                    AUTH_CODE == "" ? AuthCodeScreen() : LoginScreen()),
          );
        }
      }
    });
  }

  Future<void> getUserData() async {
    id = (await SessionManager().getUserId()) ?? '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment(1, -3),
            colors: <Color>[
              Color(0xE4212121),
              Color(0xE2424242),
            ],
            tileMode: TileMode.mirror,
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Image.asset(
                'images/DMS.png',
                width: 200,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
