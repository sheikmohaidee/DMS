import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/features/cart/models/cart_item_model.dart';
import 'package:beez_dms/features/cart/ui/cart_icon.dart';
import 'package:beez_dms/features/cart/provider/cart_provider.dart';
import 'package:beez_dms/features/products/provider/product_provider.dart';
import 'package:beez_dms/features/products/ui/sale_products_screen.dart';
import 'package:beez_dms/features/sales/provider/sale_provider.dart';
import 'package:beez_dms/shared/widgets/landing_screen.dart';
import 'package:beez_dms/shared/widgets/product_card_liststyle.dart';
import 'package:beez_dms/shared/widgets/search_bar_widget.dart';
import 'package:beez_dms/shared/widgets/appbar_background.dart';
import 'package:beez_dms/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beez_dms/features/products/models/product_model.dart';

class LoadProductScreen extends ConsumerStatefulWidget {
  const LoadProductScreen({super.key});

  @override
  ConsumerState<LoadProductScreen> createState() => _LoadProductScreenState();
}

class _LoadProductScreenState extends ConsumerState<LoadProductScreen> {
  final searchController = TextEditingController();
  final searchQueryProvider = StateProvider<String>((ref) => '');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(appContextNotifier.notifier)
          .setContext(AppContext.salesman.name);
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsStream = ref.watch(productRepositoryProvider).watchProducts();
    final cartItems = ref.watch(cartProvider);
    return Scaffold(
      body: Stack(
        children: [
          AppBarBackGround(context, 220),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeaderSection(
                  trailing: cartItems.isEmpty
                      ? IconButton(
                          onPressed: () => _navigateToLandngScreen(context),
                          icon: const Icon(
                            Icons.home,
                            color: Colors.white70,
                          ))
                      : const CartIcon(
                          color: Colors.white70,
                        )),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
                child: SearchBarWidget(
                  onTap: () {},
                  onChanged: (value) {
                    ref.read(searchQueryProvider.notifier).state = value;
                  },
                  controller: searchController,
                  isSearch: false,
                  searchText: searchController.text,
                  onCancel: onCancel,
                  placeholder: 'Search for "products"',
                ),
              ),
              Padding(
                  padding: const EdgeInsets.only(left: 10, top: 20, bottom: 10),
                  child: Text('Categories', style: AppTheme.TitleTextStyle)),
              FilterChipsBar(),
              SizedBox(height: 10),
              Expanded(
                child: StreamBuilder<List<Product>>(
                  stream: productsStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error: ${snapshot.error}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: 'Loading products...',
                        ),
                      );
                    }

                    final products = snapshot.data!;
                    if (products.isEmpty) {
                      return const Center(
                        child: Text(
                          'No products found',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }
                    final searchQuery = ref.watch(searchQueryProvider);

                    final filteredProducts = products
                        .where((product) => product.name
                            .toLowerCase()
                            .contains(searchQuery.toLowerCase()))
                        .toList();

                    String selectedCategory =
                        ref.watch(selectedCategoryProvider);
                    final categoriesProducts = filteredProducts
                        .where((e) => e.category == selectedCategory)
                        .toList();

                    return ListView.separated(
                      padding: EdgeInsets.zero,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemCount: categoriesProducts.length,
                      itemBuilder: (context, index) {
                        final product = categoriesProducts[index];
                        final cartItem = ref
                            .read(cartProvider.notifier)
                            .getCartItemById(product.id, ref);
                        return ProductCardLstStyleWidget(context,
                            product: product, cartItem: cartItem!, onTap: () {
                          ref.read(cartProvider.notifier).addItem(
                                CartItem(
                                  productId: product.id,
                                  name: product.name,
                                  categoryName: product.category,
                                  price: product.price,
                                  image: product.image,
                                ),
                              );
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(const SnackBar(
                              content: Text('Added to cart'),
                              duration: Duration(milliseconds: 500),
                            ));
                        }, onLongPress: () {
                          bulkUploadPopup(product, cartItem, ref, true);
                        }, trailing: false);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void onCancel() {
    ref.read(searchQueryProvider.notifier).state = '';
    searchController.clear();
  }

  void _navigateToLandngScreen(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LandingScreen()),
      (Route<dynamic> route) => false,
    );
  }
}

Future<void> bulkUploadPopup(Product product, CartItem? cartItem, WidgetRef ref,
    bool isLoadProduct) async {
  final bulkQuantityController = TextEditingController();
  showDialog<bool>(
    context: ref.context,
    builder: (context) {
      bulkQuantityController.text =
          cartItem!.quantity > 0 ? cartItem.quantity.toString() : '';
      return AlertDialog(
        // Use a different shape for a more "cut-off" look
        shape: const ContinuousRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        backgroundColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),

        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isLoadProduct ? 'Load bulk qty' : 'Add bulk qty',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            Divider(),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(product.name, style: AppTheme.TitleTextStyle),
            const SizedBox(height: 10),
            TextField(
              controller: bulkQuantityController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Enter Quantity',
                hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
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
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            style:
                TextButton.styleFrom(foregroundColor: AppTheme.AppPrimaryColor),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final qty = int.tryParse(bulkQuantityController.text) ?? 0;

              if (qty <= 0) {
                Navigator.of(context).pop();
                return;
              }
              ref.read(cartProvider.notifier).deleteItem(product.id);
              ref.read(cartProvider.notifier).addItem(
                    CartItem(
                      productId: product.id,
                      name: product.name,
                      categoryName: product.category,
                      price: product.price,
                      image: product.image,
                      quantity: qty,
                      taxes: product.taxes,
                    ),
                  );

              Navigator.of(context).pop();
            },
            style:
                TextButton.styleFrom(foregroundColor: AppTheme.AppPrimaryColor),
            child: const Text('Confirm'),
          ),
        ],
      );
    },
  );
}
