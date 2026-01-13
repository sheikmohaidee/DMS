import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/shared/widgets/connectivity_aware.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beez_dms/app/providers.dart';

import '../features/purchase_order/ui/purchase_order_history.dart';
import '../features/purchase_order/ui/purchase_order_product.dart';

class PoAppFlow extends ConsumerWidget {
  const PoAppFlow({super.key});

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
                children: [PurchaseOrderProduct(), PurchaseOrderHistory()],
              ),
              bottomNavigationBar: TabBar(
                unselectedLabelColor: Colors.grey,
                labelColor: Colors.grey.shade800,
                indicatorColor: Colors.grey.shade800,
                tabs: [
                  Tab(
                    icon: Icon(Icons.shopping_cart),
                    text: "PO",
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
