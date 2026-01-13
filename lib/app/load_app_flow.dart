import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/features/products/ui/load_product_screen.dart';
import 'package:beez_dms/shared/widgets/connectivity_aware.dart';
import 'package:beez_dms/features/inventory/ui/loaded_product_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beez_dms/app/providers.dart';

class LoadAppFlow extends ConsumerWidget {
  const LoadAppFlow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final currentActivePage = ref.watch(appCurrentPageNotifier);
    return authState.when(
      data: (user) {
        return DefaultTabController(
          length: 2,
          initialIndex: currentActivePage,
          child: ConnectivityAware(
            child: Scaffold(
              body: TabBarView(
                children: [LoadProductScreen(), LoadedProductHistoryScreen()],
              ),
              bottomNavigationBar: TabBar(
                unselectedLabelColor: Colors.grey,
                labelColor: Colors.grey.shade800,
                indicatorColor: Colors.grey.shade800,
                tabs: [
                  Tab(
                    icon: Icon(Icons.forklift),
                    text: "Load Product",
                  ),
                  Tab(
                    icon: Icon(Icons.history_outlined),
                    text: "History",
                  ),
                ],
              ),
            ),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stack) =>
          Scaffold(body: Center(child: Text('Error: $error'))),
    );
  }
}
