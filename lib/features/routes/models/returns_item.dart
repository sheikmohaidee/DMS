class ReturnsItem {
  String itemId;
  String productId;
  int quantity;

  ReturnsItem({
    required this.itemId,
    required this.productId,
    required this.quantity,
  });

  factory ReturnsItem.fromJson(Map<String, dynamic> json) => ReturnsItem(
        itemId: json['itemId'],
        productId: json['productId'],
        quantity: json['quantity'],
      );

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'productId': productId,
        'quantity': quantity,
      };
}
