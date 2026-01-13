import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/products/models/product_model.dart';
import 'package:beez_dms/shared/widgets/quantity_selector_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Callback for when product quantity changes
typedef OnProductQuantityChanged = void Function(Product product, int quantity);

/// Reusable product list view widget
/// Used across: Take Order, Deliver Order, Free Product selection
class ProductListView extends StatefulWidget {
  final List<Product> products;
  final Map<String, int> selectedQuantities;
  final OnProductQuantityChanged onQuantityChanged;
  final bool showImages;
  final bool isFreeProduct;

  const ProductListView({
    super.key,
    required this.products,
    required this.selectedQuantities,
    required this.onQuantityChanged,
    this.showImages = true,
    this.isFreeProduct = false,
  });

  @override
  State<ProductListView> createState() => _ProductListViewState();
}

class _ProductListViewState extends State<ProductListView> {
  @override
  Widget build(BuildContext context) {
    if (widget.products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No products available',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(16),
      itemCount: widget.products.length,
      separatorBuilder: (context, index) => Divider(height: 1),
      itemBuilder: (context, index) {
        final product = widget.products[index];
        final quantity = widget.selectedQuantities[product.id] ?? 0;

        return _ProductListItem(
          product: product,
          quantity: quantity,
          onQuantityChanged: (newQuantity) {
            widget.onQuantityChanged(product, newQuantity);
          },
          showImage: widget.showImages,
          isFreeProduct: widget.isFreeProduct,
        );
      },
    );
  }
}

/// Individual product list item
class _ProductListItem extends StatelessWidget {
  final Product product;
  final int quantity;
  final ValueChanged<int> onQuantityChanged;
  final bool showImage;
  final bool isFreeProduct;

  const _ProductListItem({
    required this.product,
    required this.quantity,
    required this.onQuantityChanged,
    required this.showImage,
    required this.isFreeProduct,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Row(
        children: [
          // Product image (optional)
          if (showImage && product.image.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: product.image,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey.shade200,
                  child: Icon(Icons.image, color: Colors.grey),
                ),
                errorWidget: (context, url, error) => Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey.shade200,
                  child: Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
            ),
            SizedBox(width: 12),
          ] else if (showImage) ...[
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.inventory_2, color: Colors.grey),
            ),
            SizedBox(width: 12),
          ],

          // Product details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      isFreeProduct
                          ? 'FREE'
                          : '$CURRENCY${product.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: isFreeProduct ? Colors.green : Colors.grey.shade700,
                        fontWeight: isFreeProduct ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    if (product.stock != null && product.stock! > 0) ...[
                      SizedBox(width: 8),
                      Text(
                        '• Stock: ${product.stock}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
                if (product.category.isNotEmpty) ...[
                  SizedBox(height: 2),
                  Text(
                    product.category,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ],
            ),
          ),

          SizedBox(width: 12),

          // Quantity selector
          QuantitySelector(
            quantity: quantity,
            onQuantityChanged: onQuantityChanged,
            minQuantity: 0,
            maxQuantity: product.stock,
            size: 36,
          ),
        ],
      ),
    );
  }
}
