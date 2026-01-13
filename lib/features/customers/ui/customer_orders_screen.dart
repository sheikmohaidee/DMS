import 'dart:convert';
import 'package:beez_dms/core/utils/common_utils.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/app_config/model/app_config_model.dart';
import 'package:beez_dms/features/app_config/provider/business_info_provider.dart';
import 'package:beez_dms/features/cart/models/cart_item_model.dart';
import 'package:beez_dms/features/cart/provider/cart_provider.dart';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/deliver_confirmation/repositories/delivery_confirmation_repository.dart';
import 'package:beez_dms/features/orders/provider/customer_order_provider.dart';
import 'package:beez_dms/features/inventory/models/invoice_model.dart';
import 'package:beez_dms/features/inventory/provider/invoice_provider.dart';
import 'package:beez_dms/features/products/ui/sale_products_screen.dart';
import 'package:beez_dms/features/sales/models/sale_item_model.dart';
import 'package:beez_dms/features/sales/provider/sale_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/customer_info_widget.dart';
import 'package:beez_dms/theme/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class CustomerOrdersScreen extends ConsumerWidget {
  const CustomerOrdersScreen({
    super.key,
    required this.customer,
  });

  final Customer customer;

  Future<void> addPaymentPopup(WidgetRef ref, double dues, Sale sale) async {
    final bulkQuantityController =
        TextEditingController(text: dues.toStringAsFixed(2));
    ValueNotifier<PaymentMode> paymentModeNotifier =
        ValueNotifier(PaymentMode.cash);
    showDialog<bool>(
      context: ref.context,
      builder: (context) {
        return AlertDialog(
          // Use a different shape for a more "cut-off" look
          shape: const ContinuousRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
          backgroundColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 5),

          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payment',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Divider(),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.6,
                child: TextField(
                  controller: bulkQuantityController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Enter Amount',
                    hintStyle:
                        const TextStyle(fontSize: 14, color: Colors.grey),
                    prefixIcon:
                        const Icon(Icons.production_quantity_limits_rounded),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ValueListenableBuilder<PaymentMode>(
                valueListenable: paymentModeNotifier,
                builder: (context, paymentMode, _) {
                  return CupertinoSlidingSegmentedControl<PaymentMode>(
                    thumbColor: const Color(0xFFF6AF67),
                    groupValue: paymentMode,
                    children: const {
                      PaymentMode.cash: Text('Cash'),
                      PaymentMode.upi: Text('UPI'),
                    },
                    onValueChanged: (value) {
                      if (value != null) {
                        paymentModeNotifier.value = value;
                      }
                    },
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                  foregroundColor: AppTheme.AppPrimaryColor),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                ref.read(saleRepositoryProvider.notifier).updatePayment(
                    sale,
                    double.parse(bulkQuantityController.text),
                    paymentModeNotifier.value.name);
                Navigator.of(context).pop(true);
              },
              style: TextButton.styleFrom(
                  foregroundColor: AppTheme.AppPrimaryColor),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  void _completePayment(WidgetRef ref, BuildContext context, Sale order) async {
    // Get inventory first
    final routeInventory = await ref
        .watch(saleRepositoryProvider.notifier)
        .getRouteInventoryOnSales()
        .first;

    ref.read(selectedSalesNotifier.notifier).setSales(order);
    ref.read(selectedCustomerNotifier.notifier).setCustomer(customer);

    // Fix circular reference - availableStock uses closingQty which uses availableStock
    final cartItems = order.items.map((e) {
      final routeItem = routeInventory.first.inventory
          .firstWhere((element) => element.productId == e.productId);

      print("Closing qty for ${e.productName}: ${routeItem.closingQty}");

      // Calculate new quantities
      final newClosingQty = routeItem.closingQty -
          (order.status == LegacyOrderStatus.pending.name ? 0 : e.quantity);

      final newAvailableStock = newClosingQty;

      final newSoldQty = order.status == LegacyOrderStatus.pending.name
          ? routeItem.soldQty // Keep existing for pending
          : routeItem.soldQty + e.quantity; // Add to sold for completed

      // Validate quantities
      if (newClosingQty < 0 || newAvailableStock < 0 || newSoldQty < 0) {
        print('Invalid quantities for ${e.productName}: ' +
            'closing=$newClosingQty, ' +
            'available=$newAvailableStock, ' +
            'sold=$newSoldQty');
        throw Exception('Invalid quantities for ${e.productName}: ' +
            'closing=$newClosingQty, ' +
            'available=$newAvailableStock, ' +
            'sold=$newSoldQty');
      }

      return CartItem(
        productId: e.productId,
        name: e.productName,
        categoryName: routeItem.categoryName,
        price: e.price,
        status: e.status,
        quantity: e.quantity,
        availableStock: newAvailableStock,
        soldQty: newSoldQty,
        image: '',
        taxes: e.taxes,
      );
    }).toList();

    // Handle cancelled items similar to regular items
    final cancelledItems = order.cancelledItems.map((e) {
      final routeItem = routeInventory.first.inventory
          .firstWhere((element) => element.productId == e.productId);

      // For cancelled items, add back to closing qty
      final newClosingQty = routeItem.closingQty + e.quantity;

      // Update available stock
      final newAvailableStock = newClosingQty;

      // Reduce sold quantity for cancelled items
      final newSoldQty = routeItem.soldQty - e.quantity;

      // Validate quantities
      if (newClosingQty < 0 || newAvailableStock < 0 || newSoldQty < 0) {
        throw Exception('Invalid quantities for cancelled ${e.productName}: ' +
            'closing=$newClosingQty, ' +
            'available=$newAvailableStock, ' +
            'sold=$newSoldQty');
      }

      return CartItem(
        productId: e.productId,
        name: e.productName,
        categoryName: routeItem.categoryName,
        price: e.price,
        status: CartItemStatus.cancelled,
        quantity: e.quantity,
        availableStock: newAvailableStock,
        soldQty: newSoldQty,
        image: '',
      );
    }).toList();

    try {
      // Update cart
      ref.read(cartProvider.notifier).addAllItems(cartItems, cancelledItems);

      // Navigate
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SaleProductsScreen(
            customer: customer,
          ),
        ),
      );
    } catch (e) {
      // Show error to user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error completing payment: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerOrders = ref.watch(customerOrdersProvider(customer.id));
    final businessInfo = ref.watch(businessInfoProvider).value;

    const title = 'Orders History';
    final sortingValue = ref.watch(defaultSortBy);
    return Scaffold(
      appBar: AppBarWidget(title: title),
      body: Stack(
        children: [
          // ShopAppBarBackGround(context, 220),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomerInfoWidget(context, ref, displayShopName: true),
                  PopupMenuButton<String>(
                      padding: const EdgeInsets.all(8),
                      color: Colors.white,
                      icon: const Icon(Icons.sort),
                      onSelected: (String item) {},
                      itemBuilder: (BuildContext ctx) => sortBy.entries
                          .map((e) => PopupMenuItem<String>(
                                value: e.key,
                                child: Text(e.value),
                                onTap: () async {
                                  ref.read(defaultSortBy.notifier).state =
                                      e.key;
                                },
                              ))
                          .toList())
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: customerOrders.when(
                  data: (order) {
                    final orders = sortSales(
                        customerOrders.asData!.value, sortingValue, ref);
                    return ListView.separated(
                        separatorBuilder: (context, index) =>
                            const Divider(height: 0),
                        padding: EdgeInsets.zero,
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          final hasLastOrderDues =
                              index == 0 && (order.dues! > 0);
                          final isPending =
                              order.status == LegacyOrderStatus.pending.name;
                          final dues = (order.dues! > 0 || order.oldDues! > 0)
                              ? order.dues! > 0
                                  ? order.dues!
                                  : order.oldDues!
                              : 0.0;
                          final color = isPending ? Colors.red : Colors.green;
                          return GestureDetector(
                            onTap: () {
                              isPending
                                  ? _completePayment(ref, context, order)
                                  : showBillPopup(
                                      context: context,
                                      order: orders[index],
                                      ref: ref,
                                      businessInfo: businessInfo,
                                      customer: customer,
                                    );
                            },
                            onLongPress: () {
                              if (isPending) {
                                showBillPopup(
                                  context: context,
                                  order: orders[index],
                                  ref: ref,
                                  businessInfo: businessInfo,
                                  customer: customer,
                                );
                              }
                            },
                            child: ListTile(
                              contentPadding:
                                  EdgeInsets.only(left: 16, right: 16),
                              selectedColor: color,
                              selected: isPending,
                              trailing: SizedBox(
                                width: 120,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    hasLastOrderDues
                                        ? InkWell(
                                            splashColor: Colors.grey.shade200,
                                            borderRadius:
                                                BorderRadius.circular(50),
                                            onTap: () => addPaymentPopup(
                                                ref, dues, order),
                                            child: Image.asset(
                                              'images/split_payment.png',
                                              height: 28,
                                              width: 28,
                                              fit: BoxFit.contain,
                                              color: Colors.black,
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                    OrderStatusWidget(
                                        color: color, order: order),
                                  ],
                                ),
                              ),
                              title: Text(
                                  ' ${DateFormat(dateFormat).format(order.createdAt.toDate())}'),
                              subtitle: Text(
                                  dues > 0
                                      ? ' $CURRENCY${order.total.toStringAsFixed(2)} | Past Due: $CURRENCY${dues.toStringAsFixed(2)}'
                                      : ' $CURRENCY${order.total.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                            ),
                          );
                        });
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
}

// Show bill popup
Future<dynamic> showBillPopup({
  required BuildContext context,
  required Sale order,
  required WidgetRef ref,
  BusinessInfoConfig? businessInfo,
  required Customer customer,
}) {
  order.items.sort((a, b) => a.categoryName.compareTo(b.categoryName));

  final confirmationsAsync = ref.watch(
    deliveryConfirmationRepositoryProvider
        .select((repo) => repo.getConfirmationsByOrder(order.saleId)),
  );

  return showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape: const ContinuousRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(0)),
        ),
        backgroundColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        content: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const Text(
                      '-------------------------------------',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'RobotoMono', fontSize: 10),
                    ),
                    Text(
                      businessInfo?.businessName ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'RobotoMono',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Bill No: ${order.billNo}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${businessInfo?.address ?? ''}, ${businessInfo?.city ?? ''}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'RobotoMono',
                        fontSize: 10,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      '${businessInfo?.phoneNumber ?? ''}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'RobotoMono',
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '-------------------------------------',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontFamily: 'RobotoMono', fontSize: 10),
                    ),
                    const SizedBox(height: 8),
                    if (order.status.toLowerCase() == LegacyOrderStatus.pending.name)
                      Center(
                        child: Text(
                          '**** Pending Invoice ****',
                          style: const TextStyle(
                            fontFamily: 'RobotoMono',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Customer: ${order.customerName}',
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontFamily: 'RobotoMono',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Visited: ${DateFormat('dd-MMM').format(order.createdAt.toDate())}',
                              style: const TextStyle(
                                fontFamily: 'RobotoMono',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: Colors.black),
                    Row(
                      children: const [
                        Expanded(
                          flex: 3,
                          child: Text(
                            'ITEM',
                            style: TextStyle(
                              fontFamily: 'RobotoMono',
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(
                            'QTY',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontFamily: 'RobotoMono',
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'PRICE',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontFamily: 'RobotoMono',
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.black),
                    const SizedBox(height: 5),
                    ...order.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 2.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    '${item.categoryName}-${item.productName}',
                                    style: const TextStyle(
                                      fontFamily: 'RobotoMono',
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: Text(
                                    '${item.quantity}',
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontFamily: 'RobotoMono',
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    '$CURRENCY${item.price.toStringAsFixed(2)}',
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontFamily: 'RobotoMono',
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (item.taxes.isNotEmpty)
                              Text(
                                  '${item.taxes.map((tax) => '${tax.taxType.toUpperCase()} ${tax.percentage.toStringAsFixed(2)}%').join(', ')}',
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: AppTheme.gray3Color)),
                          ],
                        ),
                      ),
                    ),
                    if (order.cancelledItems.isNotEmpty) ...[
                      Row(
                        children: [
                          Expanded(child: const Divider(color: Colors.black)),
                          const SizedBox(width: 5),
                          Text(
                            'Cancelled Items',
                            style: TextStyle(
                              fontFamily: 'RobotoMono',
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade700,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Expanded(child: const Divider(color: Colors.black)),
                        ],
                      ),
                      ...order.cancelledItems.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 2.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  '${item.categoryName}-${item.productName}',
                                  style: const TextStyle(
                                    fontFamily: 'RobotoMono',
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  '-${item.quantity}',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontFamily: 'RobotoMono',
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  '-$CURRENCY${item.price.toStringAsFixed(2)}',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontFamily: 'RobotoMono',
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const Divider(color: Colors.black),
                    if (order.subTotal != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'SUBTOTAL: $CURRENCY${order.subTotal!.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontFamily: 'RobotoMono',
                            color: Colors.black,
                          ),
                        ),
                      ),
                    if (order.taxAmount != 0)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'TAX: $CURRENCY${order.taxAmount!.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontFamily: 'RobotoMono',
                            color: Colors.black,
                          ),
                        ),
                      ),
                    if (order.discount != 0)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'DISCOUNT: $CURRENCY${order.discount!.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontFamily: 'RobotoMono',
                            color: Colors.black,
                          ),
                        ),
                      ),
                    if (order.oldDues != null && order.oldDues! > 0)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'OLD DUES: $CURRENCY${order.oldDues!.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontFamily: 'RobotoMono',
                            color: Colors.black,
                          ),
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'TOTAL: $CURRENCY${order.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontFamily: 'RobotoMono',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const Divider(color: Colors.black),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'PAID AMOUNT: $CURRENCY${calculateTotalPaidAmount(order).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontFamily: 'RobotoMono',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    if (order.splitPayments != null &&
                        order.splitPayments!.isNotEmpty) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '(${formatPaidAmount(order)})',
                          style: const TextStyle(
                            fontFamily: 'RobotoMono',
                            fontSize: 10,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                    ],
                    if (order.dues! > 0)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'NEW DUES: $CURRENCY${order.dues!.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontFamily: 'RobotoMono',
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    StreamBuilder(
                      stream: confirmationsAsync,
                      builder: (context, snapshot) {
                        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                          final imageMemory = snapshot
                              .data!.first.acknowledgement
                              .split(',')
                              .last;
                          if (imageMemory.isNotEmpty) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 10),
                                const Text(
                                  'Signature:',
                                  style: TextStyle(
                                    fontFamily: 'RobotoMono',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                    color: Colors.black,
                                  ),
                                ),
                                Image.memory(base64Decode(imageMemory),
                                    height: 50),
                              ],
                            );
                          }
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'TOTAL ITEMS: ${order.items.length}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'RobotoMono',
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.black,
                      ),
                    ),
                    const Text(
                      'THANK YOU!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'RobotoMono',
                        fontSize: 14,
                        color: Colors.black,
                      ),
                    ),
                    const Text(
                      'www.zealarc.com',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'RobotoMono',
                        fontSize: 14,
                        color: Colors.black,
                      ),
                    ),
                    const Text(
                      '-------------------------------------',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'RobotoMono',
                        fontSize: 10,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: -10,
              right: -10,
              child: IconButton(
                icon: const Icon(Icons.cancel),
                color: Colors.grey,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
        actions: [
          Align(
            alignment: Alignment.bottomCenter,
            child: TextButton.icon(
              onPressed: () {
                ref.read(invoiceRepositoryProvider.notifier).printInvoice(
                      PrintInvoice(
                        date: order.createdAt.toDate().toString(),
                        customerName: customer.name,
                        items: order.items
                            .map((item) => SaleItems(
                                  categoryName: item.categoryName,
                                  productName: item.productName,
                                  quantity: item.quantity,
                                  price: item.price,
                                  total: item.price * item.quantity,
                                  productId: item.productId,
                                ))
                            .toList(),
                        invoiceId: order.saleId,
                        customerId: order.customerId,
                        salesmanId: order.salesmanId,
                        createdAt: Timestamp.now(),
                        dues: order.dues!,
                        paidAmount: order.paidAmount!,
                        orderTotal: order.total,
                        subTotal: order.subTotal,
                        discount: order.discount,
                        oldDues: order.oldDues,
                      ),
                    );
              },
              icon: Icon(Icons.print, color: Colors.grey.shade700),
              label: Text(
                'Print',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontFamily: 'RobotoMono',
                ),
              ),
            ),
          ),
        ],
        actionsPadding: const EdgeInsets.only(bottom: 10),
      );
    },
  );
}

class OrderStatusWidget extends StatelessWidget {
  const OrderStatusWidget({
    super.key,
    required this.color,
    required this.order,
  });

  final MaterialColor color;
  final Sale order;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.15,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: color[100],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        order.status,
        textAlign: TextAlign.center,
        style: TextStyle(color: color),
      ),
    );
  }
}
