import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/routes/provider/route_repository.dart';
import 'package:beez_dms/features/sales/models/sale_item_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class RoutesVisitedWidget extends ConsumerWidget {
  const RoutesVisitedWidget({super.key, required this.allOrders});
  final List<Sale> allOrders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const dateFormat = 'dd-MMM-yyyy';
    final routesFuture =
        ref.watch(routeRepositoryProvider.notifier).getAllRoute();
    final allCustomers = ref.watch(customerRepositoryProvider).watchCustomers();
    return StreamBuilder<List<Customer>>(
        stream: allCustomers,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final customers = snapshot.data!;

          if (customers.isEmpty) {
            return const Center(child: Text('No customers found'));
          }

          return Center(
            child: Card(
              elevation: 1,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Routes Visited",
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black)),
                        Row(
                          children: [
                            Icon(Icons.download_outlined,
                                color: Colors.black54, size: 20),
                            SizedBox(width: 4),
                            Text("Report",
                                style: TextStyle(
                                    color: Colors.black, fontSize: 14)),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Table headers
                    const Row(
                      children: [
                        Expanded(
                            flex: 1,
                            child: SizedBox(
                                child: Text("Route",
                                    style: TextStyle(
                                        color: Colors.black54, fontSize: 12)))),
                        Expanded(
                            flex: 1,
                            child: Text("Schedule",
                                style: TextStyle(
                                    color: Colors.black54, fontSize: 12))),
                        Expanded(
                            flex: 1,
                            child: Text("Attended",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.black54, fontSize: 12))),
                        Expanded(
                            flex: 1,
                            child: Text("Last Visited",
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                    color: Colors.black54, fontSize: 12))),
                      ],
                    ),
                    const Divider(color: Colors.grey),
                    const SizedBox(height: 2),
                    // Entries
                    FutureBuilder(
                      future: routesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          return Column(
                            children: snapshot.data!.map((route) {
                              final totalCustomers = customers
                                  .where((customer) =>
                                      customer.routeId == route.routeId)
                                  .map((customer) => customer.id)
                                  .toSet()
                                  .length;
                              final lastVisitedOrder = allOrders
                                      .where((order) =>
                                          order.routeId == route.routeId)
                                      .isNotEmpty
                                  ? allOrders
                                      .where((order) =>
                                          order.routeId == route.routeId)
                                      .reduce((a, b) => a.createdAt
                                              .toDate()
                                              .isAfter(b.createdAt.toDate())
                                          ? a
                                          : b)
                                  : null;
                              final lastVisitedDate = lastVisitedOrder == null
                                  ? 'Not visited'
                                  : DateFormat(dateFormat).format(
                                      lastVisitedOrder.createdAt.toDate());

                              final attendedCustomers = lastVisitedOrder == null
                                  ? 0
                                  : allOrders
                                      .where((order) =>
                                          order.routeId == route.routeId &&
                                          DateFormat(dateFormat).format(
                                                  order.createdAt.toDate()) ==
                                              DateFormat(dateFormat).format(
                                                  lastVisitedOrder.createdAt
                                                      .toDate()))
                                      .map((order) => order.customerId)
                                      .toSet()
                                      .length;
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      flex: 1,
                                      child: SizedBox(
                                        child: Text(route.name,
                                            style: const TextStyle(
                                                color: Colors.black)),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: SizedBox(
                                        child: Text(
                                            route.visitDays
                                                .map((day) =>
                                                    day.name[0].toUpperCase())
                                                .join(", "),
                                            style: const TextStyle(
                                                color: Colors.black)),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Text(
                                          "$attendedCustomers of $totalCustomers",
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                              color: Colors.black)),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Text(lastVisitedDate,
                                          textAlign: TextAlign.right,
                                          style: const TextStyle(
                                              color: Colors.black)),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          );
                        } else {
                          return SizedBox.shrink();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        });
  }
}
