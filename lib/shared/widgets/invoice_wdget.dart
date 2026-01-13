import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/app_config/provider/business_info_provider.dart';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/customers/ui/customer_orders_screen.dart';
import 'package:beez_dms/features/sales/models/sale_item_model.dart';
import 'package:beez_dms/features/sales/ui/invoice_list_screen.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InvoiceWidget extends ConsumerWidget {
  const InvoiceWidget({super.key, required this.allOrders});
  final List<Sale> allOrders;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerStream =
        ref.watch(customerRepositoryProvider).watchCustomers();
    final user = ref.watch(userProvider);
    final businessInfo = ref.watch(businessInfoProvider).value;

    return StreamBuilder<List<Customer>>(
      stream: customerStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final customers = snapshot.data!;

        return Center(
          child: Card(
            elevation: 1,
            color: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Invoices",
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.black)),
                      if (user!.role == AppContext.admin.name)
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    InvoiceListScreen(allOrders: allOrders),
                              ),
                            );
                          },
                          child: Text("View all",
                              style:
                                  TextStyle(color: Colors.black, fontSize: 14)),
                        )
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Table headers
                  const Row(
                    children: [
                      Expanded(
                          flex: 2,
                          child: SizedBox(
                              width: 70,
                              child: Text("Shop Name",
                                  style: TextStyle(
                                      color: Colors.black54, fontSize: 12)))),
                      Expanded(
                          flex: 1,
                          child: Text("Amount",
                              style: TextStyle(
                                  color: Colors.black54, fontSize: 12))),
                      Expanded(
                          flex: 1,
                          child: Text("Status",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.black54, fontSize: 12))),
                    ],
                  ),
                  const Divider(color: Colors.grey),
                  const SizedBox(height: 2),
                  // Entries
                  ...allOrders.take(5).map((invoice) {
                    final customer = customers.firstWhere(
                      (c) => c.id == invoice.customerId,
                      orElse: () => Customer.emptyModel,
                    );

                    final shopName = customer.shopName;
                    final isPending =
                        invoice.status == LegacyOrderStatus.pending.name;
                    final color = isPending ? Colors.red : Colors.green;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: InkWell(
                        onTap: () {
                          showBillPopup(
                              context: context,
                              order: invoice,
                              ref: ref,
                              businessInfo: businessInfo,
                              customer: customer);
                        },
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: SizedBox(
                                child: Text(shopName,
                                    style:
                                        const TextStyle(color: Colors.black)),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: SizedBox(
                                child: Text(
                                    "$CURRENCY${invoice.total.toStringAsFixed(2)}",
                                    style:
                                        const TextStyle(color: Colors.black)),
                              ),
                            ),
                            Expanded(
                                flex: 1,
                                child: OrderStatusWidget(
                                  color: color,
                                  order: invoice,
                                ))
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
