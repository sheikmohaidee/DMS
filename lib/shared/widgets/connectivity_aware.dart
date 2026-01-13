import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beez_dms/app/providers.dart';

class ConnectivityAware extends ConsumerWidget {
  final Widget child;

  const ConnectivityAware({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectivity = ref.watch(connectivityProvider);

    return Stack(
      children: [
        child,
        Positioned(
          bottom: 15,
          left: 0,
          right: 0,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: connectivity.when(
              data: (result) => result.first == ConnectivityResult.none
                  ? _buildOfflineBanner()
                  : const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.orange,
      child: const Text(
        'Offline Mode - Changes will sync when online',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white, fontSize: 16),
      ),
    );
  }
}
