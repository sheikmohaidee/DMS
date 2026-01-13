import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/delete_confirm_dialog.dart';
import 'package:beez_dms/shared/widgets/image_memory_widget.dart';
import 'package:beez_dms/shared/widgets/search_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'add_edit_customer_screen.dart';

class CustomerListScreen extends ConsumerStatefulWidget {
  const CustomerListScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _CustomerListScreenState createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends ConsumerState<CustomerListScreen> {
  final searchController = TextEditingController();
  final searchQueryProvider = StateProvider<String>((ref) => '');
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appContextNotifier.notifier).setContext(AppContext.admin.name);
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customersStream =
        ref.watch(customerRepositoryProvider).watchCustomers();
    final user = ref.watch(userProvider);
    return Scaffold(
      appBar: AppBarWidget(
        title: 'Customers',
        isVisibleAddButton: true,
        onAddPressed: () => _navigateToAddScreen(context),
        ),
      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.only(left: 12, right: 12, top: 12, bottom: 4),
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

                final filteredCustomers = customers
                    .where((customer) =>
                        customer.name
                            .toLowerCase()
                            .contains(searchQuery.toLowerCase()) ||
                        customer.shopName
                            .toLowerCase()
                            .contains(searchQuery.toLowerCase()))
                    .toList();

                if (customers.isEmpty) {
                  return const Center(child: Text('No customers found'));
                }

                return ListView.separated(
                  itemCount: filteredCustomers.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 2),
                  itemBuilder: (context, index) {
                    final customer = filteredCustomers[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: ImageMemoryWidget(
                          image: customer.image,
                          radius: 50,
                          height: 50,
                          width: 50,
                          name: customer.name,
                          whiteBackground: true,
                        ),
                      ),
                      title: Text(
                        customer.shopName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.person,
                                size: 20,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                customer.name,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.phone,
                                size: 20,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                customer.phoneNo,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_city,
                                size: 20,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                customer.city,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () =>
                                _navigateToEditScreen(context, customer),
                          ),
                          if (user!.role == AppContext.admin.name)
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => deleteCofirmDialog(
                                  context,
                                  customer.shopName,
                                  customer.city,
                                  () => _deleteCustomer(
                                      ref, customer.id, context)),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      
    );
  }

  void onCancel() {
    ref.read(searchQueryProvider.notifier).state = '';
    searchController.clear();
  }

  void _navigateToAddScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditCustomerScreen(),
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

  Future<void> _deleteCustomer(
      WidgetRef ref, String customerId, BuildContext context) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(customerRepositoryProvider).deleteCustomer(customerId);
      Navigator.pop(context);
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Customer deleted successfully')),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Failed to delete customer: $e')),
      );
    }
  }
}
