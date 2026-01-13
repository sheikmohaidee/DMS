import 'package:beez_dms/app/app_context_provider.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/products/provider/product_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/delete_confirm_dialog.dart';
import 'package:beez_dms/shared/widgets/image_memory_widget.dart';
import 'package:beez_dms/shared/widgets/search_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beez_dms/features/products/models/product_model.dart';
import 'add_edit_product_screen.dart';

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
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
    const title = 'Products';
    return Scaffold(
      appBar: AppBarWidget(
        title: title, 
        isVisibleAddButton: true,
         onAddPressed: () => _navigateToAddScreen(context),
         ),
      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.only(left: 12, right: 12, top: 12, bottom: 4),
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
                final searchQuery = ref.watch(searchQueryProvider);

                final filteredProducts = products
                    .where((product) => product.name
                        .toLowerCase()
                        .contains(searchQuery.toLowerCase()))
                    .toList();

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

                return ListView.separated(
                  itemCount: filteredProducts.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 2),
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      onTap: () {
                        return;
                      },
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8.0),
                        child: ImageMemoryWidget(
                          image: product.image,
                          radius: 50,
                          height: 50,
                          width: 50,
                          name: product.name,
                          whiteBackground: true,
                        ),
                      ),
                      title: Text(
                        product.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 2),
                          Text(
                            product.category,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$CURRENCY${product.price.toStringAsFixed(2)} | in-stock: ${product.stock}',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () =>
                                _navigateToEditScreen(context, product),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => deleteCofirmDialog(
                                context,
                                product.name,
                                product.category,
                                () => _deleteProduct(ref, product.id, context)),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      
    );
  }

  void onCancel() {
    ref.read(searchQueryProvider.notifier).state = '';
    searchController.clear();
  }

  void _navigateToAddScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditProductScreen(),
      ),
    );
  }

  void _navigateToEditScreen(BuildContext context, Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditProductScreen(product: product),
      ),
    );
  }

  Future<void> _deleteProduct(
      WidgetRef ref, String productId, BuildContext context) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(productRepositoryProvider).deleteProduct(productId);
      Navigator.of(context).pop();
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Product deleted successfully')),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(content: Text('Failed to delete product: $e')),
      );
    }
  }
}
