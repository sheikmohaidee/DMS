import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/products/models/product_model.dart';
import 'package:beez_dms/features/products/provider/product_provider.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/routes/provider/route_inventory_repository.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/button_widget.dart';
import 'package:beez_dms/shared/widgets/image_memory_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EndOfDayScreen extends ConsumerStatefulWidget {
  final RouteModel routeModel;
  const EndOfDayScreen({super.key, required this.routeModel});

  @override
  _EndOfDayScreenState createState() => _EndOfDayScreenState();
}

class _EndOfDayScreenState extends ConsumerState<EndOfDayScreen> {
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    final isDayClosed = widget.routeModel.status == RouteStatus.closed;
    return Scaffold(
      appBar: AppBarWidget(title: 'End of Day', isVisibleBackArrow: true),
      body: ListView.builder(
        shrinkWrap: true,
        itemCount: widget.routeModel.inventory.length,
        itemBuilder: (context, index) {
          final item = widget.routeModel.inventory[index];
          return ListTile(
            onLongPress: () async {
              final remainingQty = item.loadedQty - item.soldQty;

              // Don't allow to enter damaged quantity if remaining quantity is 0
              if (remainingQty == 0) {
                return;
              }

              final newDamagedQty = await showDialog<int>(
                context: context,
                builder: (BuildContext context) {
                  int updatedQuantity = item.damagedQty;
                  return AlertDialog(
                    title: Text(
                      'Report Damages for "${item.productName}"',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    content: TextField(
                      autofocus: true,
                      controller: TextEditingController(
                          text: item.damagedQty.toString()),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        final newQty = int.tryParse(value) ?? item.damagedQty;
                        if (newQty > (item.loadedQty - item.soldQty)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Damaged quantity should be less than or equal to the remaining quantity')),
                          );
                          setState(() {
                            updatedQuantity = 0;
                          });
                          return;
                        }
                        updatedQuantity = newQty;
                      },
                      decoration: InputDecoration(
                        hintText: 'Enter  damaged quantity',
                      ),
                    ),
                    actions: <Widget>[
                      TextButton(
                        child: Text('Cancel'),
                        onPressed: () {
                          Navigator.of(context).pop(item.damagedQty);
                        },
                      ),
                      TextButton(
                        child: Text('Update'),
                        onPressed: () {
                          Navigator.of(context).pop(updatedQuantity);
                        },
                      ),
                    ],
                  );
                },
              );
              if (newDamagedQty != null && newDamagedQty != item.damagedQty) {
                setState(() {
                  item.damagedQty = newDamagedQty;
                });
              }
            },
            title: Text(
              item.productName,
              style: widget.routeModel.status == RouteStatus.closed
                  ? const TextStyle(decoration: TextDecoration.lineThrough)
                  : null,
            ),
            subtitle: Text('$CURRENCY${item.productPrice.toStringAsFixed(2)}'),
            trailing: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Loaded: ${item.loadedQty}'),
                Text('Remaining: ${item.loadedQty - item.soldQty}'),
                Text('Damage: ${item.damagedQty}'),
              ],
            ),
            leading: ImageMemoryWidget(
                image: '',
                radius: 50,
                width: 50,
                height: 50,
                name: item.productName,
                whiteBackground: true),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ButtonWidget(
          context,
          isEnabled: !isDayClosed,
          text: isDayClosed
              ? 'Your day is already closed!'
              : isLoading
                  ? 'Please wait...'
                  : 'Close Today Sales',
          onPressed: isDayClosed || isLoading
              ? () {}
              : () async {
                  setState(() => isLoading = true);
                  try {
                    final updatedInventory = [...widget.routeModel.inventory];

                    for (var i = 0; i < updatedInventory.length; i++) {
                      final saleItem = updatedInventory[i];

                      // Calculate closing quantity
                      final newClosingQty = saleItem.loadedQty -
                          saleItem.soldQty -
                          saleItem.damagedQty;

                      // Find matching product with null check
                      dynamic product;
                      try {
                        product = ref
                            .read(productProvider.notifier)
                            .getProductById(saleItem.productId, ref);
                      } on StateError {
                        print(
                            'Warning: Product not found, skipping update for: ${saleItem.productId} (${saleItem.productName} - ${product?.id})');
                        throw Exception('Product not found');
                      }

                      // Update product stock in warehouse
                      await ref.read(productProvider.notifier).updateProduct(
                            Product(
                              id: product.id,
                              name: product.name,
                              description: product.description,
                              price: product.price,
                              stock: product.stock + newClosingQty,
                              category: product.category,
                              image: product.image,
                              createdAt: product.createdAt,
                              bulkQuantity: product.bulkQuantity,
                              unit: product.unit,
                              taxes: product.taxes,
                            ),
                          );

                      // Update closing quantity in route inventory
                      updatedInventory[i] = RouteInventory(
                        productId: saleItem.productId,
                        productName: saleItem.productName,
                        categoryName: saleItem.categoryName,
                        productPrice: saleItem.productPrice,
                        loadedQty: saleItem.loadedQty,
                        soldQty: saleItem.soldQty,
                        damagedQty: saleItem.damagedQty,
                        closingQty: newClosingQty, // Set new closing qty
                      );

                      print(
                          'Debug EOD: ${saleItem.productName} - loaded: ${saleItem.loadedQty}, sold: ${saleItem.soldQty}, damaged: ${saleItem.damagedQty}, closing: $newClosingQty');
                    }

                    // Update route status and inventory
                    setState(() {
                      widget.routeModel.status = RouteStatus.closed;
                      widget.routeModel.inventory
                        ..clear()
                        ..addAll(updatedInventory);
                    });

                    // Save updated route inventory
                    await ref
                        .read(routeInventoryRepositoryProvider.notifier)
                        .updateRouteInventory(widget.routeModel);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Stock returned to warehouse'),
                      ),
                    );
                    Navigator.pop(context);
                  } catch (e) {
                    print('Error in EOD: $e');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Error returning stock'),
                      ),
                    );
                  } finally {
                    setState(() => isLoading = false);
                  }
                },
        ),
      ),
    );
  }
}
