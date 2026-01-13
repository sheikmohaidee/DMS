import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/features/customers/ui/customer_home_screen.dart';
import 'package:beez_dms/features/settings/screens/profile_screen.dart';
import 'package:beez_dms/shared/widgets/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beez_dms/app/providers.dart';
import '../shared/widgets/connectivity_aware.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final currentActivePage = ref.watch(appCurrentPageNotifier);
    return authState.when(
      data: (user) {
        return DefaultTabController(
          length: 3,
          initialIndex: currentActivePage,
          child: ConnectivityAware(
            child: Scaffold(
              body: TabBarView(
                children: [
                  CustomerHomeScreen(),
                  DashboardScreen(),
                  ProfileScreen(),
                ],
              ),
              bottomNavigationBar: TabBar(
                unselectedLabelColor: Colors.grey,
                labelColor: Colors.grey.shade800,
                indicatorColor: Colors.grey.shade800,
                tabs: [
                  Tab(icon: Icon(Icons.domain_sharp)),
                  Tab(icon: Icon(Icons.analytics_outlined)),
                  Tab(icon: Icon(Icons.person_sharp)),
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
