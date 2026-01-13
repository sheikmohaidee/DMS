import 'package:flutter/material.dart';

/// Reusable quantity selector widget with +/- buttons
class QuantitySelector extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onQuantityChanged;
  final int minQuantity;
  final int? maxQuantity;
  final double size;

  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.onQuantityChanged,
    this.minQuantity = 0,
    this.maxQuantity,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Decrease button
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: Icon(
              Icons.remove,
              size: size * 0.5,
              color: quantity > minQuantity ? Colors.red : Colors.grey,
            ),
            onPressed: quantity > minQuantity
                ? () => onQuantityChanged(quantity - 1)
                : null,
          ),
        ),
        
        // Quantity display
        Container(
          width: size * 1.5,
          alignment: Alignment.center,
          child: Text(
            quantity.toString(),
            style: TextStyle(
              fontSize: size * 0.4,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        
        // Increase button
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: Icon(
              Icons.add,
              size: size * 0.5,
              color: (maxQuantity == null || quantity < maxQuantity!)
                  ? Colors.green
                  : Colors.grey,
            ),
            onPressed: (maxQuantity == null || quantity < maxQuantity!)
                ? () => onQuantityChanged(quantity + 1)
                : null,
          ),
        ),
      ],
    );
  }
}
