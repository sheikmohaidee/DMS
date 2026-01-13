// ignore_for_file: non_constant_identifier_names

import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/orders/provider/customer_order_provider.dart';
import 'package:beez_dms/shared/widgets/image_memory_widget.dart';
import 'package:beez_dms/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OutletCardWidget extends ConsumerWidget {
  const OutletCardWidget({
    Key? key,
    required this.customer,
    required this.onTapOrderHistory,
    required this.onTapSaleProducts,
    required this.selectedSortOption,
    this.onTapTakeOrder,
  }) : super(key: key);

  final Customer customer;
  final ValueGetter onTapOrderHistory;
  final ValueGetter onTapSaleProducts;
  final ValueGetter? onTapTakeOrder;

  final String selectedSortOption;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allOrders = ref.watch(allOrdersProvider).asData?.value;

    return InkWell(
      onTap: onTapOrderHistory,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        width: double.infinity,
        height: 110,
        decoration: AppTheme.customerCardDecoration,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 12, top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.5,
                      child: Text(
                        customer.shopName,
                        style: AppTheme.customerCardShopNameStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    CustomTitleRow(context,
                        title: customer.name, icon: Icons.person),
                    CustomTitleRow(context,
                        title: "+91 ${customer.phoneNo}", icon: Icons.phone),
                    CustomTitleRow(context,
                        title: "${customer.address}, ${customer.city}",
                        icon: Icons.location_on),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Stack(
                  children: [
                    ImageMemoryWidget(
                      image: customer.image,
                      radius: 50,
                      height: 50,
                      width: 50,
                      name: selectedSortOption !=
                              CustomerSorting.VisitingOrder.name
                          ? customer.name
                          : customer.visitingOrder.toString(),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Icon(
                        Icons.circle,
                        size: 16,
                        color: allOrders
                                    ?.where((element) =>
                                        element.customerId == customer.id &&
                                        element.createdAt.toDate().day ==
                                            DateTime.now().day)
                                    .isNotEmpty ??
                                false
                            ? Colors.green
                            : Colors.transparent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                // Take Order Button (Right side)
                InkWell(
                  onTap: onTapTakeOrder,
                  onLongPress: () {
                    // Show menu for additional options
                    showModalBottomSheet(
                      context: context,
                      builder: (context) => Container(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              leading: const Icon(Icons.shopping_cart),
                              title: const Text('Take Order'),
                              onTap: () {
                                Navigator.pop(context);
                                if (onTapTakeOrder != null) onTapTakeOrder!();
                              },
                            ),
                            ListTile(
                              leading: const Icon(Icons.add_shopping_cart),
                              title: const Text('Sale Products'),
                              onTap: () {
                                Navigator.pop(context);
                                onTapSaleProducts();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: Container(
                    height: 110,
                    width: 90,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [
                          Colors.blue.shade400,
                          Colors.blue.shade200,
                        ],
                      ),
                      borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(20)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.shopping_cart_outlined,
                          size: 32,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Take\nOrder',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Widget CustomTitleRow(BuildContext context,
    {required String title, required IconData icon}) {
  return Row(
    children: [
      Icon(icon, size: 14, color: Colors.grey),
      const SizedBox(width: 4),
      SizedBox(
        width: MediaQuery.of(context).size.width * 0.43,
        child: Text(
          title,
          style: AppTheme.customerCardOtherStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
