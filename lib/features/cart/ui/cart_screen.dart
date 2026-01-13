// ignore_for_file: use_build_context_synchronously, must_be_immutable
import 'package:beez_dms/app/providers.dart';
import 'package:beez_dms/app/sales_app_flow.dart';
import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/cart/models/cart_item_model.dart';
import 'package:beez_dms/features/cart/provider/cart_provider.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/customers/ui/customer_orders_screen.dart';
import 'package:beez_dms/features/deliver_confirmation/ui/signature_pad.dart';
import 'package:beez_dms/features/inventory/models/invoice_model.dart';
import 'package:beez_dms/features/inventory/provider/invoice_provider.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/routes/provider/route_inventory_repository.dart';
import 'package:beez_dms/features/routes/provider/route_repository.dart';
import 'package:beez_dms/features/sales/provider/sale_provider.dart';
import 'package:beez_dms/features/sales/models/sale_item_model.dart';
import 'package:beez_dms/features/trail/provider/trail_provider.dart';
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/billNo_generator_utils.dart';
import 'package:beez_dms/shared/widgets/cart_navbar_widget.dart';
import 'package:beez_dms/shared/widgets/customer_info_widget.dart';
import 'package:beez_dms/shared/widgets/image_memory_widget.dart';
import 'package:beez_dms/shared/widgets/landing_screen.dart';
import 'package:beez_dms/theme/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

bool isLoading = false;

class CartScreen extends ConsumerWidget {
  CartScreen({super.key});

  get onRemoveFromCart => null;

  get onAddToCart => null;

  Future<void> _showAlertDialog(
    BuildContext ctx,
    WidgetRef ref,
    List<CartItem> cartItems,
    double cartTotal,
  ) async {
    final discountController = TextEditingController();
    final paidAmountController = TextEditingController();
    final discountNotifier = ValueNotifier<double>(0.0);
    final paidAmountNotifier = ValueNotifier<double>(0.0);
    final paidAmountErrorNotifier = ValueNotifier<String?>(null);
    final duesNotifier = ValueNotifier<double>(0.0);
    ValueNotifier<PaymentMode> paymentModeNotifier =
        ValueNotifier(PaymentMode.cash);
    ValueNotifier<bool> taxEnabledNotifier = ValueNotifier<bool>(false);

    // Function to calculate item price with tax
    double calculateItemPriceWithTax(CartItem item) {
      if (!taxEnabledNotifier.value) return item.price;

      double totalTaxPercentage = item.taxes?.fold<double>(
              0, (previousValue, tax) => previousValue + tax.percentage) ??
          0;

      return item.price * (1 + totalTaxPercentage / 100);
    }

    // Function to calculate total with tax
    double calculateTotalWithTax(List<CartItem> items) {
      return items.fold<double>(0, (sum, item) {
        final itemPrice = calculateItemPriceWithTax(item);
        return sum + (itemPrice * item.quantity);
      });
    }

    // Function to calculate items
    double calculateItemsSubTotal(List<CartItem> items) {
      return items.fold<double>(
        0,
        (sum, item) => sum + (item.price * item.quantity),
      );
    }

    // Function to calculate total tax amount
    double calculateTotalTaxAmount(List<CartItem> items) {
      return items.fold<double>(0, (sum, item) {
        if (!taxEnabledNotifier.value) return 0.0;

        double totalTaxPercentage = item.taxes?.fold<double>(
                0, (previousValue, tax) => previousValue + tax.percentage) ??
            0;

        double taxAmountPerItem = item.price * (totalTaxPercentage / 100);
        return sum + (taxAmountPerItem * item.quantity);
      });
    }

    double calculateTotal(double subtotal, double discount, double oldDues) {
      return (subtotal - discount + oldDues).clamp(0, double.infinity);
    }

    final customer = ref.watch(selectedCustomerNotifier);

    // Fetch dues asynchronously from the repository
    final oldDues = await ref.read(invoiceByCustomerProvider({
      'customerId': customer.id,
    }).future);

    bool _clearButtonPressed = false;

    final groupedCartItems = cartItems.fold<Map<String, List<CartItem>>>(
      {},
      (previousValue, element) {
        final category = element.categoryName;
        if (previousValue.containsKey(category)) {
          previousValue[category]!.add(element);
        } else {
          previousValue[category] = [element];
        }
        return previousValue;
      },
    );

    await showDialog(
      context: ctx,
      builder: (BuildContext context) {
        return Center(
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(20),
              decoration: AppTheme.showDialogDecoration,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        'Confirm Payment',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Divider(),
                    CustomerInfoWidget(
                      context,
                      ref,
                      displayShopName: true,
                      isCartDialog: true,
                    ),
                    const SizedBox(height: 20),
                    ValueListenableBuilder<bool>(
                      valueListenable: taxEnabledNotifier,
                      builder: (context, taxEnabled, _) {
                        calculateTotalWithTax(cartItems);

                        return ListView.builder(
                          shrinkWrap: true,
                          itemCount: groupedCartItems.length,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            final category =
                                groupedCartItems.keys.elementAt(index);

                            final totalQtyByCategory =
                                groupedCartItems[category]!.fold<int>(
                                    0, (sum, item) => sum + item.quantity);

                            final categoryAmount = groupedCartItems[category]!
                                .fold(0.0, (sum, item) {
                              final itemPrice = calculateItemPriceWithTax(item);
                              return sum + (itemPrice * item.quantity);
                            });

                            final categorySubTitle =
                                'Total Quantity: $totalQtyByCategory | Items: ${groupedCartItems[category]!.length} | Amount: $CURRENCY${categoryAmount.toStringAsFixed(2)}';

                            final itemsInCategory = groupedCartItems[category]!;
                            return Column(
                              children: [
                                Text(category, style: TextStyle(fontSize: 10)),
                                Text(categorySubTitle,
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.gray3Color)),
                                const SizedBox(height: 5),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: itemsInCategory.length,
                                  itemBuilder: (context, innerIndex) {
                                    final item = itemsInCategory[innerIndex];
                                    final itemPriceWithTax =
                                        calculateItemPriceWithTax(item);
                                    final totalItemPrice =
                                        itemPriceWithTax * item.quantity;

                                    return Table(
                                      children: [
                                        TableRow(children: [
                                          Text(item.name),
                                          Text(
                                              '${item.quantity} x ${itemPriceWithTax.toStringAsFixed(2)}',
                                              textAlign: TextAlign.right),
                                          if (taxEnabled)
                                            Text(
                                              '${item.taxes?.fold<double>(0, (previousValue, tax) => previousValue + tax.percentage).toStringAsFixed(2) ?? 0.0}%',
                                              textAlign: TextAlign.right,
                                            ),
                                          Text(
                                            '$CURRENCY${totalItemPrice.toStringAsFixed(2)}',
                                            textAlign: TextAlign.right,
                                          ),
                                        ]),
                                      ],
                                    );
                                  },
                                ),
                                if (index < groupedCartItems.length - 1)
                                  const Divider(),
                              ],
                            );
                          },
                        );
                      },
                    ),
                    const Divider(),
                    ValueListenableBuilder<bool>(
                      valueListenable: taxEnabledNotifier,
                      builder: (context, taxEnabled, _) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Apply Taxes:'),
                            CupertinoSlidingSegmentedControl<bool>(
                              thumbColor: const Color(0xFFF6AF67),
                              groupValue: taxEnabled,
                              children: const {
                                true: Text('Yes'),
                                false: Text('No'),
                              },
                              onValueChanged: (value) {
                                if (value != null) {
                                  taxEnabledNotifier.value = value;
                                  // Recalculate totals when tax setting changes
                                  final newCartTotal =
                                      calculateTotalWithTax(cartItems);
                                  final total = calculateTotal(newCartTotal,
                                      discountNotifier.value, oldDues);
                                  if (!_clearButtonPressed) {
                                    paidAmountController.text =
                                        total.toStringAsFixed(2);
                                    paidAmountNotifier.value = total;
                                    duesNotifier.value = total - total;
                                  }
                                }
                              },
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    ValueListenableBuilder<bool>(
                      valueListenable: taxEnabledNotifier,
                      builder: (context, taxEnabled, _) {
                        final currentCartTotal =
                            calculateTotalWithTax(cartItems);
                        final totalTaxAmount =
                            calculateTotalTaxAmount(cartItems);
                        final originalSubtotal = cartItems.fold<double>(0,
                            (sum, item) => sum + (item.price * item.quantity));

                        return ValueListenableBuilder<double>(
                          valueListenable: discountNotifier,
                          builder: (context, discount, _) {
                            final total = calculateTotal(
                                currentCartTotal, discount, oldDues);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                TextField(
                                  controller: discountController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: 'Discount Amount',
                                    hintStyle: const TextStyle(
                                        fontSize: 14, color: Colors.grey),
                                    prefixIcon:
                                        const Icon(Icons.discount_outlined),
                                    suffixIcon: discountController
                                            .text.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(Icons.cancel),
                                            onPressed: () {
                                              discountController.clear();
                                              discountNotifier.value = 0.0;
                                              duesNotifier.value =
                                                  calculateTotal(
                                                          currentCartTotal,
                                                          0,
                                                          oldDues) -
                                                      paidAmountNotifier.value;
                                            },
                                          )
                                        : null,
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: Colors.grey.shade400),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderSide:
                                          BorderSide(color: Colors.grey),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  onChanged: (value) {
                                    final parsed =
                                        double.tryParse(value) ?? 0.0;
                                    discountNotifier.value = parsed;
                                    duesNotifier.value = calculateTotal(
                                            currentCartTotal, parsed, oldDues) -
                                        paidAmountNotifier.value;
                                  },
                                ),
                                const SizedBox(height: 8),
                                Text(
                                    'Subtotal: ₹${originalSubtotal.toStringAsFixed(2)}'),
                                if (taxEnabled)
                                  Text(
                                    'Tax: ₹${totalTaxAmount.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                Text(
                                    'Discount: ₹${discount.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red)),
                                Text(
                                    'Old Dues: ₹${oldDues.toStringAsFixed(2)}'),
                                Text('Total: ₹${total.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 10),
                                ValueListenableBuilder<double>(
                                  valueListenable: paidAmountNotifier,
                                  builder: (context, paidAmount, _) {
                                    final total = calculateTotal(
                                        currentCartTotal,
                                        discountNotifier.value,
                                        oldDues);
                                    if (_clearButtonPressed == false) {
                                      paidAmountController.text =
                                          total.toStringAsFixed(2);
                                      paidAmountNotifier.value = total;
                                      duesNotifier.value = total - total;
                                    }
                                    return ValueListenableBuilder<String?>(
                                      valueListenable: paidAmountErrorNotifier,
                                      builder: (context, errorText, _) {
                                        return TextField(
                                          controller: paidAmountController,
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            hintText: 'Enter Paid Amount',
                                            hintStyle: const TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey),
                                            prefixIcon: const Icon(
                                                Icons.currency_rupee),
                                            errorText: errorText,
                                            suffixIcon: paidAmountController
                                                    .text.isNotEmpty
                                                ? IconButton(
                                                    icon: const Icon(
                                                        Icons.cancel),
                                                    onPressed: () {
                                                      paidAmountController
                                                          .clear();
                                                      paidAmountNotifier.value =
                                                          0.0;
                                                      duesNotifier.value =
                                                          calculateTotal(
                                                              currentCartTotal,
                                                              discountNotifier
                                                                  .value,
                                                              oldDues);
                                                      paidAmountErrorNotifier
                                                          .value = null;
                                                      _clearButtonPressed =
                                                          true;
                                                    },
                                                  )
                                                : null,
                                            enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Colors.grey.shade400),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                                  color: Colors.grey),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                          onChanged: (value) {
                                            final parsed =
                                                double.tryParse(value) ?? 0.0;
                                            if (parsed > total) {
                                              paidAmountErrorNotifier.value =
                                                  'Paid amount cannot exceed total.';
                                            } else {
                                              paidAmountNotifier.value = parsed;
                                              duesNotifier.value =
                                                  total - parsed;
                                              paidAmountErrorNotifier.value =
                                                  null;
                                            }
                                          },
                                        );
                                      },
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    ValueListenableBuilder<PaymentMode>(
                      valueListenable: paymentModeNotifier,
                      builder: (context, paymentMode, _) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Select Payment Method:'),
                            CupertinoSlidingSegmentedControl<PaymentMode>(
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
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    ValueListenableBuilder<bool>(
                      valueListenable: taxEnabledNotifier,
                      builder: (context, taxEnabled, _) {
                        final currentCartTotal =
                            calculateTotalWithTax(cartItems);
                        calculateTotal(
                            currentCartTotal, discountNotifier.value, oldDues);

                        return ValueListenableBuilder<double>(
                          valueListenable: duesNotifier,
                          builder: (context, newDues, _) {
                            return Column(
                              children: [
                                Text(
                                    'Paid Amount: ₹${paidAmountNotifier.value.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                Text(
                                    'New Dues: ₹${newDues.toStringAsFixed(2)}'),
                              ],
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ElevatedButton(
                            child: const Text('Invoice'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.gray2Color,
                              foregroundColor: AppTheme.buttonTextColor,
                            ),
                            onPressed: () async {
                              Navigator.of(context).pop();
                              final currentCartTotal =
                                  calculateTotalWithTax(cartItems);
                              final totalTaxAmount =
                                  calculateTotalTaxAmount(cartItems);
                              final itemSubTotal =
                                  calculateItemsSubTotal(cartItems);
                              await _saleProduct(
                                ctx,
                                ref,
                                cartItems,
                                calculateTotal(currentCartTotal,
                                    discountNotifier.value, oldDues),
                                PaymentMode.none.name,
                                LegacyOrderStatus.pending.name,
                                itemSubTotal,
                                discountNotifier.value,
                                duesNotifier.value,
                                paidAmountNotifier.value,
                                oldDues,
                                totalTaxAmount,
                              );
                            }),
                        ElevatedButton(
                          child: const Text('Proceed'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.buttonColor,
                            foregroundColor: AppTheme.buttonTextColor,
                          ),
                          onPressed: paidAmountErrorNotifier.value == null
                              ? () async {
                                  if (paidAmountNotifier.value < 0.0) return;
                                  Navigator.of(context).pop();
                                  final currentCartTotal =
                                      calculateTotalWithTax(cartItems);
                                  final totalTaxAmount =
                                      calculateTotalTaxAmount(cartItems);
                                  final itemSubTotal =
                                      calculateItemsSubTotal(cartItems);
                                  await _saleProduct(
                                    ctx,
                                    ref,
                                    cartItems,
                                    calculateTotal(currentCartTotal,
                                        discountNotifier.value, oldDues),
                                    paymentModeNotifier.value.name,
                                    LegacyOrderStatus.success.name,
                                    itemSubTotal,
                                    discountNotifier.value,
                                    duesNotifier.value,
                                    paidAmountNotifier.value,
                                    oldDues,
                                    totalTaxAmount,
                                  );
                                }
                              : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _saleProduct(
    BuildContext context,
    WidgetRef ref,
    List<CartItem> cartItems,
    double cartTotal,
    String paymentMode,
    String status,
    double subTotal,
    double discount,
    double newDues,
    double paidAmount,
    double oldDues,
    double taxAmount,
  ) async {
    try {
      final user = ref.watch(userProvider);
      final customer = ref.watch(selectedCustomerNotifier);
      const Uuid uuid = Uuid();
      final selectedSale = ref.watch(selectedSalesNotifier);
      final saleId = selectedSale.saleId;
      final isTrialActive = ref.watch(trialStatusProvider).value ?? false;
      final cancelledItems = ref.watch(cartProvider.notifier).getCancelledCart;

      final firestore = ref.read(firestoreProvider);

      String billNo = selectedSale.billNo;

      print(
          'Debug _saleProduct: billNo=$billNo cartTotal=$cartTotal, paidAmount=$paidAmount, newDues=$newDues, oldDues=$oldDues');

//  Generate bill number ONLY when status is SUCCESS
      if ((selectedSale.billNo.isEmpty)) {
        billNo = await generateSequentialBillNo(firestore);
      }

      // reset old dues if cart total is paid in full
      oldDues = cartTotal == paidAmount ? 0.0 : oldDues;
      Sale sales = Sale(
        billNo: billNo,
        saleId: saleId != "" ? saleId : uuid.v4(),
        routeId: customer.routeId,
        salesmanId: user!.userId,
        customerId: customer.id,
        customerName: customer.name,
        createdAt: saleId != "" ? selectedSale.createdAt : Timestamp.now(),
        paymentMode: paymentMode,
        total: cartTotal,
        cancelledItems: cancelledItems
            .map((e) => SaleItem(
                  productId: e.productId,
                  productName: e.name,
                  quantity: e.quantity,
                  price: e.price,
                  status: CartItemStatus.cancelled,
                  categoryName: e.categoryName,
                ))
            .toList(),
        items: cartItems
            .map((e) => SaleItem(
                productId: e.productId,
                productName: e.name,
                quantity: e.quantity,
                price: e.price,
                status: CartItemStatus.sold,
                categoryName: e.categoryName,
                taxes: e.taxes ?? []))
            .toList(),
        status: status,
        discount: discount,
        dues: newDues,
        paidAmount: paidAmount,
        subTotal: subTotal,
        oldDues: oldDues,
        taxAmount: taxAmount,
      );

      ref.read(saleRepositoryProvider.notifier).confirmSale(sales, cartItems);
      ref.read(selectedSalesNotifier.notifier).setSales(Sale.emptyModel);
      if (paymentMode != PaymentMode.none.name)
        ref.read(invoiceRepositoryProvider.notifier).addOrUpdateInvoice(
              Invoice(
                invoiceId: '',
                date: sales.createdAt.toDate().toString(),
                customerName: customer.name,
                customerId: customer.id,
                salesmanId: user.userId,
                orderTotal: cartTotal,
                paidAmount: paidAmount,
                dues: newDues,
                createdAt: Timestamp.now(),
              ),
            );

      ref.read(cartProvider.notifier).clearCart();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == LegacyOrderStatus.success.name
                ? 'Order placed successfully!'
                : 'Order saved as pending',
          ),
        ),
      );

      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (context) => const App()), (_) => false);
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => CustomerOrdersScreen(customer: customer)));
      if (paymentMode != PaymentMode.none.name && isTrialActive)
        Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SignaturePad(orderId: sales.saleId),
            ));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading products: $e')),
      );
    }
  }

  Future<void> _loadProductsToRoute(
    BuildContext context,
    WidgetRef ref,
    List<CartItem> cartItems,
  ) async {
    try {
      final user = ref.watch(userProvider);
      final routeInventory = await ref
          .read(routeInventoryRepositoryProvider.notifier)
          .getRouteInventoryOnSales(user!.userId);

      final vehicleId = (await ref
                  .read(routeRepositoryProvider.notifier)
                  .getRouteBySalesman(user.userId))
              ?.vehicleId ??
          '';

      if (routeInventory.isNotEmpty &&
          routeInventory.first.status != RouteStatus.closed) {
        final firstRoute = routeInventory.first;
        firstRoute.status = RouteStatus.onSales;
        for (var item in cartItems) {
          final index = firstRoute.inventory
              .indexWhere((e) => e.productId == item.productId);

          if (index != -1) {
            firstRoute.inventory[index].loadedQty += item.quantity;
            firstRoute.inventory[index].closingQty += item.quantity;
          } else {
            firstRoute.inventory.add(
              RouteInventory(
                productId: item.productId,
                productName: item.name,
                productPrice: item.price,
                categoryName: item.categoryName,
                loadedQty: item.quantity,
                soldQty: 0,
                closingQty: item.quantity,
                damagedQty: 0,
              ),
            );
          }
        }

        ref
            .read(routeInventoryRepositoryProvider.notifier)
            .confirmLoad(firstRoute);
      } else {
        final routeId = const Uuid().v4();
        final newRoute = RouteModel(
          routeId: routeId,
          name: user.name,
          createdAt: Timestamp.now(),
          vehicleId: vehicleId,
          visitDays: [],
          salesmanId: user.userId,
          status: RouteStatus.onSales,
          inventory: cartItems
              .map(
                (e) => RouteInventory(
                  productId: e.productId,
                  productName: e.name,
                  productPrice: e.price,
                  categoryName: e.categoryName,
                  loadedQty: e.quantity,
                  soldQty: 0,
                  closingQty: 0,
                  damagedQty: 0,
                ),
              )
              .toList(),
        );
        ref
            .read(routeInventoryRepositoryProvider.notifier)
            .confirmLoad(newRoute);
      }

      print(
          'Debug _loadProductsToRoute: cartItems=${cartItems.length}, user=${user.userId}');

      ref.read(cartProvider.notifier).clearCart();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Products loaded successfully!')),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LandingScreen()),
        (Route<dynamic> route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading products: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingSalesAsync = ref.watch(pendingSalesProvider);

    final pendingSales = pendingSalesAsync.maybeWhen(
      data: (sales) => sales,
      orElse: () => <Sale>[],
    );
    final appContext = ref.watch(appContextNotifier);
    final cartItems = [...ref.watch(cartProvider)];
    cartItems.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    final cartTotal = ref.watch(cartTotalProvider);
    final isLoadProductCart = appContext == AppContext.salesman.name;
    final title = isLoadProductCart ? 'Load Cart' : 'Sell Cart';

    return Scaffold(
      appBar: AppBarWidget(
        title: title,
      ),
      bottomNavigationBar: cartItems.isEmpty
          ? null
          : StatefulBuilder(builder: (context, setState) {
              return CartNavBarWidget(
                context,
                title: isLoading
                    ? ''
                    : isLoadProductCart
                        ? 'Load Product'
                        : 'Place Order',
                cartTotal: cartTotal.toStringAsFixed(2),
                onTop: () async {
                  if (isLoadProductCart) {
                    if (isLoading) return;
                    setState(() => isLoading = true);
                    await _loadProductsToRoute(context, ref, cartItems);
                    setState(() => isLoading = false);
                  } else {
                    _showAlertDialog(context, ref, cartItems, cartTotal);
                  }
                },
              );
            }),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: cartItems.isNotEmpty
                    ? ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: cartItems.length,
                        itemBuilder: (context, index) {
                          final item = cartItems[index];

                          return Dismissible(
                            key: Key(item.productId),
                            direction: DismissDirection.endToStart,
                            onDismissed: (direction) {
                              ref.read(cartProvider.notifier).removeItem(
                                  item, ref,
                                  productId: item.productId);
                            },
                            background: Container(
                              alignment: Alignment.centerRight,
                              color: Colors.red.shade200,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 16.0),
                                child: Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            child: ListTile(
                              title: Text(item.name),
                              subtitle: Text(
                                  '$CURRENCY${item.price.toStringAsFixed(2)}'),
                              leading: ImageMemoryWidget(
                                  image: item.image,
                                  radius: 50,
                                  width: 50,
                                  height: 50,
                                  name: item.name,
                                  whiteBackground: true),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                      icon: const Icon(
                                          Icons.remove_circle_outline),
                                      onPressed: () {
                                        {
                                          // reduce quantity by 1 when - button is pressed
                                          if (item.quantity > 1) {
                                            if (isLoadProductCart) {
                                              // Load product cart
                                              ref
                                                  .read(cartProvider.notifier)
                                                  .updateLoadQuantity(
                                                      item.productId,
                                                      item.quantity - 1);
                                            } else {
                                              // Sell product cart
                                              ref
                                                  .read(cartProvider.notifier)
                                                  .removeQuantity(item, ref,
                                                      productId:
                                                          item.productId);
                                            }
                                          } else {
                                            ref
                                                .read(cartProvider.notifier)
                                                .removeItem(item, ref,
                                                    productId: item.productId);
                                          }
                                        }
                                      }),
                                  Text(item.quantity.toString()),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () {
                                      if (isLoadProductCart) {
                                        ref
                                            .read(cartProvider.notifier)
                                            .updateLoadQuantity(item.productId,
                                                item.quantity + 1);
                                      } else {
                                        final routeInventory = ref
                                            .read(saleRepositoryProvider)
                                            .first
                                            .inventory
                                            .firstWhere((e) =>
                                                e.productId == item.productId);

                                        final pendingQty = pendingSales
                                            .expand((s) => s.items)
                                            .where((i) =>
                                                i.productId == item.productId)
                                            .fold<int>(0,
                                                (sum, i) => sum + i.quantity);

                                        final availableStock =
                                            routeInventory.loadedQty -
                                                routeInventory.soldQty -
                                                pendingQty;
                                        final displayStock =
                                            availableStock - item.quantity;
                                        Text(
                                            'Stock: ${displayStock < 0 ? 0 : displayStock}');

                                        if (availableStock > 0) {
                                          ref
                                              .read(cartProvider.notifier)
                                              .addQuantity(item.productId,
                                                  availableStock);
                                        }
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                    : const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_cart_outlined, size: 64),
                            Text('Empty Cart'),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
