import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/sales/models/sale_item_model.dart';
import 'package:beez_dms/features/sales/ui/top_sales_screen.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TopSalesWidget extends ConsumerWidget {
  const TopSalesWidget({super.key, required this.allOrders});
  final List<Sale> allOrders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerStream =
        ref.watch(customerRepositoryProvider).watchCustomers();
    final user = ref.watch(userProvider);

    return StreamBuilder<List<Customer>>(
      stream: customerStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // Aggregation (as before)
        final Map<String, _Agg> categoryMap = {};
        final Map<String, _Agg> itemMap = {};
        for (final order in allOrders) {
          for (final it in order.items) {
            final cat = (it.categoryName ?? 'Unknown').toString();
            final prod = (it.productName ?? 'Unknown').toString();
            final qty = (it.quantity ?? 0);
            final price = (it.price ?? 0.0);
            final lineTotal = (price * qty);

            final catKey = cat;
            final catAgg = categoryMap[catKey];
            if (catAgg == null) {
              categoryMap[catKey] =
                  _Agg(name: catKey, quantity: qty, total: lineTotal);
            } else {
              catAgg.quantity += qty;
              catAgg.total += lineTotal;
            }
            final itemKey = '$cat|$prod';
            final itemAgg = itemMap[itemKey];
            if (itemAgg == null) {
              itemMap[itemKey] = _Agg(
                  name: prod, subName: cat, quantity: qty, total: lineTotal);
            } else {
              itemAgg.quantity += qty;
              itemAgg.total += lineTotal;
            }
          }
        }
        final topCategories = categoryMap.values.toList()
          ..sort((a, b) => b.quantity.compareTo(a.quantity));
        final topItems = itemMap.values.toList()
          ..sort((a, b) => b.quantity.compareTo(a.quantity));
        const topCount = 5;
        final displayCategories = topCategories.take(topCount).toList();
        final displayItems = topItems.take(topCount).toList();
return Center(
  child: Card(
    elevation: 1,
    color: Colors.white,
    margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with right-aligned "View all"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Top Sales",
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black)),
              if (user?.role == AppContext.admin.name)
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            TopSalesScreen(allOrders: allOrders),
                      ),
                    );
                  },
                  child: const Text("View all",
                      style:
                          TextStyle(color: Colors.black, fontSize: 15)),
                )
            ],
          ),
          const SizedBox(height: 18),

          // Table header
          Row(
            children: const [
              Expanded(
                  flex: 5,
                  child: Text("Category / Item",
                      style: TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                          fontWeight: FontWeight.w500))),
              Expanded(
                  flex: 2,
                  child: Text("Qty",
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                          fontWeight: FontWeight.w500))),
              Expanded(
                  flex: 3,
                  child: Text("Amount",
                      textAlign: TextAlign.right,
                      style: TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                          fontWeight: FontWeight.w500))),
            ],
          ),
          const Divider(height: 24, color: Colors.grey, thickness: 0.9),

          // Top Categories Section
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Text("Top Categories",
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
          ),
          displayCategories.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  child: Text('No category sales yet',
                      style: TextStyle(color: Colors.black54)))
              : Column(
                  children: displayCategories.map((c) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Text(c.name,
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 14)),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text('${c.quantity}',
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 14)),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                                '$CURRENCY${c.total.toStringAsFixed(2)}',
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 14)),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),

          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Text("Top Items",
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
          ),
          displayItems.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  child: Text('No item sales yet',
                      style: TextStyle(color: Colors.black54)))
              : Column(
                  children: displayItems.map((it) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(it.name,
                                    style: const TextStyle(
                                        color: Colors.black87, fontSize: 14)),
                                if (it.subName != null)
                                  Text(it.subName!,
                                      style: const TextStyle(
                                          color: Colors.black54,
                                          fontSize: 11)),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text('${it.quantity}',
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 14)),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                                '$CURRENCY${it.total.toStringAsFixed(2)}',
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                    color: Colors.black87, fontSize: 14)),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ],
      ),
    ),
  ),
);

      },
    );
  }
}

// Simple aggregation holder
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