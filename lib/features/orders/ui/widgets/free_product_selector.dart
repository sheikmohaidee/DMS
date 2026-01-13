import 'package:beez_dms/features/products/models/product_model.dart';
import 'package:beez_dms/shared/widgets/product_list_view_widget.dart';
import 'package:flutter/material.dart';

/// Modal bottom sheet for selecting free products
class FreeProductSelector extends StatefulWidget {
  final List<Product> products;
  final Map<String, int> selectedQuantities;
  final Function(Map<String, int>) onSave;

  const FreeProductSelector({
    super.key,
    required this.products,
    required this.selectedQuantities,
    required this.onSave,
  });

  @override
  State<FreeProductSelector> createState() => _FreeProductSelectorState();
}

class _FreeProductSelectorState extends State<FreeProductSelector> {
  late Map<String, int> _quantities;

  @override
  void initState() {
    super.initState();
    _quantities = Map.from(widget.selectedQuantities);
  }

  @override
  Widget build(BuildContext context) {
    final totalFreeItems = _quantities.values.fold(0, (sum, qty) => sum + qty);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.card_giftcard, color: Colors.green, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add Free Products',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (totalFreeItems > 0)
                        Text(
                          '$totalFreeItems item(s) selected',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.green,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close),
                ),
              ],
            ),
          ),

          // Info banner
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12),
            margin: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.green.shade700, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Free products will appear on the invoice with ₹0 price',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.green.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Products list
          Expanded(
            child: ProductListView(
              products: widget.products,
              selectedQuantities: _quantities,
              onQuantityChanged: (product, quantity) {
                setState(() {
                  if (quantity > 0) {
                    _quantities[product.id] = quantity;
                  } else {
                    _quantities.remove(product.id);
                  }
                });
              },
              isFreeProduct: true,
            ),
          ),

          // Bottom action buttons
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            child: Row(
              children: [
                if (_quantities.isNotEmpty)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _quantities.clear();
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.red),
                      ),
                      child: Text(
                        'Clear All',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                if (_quantities.isNotEmpty) SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onSave(_quantities);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      _quantities.isEmpty ? 'Close' : 'Add Free Products',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
