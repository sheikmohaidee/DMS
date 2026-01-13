import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/cart/models/cart_item_model.dart';
import 'package:beez_dms/features/cart/provider/cart_provider.dart';
import 'package:beez_dms/features/customers/models/customer_model.dart';
import 'package:beez_dms/features/customers/provider/customer_provider.dart';
import 'package:beez_dms/features/products/provider/product_provider.dart';
import 'package:beez_dms/features/products/ui/load_product_screen.dart';
import 'package:beez_dms/features/routes/models/route_model.dart';
import 'package:beez_dms/features/sales/models/sale_item_model.dart';
import 'package:beez_dms/features/sales/provider/sale_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/customer_info_widget.dart';
import 'package:beez_dms/shared/widgets/product_card_widget.dart';
import 'package:beez_dms/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SaleProductsScreen extends ConsumerStatefulWidget {
  final Customer customer;
  const SaleProductsScreen({
    super.key,
    required this.customer,
  });

  @override
  ConsumerState<SaleProductsScreen> createState() => _SaleProductsScreenState();
}

class _SaleProductsScreenState extends ConsumerState<SaleProductsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appContextNotifier.notifier).setContext(AppContext.admin.name);
      ref.read(selectedCustomerNotifier.notifier).setCustomer(widget.customer);
    });
  }

  @override
  Widget build(BuildContext context) {
    final routeInventoryStream =
        ref.watch(saleRepositoryProvider.notifier).getRouteInventoryOnSales();
    // ignore: deprecated_member_use
    return WillPopScope(
        onWillPop: () => _confirmExitIfCartNotEmpty(context, ref),
        child: Scaffold(
          appBar: AppBarWidget(
            title: widget.customer.shopName,
            trailing: true,
            onBackPressed: () async {
              final shouldExit = await _confirmExitIfCartNotEmpty(context, ref);
              if (shouldExit) {
                if (mounted) {
                  Navigator.of(context).pop();
                }
              }
            },
          ),
          body: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomerInfoWidget(context, ref),
                  const SizedBox(height: 10),
                  Padding(
                      padding: EdgeInsets.only(left: 15, right: 15, top: 10),
                      child:
                          Text('Categories', style: AppTheme.TitleTextStyle)),
                  const SizedBox(height: 10),
                  const FilterChipsBar(),
                  const SizedBox(height: 10),
                  Expanded(
                    child: StreamBuilder<List<RouteModel>>(
                      stream: routeInventoryStream,
                      builder: (context, snapshot) {
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Center(
                            child: Text(
                              'No products found',
                              style: TextStyle(fontSize: 20),
                            ),
                          );
                        }
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Error: ${snapshot.error?.toString() ?? 'Unknown error'}',
                              style: const TextStyle(color: Colors.red),
                            ),
                          );
                        }
                        String selectedCategory =
                            ref.watch(selectedCategoryProvider);
                        final inventory = snapshot.data!.first.inventory
                            .where((e) => e.categoryName == selectedCategory)
                            .toList();
                        return GridView.builder(
                          padding: const EdgeInsets.only(left: 10, right: 10),
                          shrinkWrap: true,
                          itemCount: inventory.length,
                          itemBuilder: (context, index) {
                            final routeInventory = inventory[index];
                            final product = ref
                                .watch(productProvider.notifier)
                                .getProductById(routeInventory.productId, ref);

                            final cartItem = ref.watch(cartProvider).firstWhere(
                                  (item) => item.productId == product.id,
                                  orElse: () => CartItem(
                                      productId: product.id,
                                      quantity: 0,
                                      categoryName: product.category,
                                      name: product.name,
                                      price: product.price,
                                      image: product.image),
                                );

                            final selectedSale =
                                ref.watch(selectedSalesNotifier);
                            final isPendingEdit = selectedSale
                                    .saleId.isNotEmpty &&
                                selectedSale.status == LegacyOrderStatus.pending.name;

                            final pendingSalesAsync =
                                ref.watch(pendingSalesProvider);

                            final pendingSales = pendingSalesAsync.maybeWhen(
                              data: (sales) => sales,
                              orElse: () => <Sale>[],
                            );

                            final pendingQty = pendingSales
                                .where((s) =>
                                    !isPendingEdit ||
                                    s.saleId != selectedSale.saleId)
                                .expand((s) => s.items)
                                .where((i) =>
                                    i.productId == routeInventory.productId)
                                .fold<int>(0, (sum, i) => sum + i.quantity);

                            final availableStock = routeInventory.loadedQty -
                                routeInventory.soldQty -
                                pendingQty;
                            final displayStock =
                                availableStock - cartItem.quantity;

                            return ProductCardWidget(
                              context,
                              onLongPress: () => bulkUploadPopup(
                                  product, cartItem, ref, false),
                              product: product,
                              cartItem: cartItem,

                              onBulkAddToCart: () {
                                final bulkQty = product.bulkQuantity ?? 1;
                                final currentQty = cartItem.quantity;
                                final remainingStock =
                                    availableStock - currentQty;

                                if (remainingStock > 0) {
                                  final quantityToAdd =
                                      remainingStock >= bulkQty
                                          ? bulkQty
                                          : remainingStock;

                                  ref
                                      .read(cartProvider.notifier)
                                      .bulkAddQuantity(
                                        CartItem(
                                          categoryName: product.category,
                                          productId: product.id,
                                          name: product.name,
                                          price: product.price,
                                          image: product.image,
                                          soldQty: routeInventory.soldQty,
                                          quantity: quantityToAdd,
                                          taxes: product.taxes,
                                        ),
                                        productId: product.id,
                                        quantity: quantityToAdd,
                                        availableStock: availableStock,
                                      );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Out of Stock'),
                                      duration: Duration(milliseconds: 500),
                                    ),
                                  );
                                }
                              },

                              // routeInventoryStock: availableStock,
                              routeInventoryStock:
                                  displayStock < 0 ? 0 : displayStock,

                              /// Called when you tap the entire product card
                              onTap: () {
                                if (cartItem.quantity < availableStock) {
                                  ref.read(cartProvider.notifier).addItem(
                                        CartItem(
                                          categoryName: product.category,
                                          productId: product.id,
                                          name: product.name,
                                          price: product.price,
                                          image: product.image,
                                          soldQty: routeInventory.soldQty,
                                          taxes: product.taxes,
                                        ),
                                      );

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Added to cart'),
                                      duration: Duration(milliseconds: 500),
                                    ),
                                  );
                                }
                              },
                              onAddToCart: () {
                                // final remaining =
                                //     availableStock - cartItem.quantity;
                                // if (remaining > 0) {
                                if (cartItem.quantity < availableStock) {
                                  ref.read(cartProvider.notifier).addQuantity(
                                        product.id,
                                        availableStock,
                                        isPendingEdit: isPendingEdit,
                                        existingQty: cartItem.quantity,
                                      );
                                }
                              },

                              onRemoveFromCart: () {
                                if (cartItem.quantity > 1) {
                                  ref
                                      .read(cartProvider.notifier)
                                      .removeQuantity(cartItem, ref,
                                          productId: product.id);
                                } else {
                                  ref.read(cartProvider.notifier).removeItem(
                                      cartItem, ref,
                                      productId: product.id);
                                }
                              },
                            );
                          },
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 2,
                            mainAxisSpacing: 2,
                            childAspectRatio: 0.78,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ));
  }
}

class FilterChipsBar extends ConsumerWidget {
  const FilterChipsBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _FilterChipsBar();
  }
}

class _FilterChipsBar extends ConsumerWidget {
  const _FilterChipsBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    List<String> categories = ref.watch(categoryListProvider);
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          String selectedCategory = ref.watch(selectedCategoryProvider);
          final isSelected = categories[index] == selectedCategory;
          return GestureDetector(
            onTap: () => ref.read(selectedCategoryProvider.notifier).state =
                categories[index],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.grey.shade600 : Colors.white,
                borderRadius: BorderRadius.circular(BORDER_RADIUS),
              ),
              child: Text(
                categories[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

Future<bool> _confirmExitIfCartNotEmpty(
  BuildContext context,
  WidgetRef ref,
) async {
  final cartItems = ref.read(cartProvider);

  if (cartItems.isEmpty) return true;

  final shouldExit = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        shape: const ContinuousRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        backgroundColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.info_outline,
              color: AppTheme.AppPrimaryColor,
              size: 32,
            ),
            const SizedBox(height: 14),
            const Text(
              'Discard Cart?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            Divider(),
            Text(
              'Items in your cart will be deleted.',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.gray3Color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.AppPrimaryColor,
                  ),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.AppPrimaryColor,
                  ),
                  child: const Text('Discard'),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  if (shouldExit == true) {
    ref.read(cartProvider.notifier).clearCart();
  }

  return shouldExit ?? false;
}
