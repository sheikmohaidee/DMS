// ignore_for_file: depend_on_referenced_packages, use_build_context_synchronously
import 'package:beez_dms/features/auth/provider/auth_providers.dart';
import 'package:beez_dms/features/splash/ui/splash_screen.dart';
import 'package:beez_dms/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> logOutshowDialog(
    BuildContext context, String userId, WidgetRef ref) async {
  return showDialog(
    barrierDismissible: false,
    context: context,
    builder: (BuildContext context) {
      return Center(
        child: Material(
            type: MaterialType.transparency,
            child: Consumer(
              builder: (context, ref, child) {
                final authService = ref.read(authServiceProvider);
                return Container(
                  width: MediaQuery.of(context).size.width * 0.75,
                  padding: const EdgeInsets.only(
                      left: 20, right: 20, top: 30, bottom: 18),
                  decoration: AppTheme.showDialogDecoration,
                  child: Wrap(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            "Are you sure that you want to Logout?",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text("Cancel"),
                              ),
                              TextButton(
                                onPressed: () async {
                                  try {
                                    await authService.logout(userId, ref);
                                    if (context.mounted) {
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const SplashScreen()),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Logout failed: ${e.toString()}'),
                                        ),
                                      );
                                      Navigator.of(context).pop();
                                    }
                                  }
                                },
                                child: const Text("Log out"),
                              ),
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                );
              },
            )),
      );
    },
  );
}
