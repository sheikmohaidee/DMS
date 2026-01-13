import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/customers/ui/customer_orders_screen.dart';
import 'package:beez_dms/features/orders/provider/salesperson_report_provider.dart';
import 'package:beez_dms/features/sales/models/sale_item_model.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class InvoiceListScreen extends ConsumerStatefulWidget {
  const InvoiceListScreen({super.key, required this.allOrders});

  final List<Sale> allOrders;

  @override
  ConsumerState<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends ConsumerState<InvoiceListScreen> {
  @override
  Widget build(BuildContext context) {
    final customerStream =
        ref.watch(customerRepositoryProvider).watchCustomers();
    const title = 'Invoice';
    final now = DateTime.now();
    final lastTenDays = List.generate(
        HISTORY_OF_DATES,
        (index) => DateTime(now.year, now.month, now.day)
            .subtract(Duration(days: index)));
    return Scaffold(
      appBar: AppBarWidget(title: title),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Customer>>(
              stream: customerStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final customers = snapshot.data!;

                return Padding(
                  padding:
                      const EdgeInsets.only(bottom: 10, left: 20, right: 20),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...widget.allOrders
                            .where((sale) => lastTenDays.contains(DateTime(
                                sale.createdAt.toDate().year,
                                sale.createdAt.toDate().month,
                                sale.createdAt.toDate().day)))
                            .fold<Map<String, Map<DateTime, List<Sale>>>>({},
                                (previousValue, element) {
                              final date = DateTime(
                                  element.createdAt.toDate().year,
                                  element.createdAt.toDate().month,
                                  element.createdAt.toDate().day);
                              final salesmanId = element.salesmanId;
                              previousValue[salesmanId] ??= {};
                              previousValue[salesmanId]![date] = [
                                ...(previousValue[salesmanId]?[date] ?? []),
                                element,
                              ];
                              return previousValue;
                            })
                            .entries
                            .map((salesmanEntry) {
                              final salesmanId = salesmanEntry.key;
                              final salesman = ref
                                  .watch(allUsersProvider)
                                  .asData!
                                  .value
                                  .firstWhere((s) => s.userId == salesmanId);
                              final salesmanName = salesman.name;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                    child: Row(
                                      children: [
                                        Text("Salesman: ",
                                            style: const TextStyle(
                                                color: Colors.black,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500)),
                                        Text("$salesmanName",
                                            style: const TextStyle(
                                                color: Colors.black,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                  ...salesmanEntry.value.entries.map((entry) {
                                    final date = entry.key;
                                    final invoices = entry.value;
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8),
                                          child: Text(
                                              "${DateFormat('dd MMMM yyyy').format(date)}",
                                              style: const TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold)),
                                        ),
                                        const Row(
                                          children: [
                                            Expanded(
                                                flex: 2,
                                                child: SizedBox(
                                                    width: 70,
                                                    child: Text("Shop Name",
                                                        style: TextStyle(
                                                            color:
                                                                Colors.black54,
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold)))),
                                            Expanded(
                                                flex: 1,
                                                child: Text("Amount",
                                                    textAlign: TextAlign.right,
                                                    style: TextStyle(
                                                        color: Colors.black54,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.bold))),
                                            SizedBox(width: 20),
                                            Expanded(
                                                flex: 1,
                                                child: Text("Status",
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                        color: Colors.black54,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.bold))),
                                          ],
                                        ),
                                        const Divider(color: Colors.grey),
                                        const SizedBox(height: 2),
                                        ...invoices.map((invoice) {
                                          final customer = customers.firstWhere(
                                            (c) => c.id == invoice.customerId,
                                            orElse: () => Customer.emptyModel,
                                          );
                                          final shopName = customer.shopName;
                                          final isPending = invoice.status ==
                                              LegacyOrderStatus.pending.name;
                                          final color = isPending
                                              ? Colors.red
                                              : Colors.green;
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  flex: 2,
                                                  child: SizedBox(
                                                    child: Text(shopName,
                                                        style: const TextStyle(
                                                            color:
                                                                Colors.black)),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 1,
                                                  child: SizedBox(
                                                    child: Text(
                                                        "$CURRENCY${invoice.total.toStringAsFixed(2)}",
                                                        textAlign:
                                                            TextAlign.right,
                                                        style: const TextStyle(
                                                            color:
                                                                Colors.black)),
                                                  ),
                                                ),
                                                SizedBox(width: 20),
                                                Expanded(
                                                    flex: 1,
                                                    child: OrderStatusWidget(
                                                      color: color,
                                                      order: invoice,
                                                    ))
                                              ],
                                            ),
                                          );
                                        })
                                      ],
                                    );
                                  })
                                ],
                              );
                            })
                            .toList(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
