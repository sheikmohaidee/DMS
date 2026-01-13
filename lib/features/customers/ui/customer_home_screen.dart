import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/auth/provider/auth_providers.dart';
import 'package:beez_dms/features/cart/provider/cart_provider.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/customers/ui/customer_orders_screen.dart';
import 'package:beez_dms/features/orders/provider/customer_order_provider.dart';
import 'package:beez_dms/features/orders/ui/take_order_screen.dart';
import 'package:beez_dms/features/products/ui/sale_products_screen.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/routes/provider/route_repository.dart';
import 'package:beez_dms/features/splash/ui/splash_screen.dart';
import 'package:beez_dms/features/trail/provider/trail_provider.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_background.dart';
import 'package:beez_dms/shared/widgets/landing_screen.dart';
import 'package:beez_dms/shared/widgets/outlet_card_wdget.dart';
import 'package:beez_dms/shared/widgets/search_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'add_edit_customer_screen.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  _CustomerHomeScreenState createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  final searchQueryProvider = StateProvider<String>((ref) => '');
  final searchController = TextEditingController();
  final showOnlyTodaysCustomersProvider = StateProvider<bool>((ref) => true);

  @override
  void initState() {
    super.initState();
    _setupLogoutListener();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appContextNotifier.notifier).setContext(AppContext.admin.name);
    });
  }

  Future<void> _setupLogoutListener() async {
    final user = ref.read(userProvider);
    final authService = ref.read(authServiceProvider);
    final stream = ref.read(userRepositoryProvider).getUser(user!.userId);
    final currentDeviceId = await authService.getDeviceId();

    // Listen to the stream for logout events
    stream.then((userModel) async {
      if (userModel != null && userModel.deviceId != currentDeviceId) {
        await authService.logout(userModel.userId, ref, isLogout: false);
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const SplashScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String selectedSortOption = CustomerSorting.Visited.name;

  @override
  Widget build(BuildContext context) {
    final customersStream =
        ref.watch(customerRepositoryProvider).watchCustomers();
    final allOrders = ref.watch(allOrdersProvider).asData?.value;
    final theme = Theme.of(context);
    final isTrialActive = ref.watch(trialStatusProvider).value ?? false;
    final currentRoutesAsync = ref.watch(currentRoutesProvider);
    final showOnlyTodaysCustomers = ref.watch(showOnlyTodaysCustomersProvider);

    return Scaffold(
      body: Stack(
        children: [
          AppBarBackGround(context, 220),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeaderSection(
                  trailing: IconButton(
                      onPressed: () => _navigateToLandingScreen(context),
                      icon: const Icon(
                        Icons.home,
                        color: Colors.white70,
                      ))),
              Padding(
                padding: const EdgeInsets.only(
                    left: 12, right: 12, top: 24, bottom: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: SearchBarWidget(
                        onTap: () {},
                        onChanged: (value) {
                          ref.read(searchQueryProvider.notifier).state = value;
                        },
                        controller: searchController,
                        isSearch: false,
                        searchText: searchController.text,
                        onCancel: onCancel,
                        placeholder: 'Search for "customers"',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      padding: const EdgeInsets.all(3),
                      child: PopupMenuButton<String>(
                        color: Colors.white,
                        onSelected: (value) {
                          setState(() {
                            selectedSortOption = value;
                          });
                        },
                        icon: Icon(Icons.tune, color: Colors.black87),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                              value: CustomerSorting.A_Z.name,
                              child: Text('A-Z')),
                          PopupMenuItem(
                              value: CustomerSorting.Z_A.name,
                              child: Text('Z-A')),
                          PopupMenuItem(
                              value: CustomerSorting.Visited.name,
                              child: Text('Visited')),
                          PopupMenuItem(
                              value: CustomerSorting.VisitingOrder.name,
                              child: Text('Visiting Order')),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 10,
                  top: 10,
                ),
                child: Row(
                  children: [
                    Text('Customers', style: theme.textTheme.titleLarge),
                    Spacer(),
                    // Show toggle button only if there are routes for today
                    if (currentRoutesAsync.value != null &&
                        currentRoutesAsync.value!.isNotEmpty)
                      IconButton(
                        onPressed: () {
                          ref
                              .read(showOnlyTodaysCustomersProvider.notifier)
                              .state = !showOnlyTodaysCustomers;
                        },
                        icon: Icon(
                          showOnlyTodaysCustomers
                              ? Icons.filter_alt
                              : Icons.filter_alt_off,
                          color: showOnlyTodaysCustomers
                              ? Colors.black54
                              : Colors.grey,
                        ),
                      ),
                    if (isTrialActive)
                      IconButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/map');
                          },
                          icon: Icon(Icons.location_on_outlined,
                              color: Colors.black))
                  ],
                ),
              ),
              SizedBox(height: 5),
              Expanded(
                child: StreamBuilder<List<Customer>>(
                  stream: customersStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }

                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final customers = snapshot.data!;
                    final searchQuery = ref.watch(searchQueryProvider);
                    final currentRoutes = currentRoutesAsync.value ?? [];

                    // First filter by search query
                    var filteredCustomers = customers
                        .where((customer) =>
                            customer.name
                                .toLowerCase()
                                .contains(searchQuery.toLowerCase()) ||
                            customer.shopName
                                .toLowerCase()
                                .contains(searchQuery.toLowerCase()))
                        .toList();

                    // Apply sorting to the entire list first
                    if (selectedSortOption == CustomerSorting.A_Z.name) {
                      filteredCustomers.sort((a, b) => a.shopName
                          .toLowerCase()
                          .compareTo(b.shopName.toLowerCase()));
                    } else if (selectedSortOption == CustomerSorting.Z_A.name) {
                      filteredCustomers.sort((a, b) => b.shopName
                          .toLowerCase()
                          .compareTo(a.shopName.toLowerCase()));
                    } else if (selectedSortOption ==
                        CustomerSorting.Visited.name) {
                      final visitedCustomerIds = allOrders
                          ?.where((order) {
                            final orderDate = order.createdAt.toDate();
                            return orderDate.day == DateTime.now().day;
                          })
                          .map((order) => order.customerId)
                          .toSet();

                      if (visitedCustomerIds != null) {
                        filteredCustomers.sort((a, b) {
                          final aVisited =
                              visitedCustomerIds.contains(a.id) ? 0 : 1;
                          final bVisited =
                              visitedCustomerIds.contains(b.id) ? 0 : 1;
                          return aVisited.compareTo(bVisited);
                        });
                      }
                    } else if (selectedSortOption ==
                        CustomerSorting.VisitingOrder.name) {
                      filteredCustomers.sort(
                          (a, b) => a.visitingOrder.compareTo(b.visitingOrder));
                    }

                    // Then filter by route if showOnlyTodaysCustomers is enabled and routes exist
                    if (showOnlyTodaysCustomers && currentRoutes.isNotEmpty) {
                      final todayRouteIds =
                          currentRoutes.map((route) => route.routeId).toSet();
                      filteredCustomers = filteredCustomers
                          .where((customer) =>
                              todayRouteIds.contains(customer.routeId))
                          .toList();
                    }

                    // Group customers by route (after sorting and filtering)
                    final Map<String, List<Customer>> customersByRoute = {};
                    for (var customer in filteredCustomers) {
                      if (!customersByRoute.containsKey(customer.routeId)) {
                        customersByRoute[customer.routeId] = [];
                      }
                      customersByRoute[customer.routeId]!.add(customer);
                    }

                    // If not showing today's customers or no routes, show all customers without grouping
                    if (!showOnlyTodaysCustomers || currentRoutes.isEmpty) {
                      if (filteredCustomers.isEmpty) {
                        return _buildEmptyState(
                            showOnlyTodaysCustomers, currentRoutes);
                      }

                      return ListView.separated(
                        padding: EdgeInsets.zero,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemCount: filteredCustomers.length,
                        itemBuilder: (context, index) {
                          final customer = filteredCustomers[index];
                          return OutletCardWidget(
                            customer: customer,
                            onTapOrderHistory: () => _navigateToOrdersScreen(
                                context,
                                customer: customer),
                            onTapSaleProducts: () =>
                                customer.location == LocationModel.emptyModel &&
                                        isTrialActive
                                    ? _navigateToEditScreen(context, customer)
                                    : _navigateToSaleProductsScreen(context,
                                        customer: customer),
                            onTapTakeOrder: () => _navigateToTakeOrderScreen(
                                context, customer: customer),
                            selectedSortOption: selectedSortOption,
                          );
                        },
                      );
                    }

                    // Build grouped customers by route
                    final List<Widget> routeSections = [];

                    for (var route in currentRoutes) {
                      final routeCustomers = customersByRoute[route.routeId];

                      if (routeCustomers != null && routeCustomers.isNotEmpty) {
                        routeSections.add(
                          _buildRouteSection(route, routeCustomers, theme),
                        );
                      }
                    }

                    if (routeSections.isEmpty) {
                      return _buildEmptyState(
                          showOnlyTodaysCustomers, currentRoutes);
                    }

                     return ListView(
                      padding: EdgeInsets.symmetric(vertical: 5),
                      children: routeSections,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/ordersList');
        },
        backgroundColor: Colors.blue,
        icon: Icon(Icons.receipt_long, color: Colors.white),
        label: Text(
          'Orders',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildRouteSection(
      RouteModel route, List<Customer> routeCustomers, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Text(
            route.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
        ...routeCustomers
            .map((customer) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: OutletCardWidget(
                    customer: customer,
                    onTapOrderHistory: () =>
                        _navigateToOrdersScreen(context, customer: customer),
                    onTapSaleProducts: () =>
                        customer.location == LocationModel.emptyModel &&
                                ref.watch(trialStatusProvider).value!
                            ? _navigateToEditScreen(context, customer)
                            : _navigateToSaleProductsScreen(context,
                                customer: customer),
                    onTapTakeOrder: () =>
                        _navigateToTakeOrderScreen(context, customer: customer),
                    selectedSortOption: selectedSortOption,
                  ),
                ))
            .toList(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildEmptyState(
      bool showOnlyTodaysCustomers, List<RouteModel> currentRoutes) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.group_off,
            size: 64,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            showOnlyTodaysCustomers && currentRoutes.isNotEmpty
                ? 'No customers found for today\'s routes'
                : showOnlyTodaysCustomers && currentRoutes.isEmpty
                    ? 'No routes scheduled for today'
                    : 'No customers found',
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          if (showOnlyTodaysCustomers && currentRoutes.isNotEmpty)
            TextButton(
              onPressed: () {
                ref.read(showOnlyTodaysCustomersProvider.notifier).state =
                    false;
              },
              child: Text('Show all customers'),
            ),
        ],
      ),
    );
  }

  void onCancel() {
    ref.read(searchQueryProvider.notifier).state = '';
    searchController.clear();
  }

  void _navigateToLandingScreen(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LandingScreen()),
      (Route<dynamic> route) => false,
    );
  }

  void _navigateToSaleProductsScreen(BuildContext context,
      {required Customer customer}) {
    ref.watch(selectedCustomerNotifier.notifier).setCustomer(customer);
    ref.watch(cartProvider.notifier).clearCart();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SaleProductsScreen(
          customer: customer,
        ),
      ),
    );
  }

  void _navigateToOrdersScreen(BuildContext context,
      {required Customer customer}) {
    ref.watch(selectedCustomerNotifier.notifier).setCustomer(customer);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomerOrdersScreen(
          customer: customer,
        ),
      ),
    );
  }

  void _navigateToEditScreen(BuildContext context, Customer customer) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditCustomerScreen(customer: customer),
      ),
    );
  }

  void _navigateToTakeOrderScreen(BuildContext context,
      {required Customer customer}) {
    final currentRoutesAsync = ref.read(currentRoutesProvider);
    final currentRoutes = currentRoutesAsync.value ?? [];
    
    // Get the route ID for this customer
    String routeId = customer.routeId;
    
    // If route ID is empty, try to find from today's routes
    if (routeId.isEmpty && currentRoutes.isNotEmpty) {
      routeId = currentRoutes.first.routeId;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TakeOrderScreen(
          customer: customer,
          routeId: routeId,
        ),
      ),
    );
  }
}
