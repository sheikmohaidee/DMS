class RouteInventory {
  final String productId;
  final int loadedQty;
  int soldQty;
  final int returnedQty;
  int closingQty;

  RouteInventory({
    required this.productId,
    required this.loadedQty,
    required this.soldQty,
    required this.returnedQty,
    required this.closingQty,
  });

  factory RouteInventory.fromJson(Map<String, dynamic> json) {
    return RouteInventory(
      productId: json['productId'],
      loadedQty: json['loadedQty'],
      soldQty: json['soldQty'],
      returnedQty: json['returnedQty'],
      closingQty: json['closingQty'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'loadedQty': loadedQty,
      'soldQty': soldQty,
      'returnedQty': returnedQty,
      'closingQty': closingQty,
    };
  }
}
