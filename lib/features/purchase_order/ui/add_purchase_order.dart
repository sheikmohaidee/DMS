import 'package:beez_dms/features/products/provider/product_provider.dart';
import 'package:beez_dms/shared/widgets/appbar_widget.dart';
import 'package:beez_dms/shared/widgets/button_widget.dart';
import 'package:beez_dms/shared/widgets/image_memory_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beez_dms/features/products/models/product_model.dart';
import 'package:searchfield/searchfield.dart';
import '../provider/purchase_order_proviider.dart';

class AddPurchaseOrder extends ConsumerStatefulWidget {
  final Product? product;
  const AddPurchaseOrder({this.product, super.key});

  @override
  ConsumerState<AddPurchaseOrder> createState() => _AddPurchaseOrderState();
}

class _AddPurchaseOrderState extends ConsumerState<AddPurchaseOrder> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _buyingPriceController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _newStockController;
  final TextEditingController _vendorController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _buyingPriceController = TextEditingController();
    _sellingPriceController =
        TextEditingController(text: widget.product?.price.toString() ?? '');
    _newStockController = TextEditingController();
  }

  @override
  void dispose() {
    _buyingPriceController.dispose();
    _sellingPriceController.dispose();
    _newStockController.dispose();
    _vendorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = 'Add Purchase Order';
    return Scaffold(
      appBar: AppBarWidget(title: title),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: ImageMemoryWidget(
                        image: widget.product!.image,
                        radius: 10,
                        height: 90,
                        width: 90,
                        name: widget.product!.name,
                        whiteBackground: true,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.product!.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.product!.category,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Current Price:",
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      "${widget.product!.price}",
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "In-Stocks:",
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      "${widget.product!.stock}",
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Divider(),
                TextFormField(
                  controller: _buyingPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Buying Price'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter buying price';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _sellingPriceController,
                  decoration: const InputDecoration(labelText: 'Selling Price'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter selling price';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Please enter valid selling price';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _newStockController,
                  decoration: const InputDecoration(labelText: 'New Stock'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter new stock quantity';
                    }
                    if (int.tryParse(value) == null) {
                      return 'Please enter valid quantity';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: SearchField(
                    controller: _vendorController,
                    hint: 'Search vendor or add new vendor',
                    maxSuggestionsInViewPort: 6,
                    itemHeight: 40,
                    validator: (value) {
                      if (_vendorController.text.isEmpty) {
                        return 'Please enter vendor name';
                      }
                      return null;
                    },
                    onSaved: (value) {},
                    suggestions: ref
                        .watch(vendorListProvider)
                        .map((e) => SearchFieldListItem(e,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Text(e),
                            )))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 20),
                _isLoading
                    ? const CircularProgressIndicator()
                    : ButtonWidget(
                        context,
                        onPressed: _savePurchaseOrder,
                        text: 'Add Purchase Order',    
                          isEnabled:true,                    
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _savePurchaseOrder() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final venderName = _vendorController.text.trim();
        final purchasePrice = double.parse(_buyingPriceController.text.trim());
        final sellingPrice = double.parse(_sellingPriceController.text.trim());
        final newQty = int.parse(_newStockController.text.trim());

        final newStock = widget.product!.stock + newQty;

        ref.read(purchaseOrderRepositoryProvider).addPurchaseOrder(
              vendorName: venderName,
              productId: widget.product!.id,
              qtyInStock: widget.product!.stock,
              currentPrice: widget.product!.price,
              purchasePrice: purchasePrice,
              sellingPrice: sellingPrice,
              newQty: newQty,
            );

        ref.read(productRepositoryProvider).updateProduct(
              Product(
                  id: widget.product!.id,
                  name: widget.product!.name,
                  description: widget.product!.description,
                  price: sellingPrice,
                  stock: newStock,
                  category: widget.product!.category,
                  createdAt: widget.product!.createdAt,
                  image: widget.product!.image,
                  bulkQuantity: widget.product!.bulkQuantity,
                  unit: widget.product!.unit),
            );

        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }
}
