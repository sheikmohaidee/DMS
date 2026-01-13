// ignore_for_file: non_constant_identifier_names

import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/cart/models/cart_item_model.dart';
import 'package:beez_dms/features/products/models/product_model.dart';
import 'package:beez_dms/shared/widgets/image_memory_widget.dart';
import 'package:beez_dms/theme/app_theme.dart';
import 'package:flutter/material.dart';

Widget ProductCardWidget(BuildContext context,
    {required Product product,
    required CartItem cartItem,
    required ValueGetter onTap,
    required ValueGetter onBulkAddToCart,
    required ValueGetter onAddToCart,
    required ValueGetter onRemoveFromCart,
    required ValueGetter onLongPress,
    int? routeInventoryStock}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    child: GestureDetector(
      onTap: () {
        onTap(); //  single add only
      },
      onLongPress: () {
        onLongPress();
      },
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(10),
        decoration: AppTheme.productCardDecoration,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ImageMemoryWidget(
              image: product.image,
              radius: 10,
              height: 100,
              width: double.infinity,
              name: product.name,
              boldInitials: true,
            ),
            Text(product.name,
                textAlign: TextAlign.center,
                style: AppTheme.productCardNameStyle),
            Text(
                routeInventoryStock != null
                    ? routeInventoryStock > 0
                        ? 'Stock: $routeInventoryStock'
                        : 'Out of stock'
                    : "Stock: ${product.stock}",
                style: AppTheme.productCardStockStyle),
            Text("$CURRENCY${product.price}",
                style: AppTheme.productCardPriceStyle),
            const SizedBox(height: 4),
            Container(
              height: 42,
              width: double.infinity,
              decoration: BoxDecoration(
                color: cartItem.quantity == 0
                    ? AppTheme.productCardButtonInactiveColor
                    : AppTheme.productCardButtonActiveColor,
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(16)),
              ),
              child: cartItem.quantity == 0
                  ? IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: onTap,
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: onRemoveFromCart,
                        ),
                        Text('${cartItem.quantity}',
                            style: AppTheme.productCardQuantityStyle),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: onAddToCart,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    ),
  );
}
