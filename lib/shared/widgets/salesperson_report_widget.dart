import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/orders/provider/salesperson_report_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SalespersonWidget extends ConsumerWidget {
  const SalespersonWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesData = ref.watch(salesByUserProvider);
    return Center(
      child: Card(
        elevation: 1,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Sales by User",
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
                        style: TextStyle(color: Colors.black, fontSize: 14)),
                  ],
                )
              ],
            ),
            const SizedBox(height: 10),
            const Row(children: [
              Expanded(
                  flex: 2,
                  child: Text("Name",
                      textAlign: TextAlign.left,
                      style: TextStyle(color: Colors.black54, fontSize: 12))),
              Expanded(
                  flex: 2,
                  child: Text("Total Sales",
                      textAlign: TextAlign.right,
                      style: TextStyle(color: Colors.black54, fontSize: 12))),
              Expanded(
                  flex: 2,
                  child: Text("UPI",
                      textAlign: TextAlign.right,
                      style: TextStyle(color: Colors.black54, fontSize: 12))),
              Expanded(
                  flex: 2,
                  child: Text("Cash",
                      textAlign: TextAlign.right,
                      style: TextStyle(color: Colors.black54, fontSize: 12))),
            ]),
            const Divider(color: Colors.grey),
            const SizedBox(height: 2),
            salesData.when(
              data: (data) {
                if (data.isEmpty) {
                  return const Text("No sales data found");
                }

                return Column(
                  children: data.entries.map((entry) {
                    final name = entry.value['name'] as String;
                    final total =
                        double.parse((entry.value['total'].toString()));
                    final upi = double.parse((entry.value['upi'].toString()));
                    final cash = double.parse((entry.value['cash'].toString()));
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(name,
                                textAlign: TextAlign.left,
                                style: const TextStyle(color: Colors.black)),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              "$CURRENCY${(total).toStringAsFixed(2)}",
                              textAlign: TextAlign.right,
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              "$CURRENCY${(upi).toStringAsFixed(2)}",
                              textAlign: TextAlign.right,
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              "$CURRENCY${(cash).toStringAsFixed(2)}",
                              textAlign: TextAlign.right,
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, st) => Padding(
                padding: const EdgeInsets.all(10),
                child: Text("Error: $e",
                    style: const TextStyle(color: Colors.red)),
              ),
            )
          ]),
        ),
      ),
    );
  }
}
