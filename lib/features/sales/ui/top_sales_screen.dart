import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/sales/models/sale_item_model.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TopSalesScreen extends ConsumerStatefulWidget {
  const TopSalesScreen({super.key, required this.allOrders});

  final List<Sale> allOrders;

  @override
  ConsumerState<TopSalesScreen> createState() => _TopSalesScreenState();
}

class _TopSalesScreenState extends ConsumerState<TopSalesScreen> {
  @override
  Widget build(BuildContext context) {
    final customerStream =
        ref.watch(customerRepositoryProvider).watchCustomers();
    const title = 'Top Sales';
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

                // Filter orders to last N days (same logic used previously)
                final filteredOrders = widget.allOrders.where((sale) {
                  final d = sale.createdAt.toDate();
                  final dateOnly = DateTime(d.year, d.month, d.day);
                  return lastTenDays.contains(dateOnly);
                }).toList();

                // Aggregate top items (by category + product)
                final Map<String, _Agg> itemMap = {};
                for (final order in filteredOrders) {
                  for (final it in order.items) {
                    final cat = (it.categoryName ?? 'Unknown').toString();
                    final prod = (it.productName ?? 'Unknown').toString();
                    final qty = (it.quantity ?? 0);
                    final price = (it.price ?? 0.0);
                    final lineTotal = price * qty;
                    final key = '$cat|$prod';

                    final existing = itemMap[key];
                    if (existing == null) {
                      itemMap[key] = _Agg(
                        name: prod,
                        subName: cat,
                        quantity: qty,
                        total: lineTotal,
                      );
                    } else {
                      existing.quantity += qty;
                      existing.total += lineTotal;
                    }
                  }
                }

                final topItems = itemMap.values.toList()
                  ..sort((a, b) => b.quantity.compareTo(a.quantity));
                const topCount = 10;
                final displayItems = topItems.take(topCount).toList();

                return Padding(
                  padding:
                      const EdgeInsets.only(bottom: 10, left: 20, right: 20),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Top items card
                        Card(
                          elevation: 1,
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Top Items (by Qty)',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                const Row(
                                  children: [
                                    Expanded(
                                      flex: 6,
                                      child: Text('Item / Category',
                                          style:
                                              TextStyle(color: Colors.black54)),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text('Qty',
                                          textAlign: TextAlign.right,
                                          style:
                                              TextStyle(color: Colors.black54)),
                                    ),
                                    Expanded(
                                      flex: 4,
                                      child: Text('Amount',
                                          textAlign: TextAlign.right,
                                          style:
                                              TextStyle(color: Colors.black54)),
                                    ),
                                  ],
                                ),
                                const Divider(),
                                if (displayItems.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: Text('No sales in range',
                                        style:
                                            TextStyle(color: Colors.black54)),
                                  )
                                else
                                  ...displayItems.map((it) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 6),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 6,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(it.name,
                                                    style: const TextStyle(
                                                        color: Colors.black)),
                                                if (it.subName != null)
                                                  Text(it.subName!,
                                                      style: const TextStyle(
                                                          color: Colors.black54,
                                                          fontSize: 12)),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Text('${it.quantity}',
                                                textAlign: TextAlign.right,
                                                style: const TextStyle(
                                                    color: Colors.black)),
                                          ),
                                          Expanded(
                                            flex:4,
                                            child: Text(
                                                '$CURRENCY${it.total.toStringAsFixed(2)}',
                                                textAlign: TextAlign.right,
                                                style: const TextStyle(
                                                    color: Colors.black)),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                              ],
                            ),
                          ),
                        ),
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

// small aggregation holder used in this screen
class _Agg {
  final String name;
  String? subName;
  int quantity;
  double total;
  _Agg(
      {required this.name,
      this.subName,
      required this.quantity,
      required this.total});
}
