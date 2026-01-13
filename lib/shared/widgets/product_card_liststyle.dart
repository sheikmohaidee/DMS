// ignore_for_file: non_constant_identifier_names

import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/cart/models/cart_item_model.dart';
import 'package:beez_dms/features/products/models/product_model.dart';
import 'package:beez_dms/shared/widgets/image_memory_widget.dart';
import 'package:beez_dms/theme/app_theme.dart';
import 'package:flutter/material.dart';

Widget ProductCardLstStyleWidget(
  BuildContext context, {
  required Product product,
  ValueGetter? onTap,
  ValueGetter? onLongPress,
  ValueGetter? onEdit,
  ValueGetter? onDelete,
  required bool trailing,
  CartItem? cartItem,
}) {
  return Card(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BORDER_RADIUS)),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      onLongPress: onLongPress,
      onTap: onTap,
      leading: ImageMemoryWidget(
        image: product.image,
        radius: 50,
        height: 50,
        width: 50,
        name: product.name,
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
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ],
      ),
      trailing: trailing
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: onTap,
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: onDelete,
                ),
              ],
            )
          : cartItem!.quantity > 0
              ? Chip(
                  label: Text(
                    '${cartItem.quantity}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: AppTheme.productCardButtonActiveColor,
                  visualDensity: VisualDensity.compact,
                )
              : null,
    ),
  );
}
