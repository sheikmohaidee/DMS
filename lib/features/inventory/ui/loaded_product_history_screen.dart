// ignore_for_file: non_constant_identifier_names

import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/inventory/provider/inventory_history_provider.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/routes/provider/route_inventory_repository.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class LoadedProductHistoryScreen extends ConsumerWidget {
  const LoadedProductHistoryScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final LoadproductHistory =
        ref.watch(inventoryHistoryProvider(user!.userId));

    return Scaffold(
      appBar: AppBarWidget(
          title: 'Loaded Product History', isVisibleBackArrow: false),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: LoadproductHistory.when(
                  data: (loadedProducts) {
                    loadedProducts
                        .sort((a, b) => -a.createdAt.compareTo(b.createdAt));
                    return ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: loadedProducts.length,
                      itemBuilder: (context, index) => ListTile(
                        title:
                            Text('${index + 1}. ${loadedProducts[index].name}'),
                        subtitle: Text(
                            '${DateFormat(dateFormat).format(loadedProducts[index].createdAt.toDate())}'),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) {
                              final loadedProduct = loadedProducts[index];
                              return AlertDialog(
                                shape: const ContinuousRectangleBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(0)),
                                ),
                                backgroundColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                titlePadding: const EdgeInsets.only(
                                    left: 15, top: 20, bottom: 10),
                                title: Text(
                                  'Loaded On ${DateFormat('dd-MMM').format(loadedProduct.createdAt.toDate())}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500),
                                ),
                                content: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          const Text(
                                            "Salesman:",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                fontWeight: FontWeight.w500),
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            loadedProduct.name,
                                            textAlign: TextAlign.center,
                                            style:
                                                const TextStyle(fontSize: 14),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          const Text(
                                            "Status:",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                fontWeight: FontWeight.w500),
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            loadedProduct.status.name
                                                .toUpperCase(),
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
                                              // ignore: unnecessary_string_interpolations
                                              '${DateFormat(dateFormat).format(loadedProduct.createdAt.toDate())}'),
                                        ],
                                      ),
                                      const Divider(),
                                      Table(
                                        columnWidths: const {
                                          0: FlexColumnWidth(3.9),
                                          1: FlexColumnWidth(1.2),
                                          2: FlexColumnWidth(1.2),
                                          3: FlexColumnWidth(1.4),
                                        },
                                        children: [
                                          const TableRow(
                                            children: [
                                              Text('Item',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold)),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Text('Load',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              ),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Text('Sold',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              ),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Text('Return',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              ),
                                            ],
                                          ),
                                          ...loadedProduct.inventory.map(
                                            (item) => TableRow(
                                              children: [
                                                Text(item.categoryName +
                                                    '-' +
                                                    item.productName),
                                                Align(
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child:
                                                      Text('${item.loadedQty}'),
                                                ),
                                                Align(
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child:
                                                      Text('${item.soldQty}'),
                                                ),
                                                Align(
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child: Text(
                                                      '${item.closingQty}'),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const Divider(),
                                      Text(
                                        'Total Product: ${loadedProduct.inventory.length}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16),
                                      ),
                                      Text(
                                        'Total Quantity: ${loadedProduct.inventory.fold(0, (sum, item) => sum + item.loadedQty)}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16),
                                      ),
                                      Text(
                                        'Total Amount: ${loadedProduct.inventory.fold(0.0, (sum, item) => sum + (item.loadedQty * item.productPrice))}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const Text(
                                        'Thank you!',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 16),
                                      ),
                                      const Text(
                                        'www.zealarc.com',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 16),
                                      ),
                                    ],
                                  ),
                                ),
                                actions: [
                                  Align(
                                    alignment: Alignment.bottomCenter,
                                    child: TextButton.icon(
                                      onPressed: () => _printInventory(
                                          context, loadedProduct, ref),
                                      icon: Icon(Icons.print,
                                          color: Colors.grey.shade700),
                                      label: Text(
                                        'Print',
                                        style: TextStyle(
                                          color: Colors.grey.shade700,
                                          fontFamily:
                                              'RobotoMono', // Apply the font here too
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                actionsPadding:
                                    const EdgeInsets.only(bottom: 10),
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) =>
                      Center(child: Text(error.toString())),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _printInventory(
      BuildContext context, RouteModel inventory, WidgetRef ref) {
    ref.read(routeInventoryRepositoryProvider.notifier).addInvetory(
          RouteModel(
            routeId: inventory.routeId,
            name: inventory.name,
            createdAt: inventory.createdAt,
            vehicleId: inventory.vehicleId,
            salesmanId: inventory.salesmanId,
            status: inventory.status,
            visitDays: [],
            inventory: inventory.inventory
                .map((item) => RouteInventory(
                      productId: item.productId,
                      categoryName: item.categoryName,
                      productName: item.productName,
                      productPrice: item.productPrice,
                      loadedQty: item.loadedQty,
                      soldQty: item.soldQty,
                      closingQty: item.closingQty,
                      damagedQty: item.damagedQty,
                    ))
                .toList(),
          ),
        );
  }
}
