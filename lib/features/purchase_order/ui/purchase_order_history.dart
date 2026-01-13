// ignore_for_file: non_constant_identifier_names

import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../products/provider/product_provider.dart';
import '../provider/purchase_order_proviider.dart';

class PurchaseOrderHistory extends ConsumerWidget {
  const PurchaseOrderHistory({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchaseOrderHistory = ref.watch(purchaseOrderHistoryProvider);
    final products = ref.watch(productProvider);

    return Scaffold(
      appBar: AppBarWidget(
          title: 'Purchase Order History', isVisibleBackArrow: false),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: purchaseOrderHistory.when(
                  data: (purchaseOrders) {
                    purchaseOrders
                        .sort((a, b) => -a.createdAt.compareTo(b.createdAt));
                    return ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: purchaseOrders.length,
                      itemBuilder: (context, index) => ListTile(
                        title: Text(
                            '${index + 1}. ${purchaseOrders[index].vendorName}'),
                        subtitle: Text(
                            '${DateFormat(dateFormat).format(purchaseOrders[index].createdAt.toDate())}'),
                        trailing: Text(
                          "$CURRENCY${(purchaseOrders[index].newQty * purchaseOrders[index].purchasePrice).toStringAsFixed(2)}",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              final purchaseOrder = purchaseOrders[index];
                              final product = products.where((element) =>
                                  element.id == purchaseOrder.productId);
                              return AlertDialog(
                                  titlePadding: const EdgeInsets.only(
                                      left: 15, top: 20, bottom: 10),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 15),
                                  title: Center(
                                    child: Text(
                                      'Purchase Order',
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                  content: SingleChildScrollView(
                                    child: Column(
                                      children: [
                                        Row(
                                          children: [
                                            const Text(
                                              "PO No:",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w500),
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              purchaseOrder.poNumber,
                                              textAlign: TextAlign.center,
                                              style:
                                                  const TextStyle(fontSize: 14),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            const Text(
                                              'Date:',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w500),
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                                '${DateFormat(dateFormat).format(purchaseOrder.createdAt.toDate())}'),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            const Text(
                                              "Vendor:",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w500),
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              purchaseOrder.vendorName,
                                              textAlign: TextAlign.center,
                                              style:
                                                  const TextStyle(fontSize: 14),
                                            ),
                                          ],
                                        ),
                                        const Divider(),
                                        Table(columnWidths: const {
                                          0: FlexColumnWidth(3.5),
                                          1: FlexColumnWidth(1.2),
                                          2: FlexColumnWidth(1.6),
                                          3: FlexColumnWidth(1.4),
                                        }, children: [
                                          const TableRow(
                                            children: [
                                              Text('Item',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold)),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Text('Qty',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              ),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Text('Unit',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              ),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Text('Price',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              ),
                                            ],
                                          ),
                                          TableRow(
                                            children: [
                                              Text(product.first.name),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Text(
                                                    '${purchaseOrder.newQty}'),
                                              ),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Text(
                                                    '${product.first.unit.toMap()['type']}'),
                                              ),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Text(
                                                    '${purchaseOrder.purchasePrice}'),
                                              ),
                                            ],
                                          ),
                                        ]),
                                        const Divider(),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                            'Total: $CURRENCY${(purchaseOrder.purchasePrice * purchaseOrder.newQty).toStringAsFixed(2)}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16),
                                          ),
                                        ),
                                        const Divider(),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            'Buying Price: $CURRENCY${purchaseOrder.purchasePrice}',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 14),
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            'Current Selling Price: $CURRENCY${purchaseOrder.currentPrice}',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 14),
                                          ),
                                        ),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            'New Selling Price: $CURRENCY${purchaseOrder.sellingPrice}',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 14),
                                          ),
                                        ),
                                        const Divider(),
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            'Margin: $CURRENCY${(purchaseOrder.newQty * (purchaseOrder.sellingPrice - purchaseOrder.purchasePrice)).toStringAsFixed(2)}',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w500,
                                                fontSize: 14),
                                          ),
                                        ),
                                        SizedBox(height: 10),
                                        const Text(
                                          'Thank you!',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(fontSize: 14),
                                        ),
                                        const Text(
                                          'www.zealarc.com',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(fontSize: 14),
                                        ),
                                        SizedBox(height: 20),
                                      ],
                                    ),
                                  ));
                            },
                          );
                        },
                      ),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) =>
                      Center(child: Text('Error: $error')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
