import 'package:cloud_firestore/cloud_firestore.dart';

class PurchaseOrder {
  final String id;
  final String vendorName;
  final String productId;
  final int qtyInStock;
  final double currentPrice;
  final double purchasePrice;
  final double sellingPrice;
  final int newQty;
  final Timestamp createdAt;
  final String poNumber;

  PurchaseOrder({
    required this.id,
    required this.vendorName,
    required this.productId,
    required this.qtyInStock,
    required this.currentPrice,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.newQty,
    required this.createdAt,
    required this.poNumber,
  });

  factory PurchaseOrder.fromMap(Map<String, dynamic> data) {
    return PurchaseOrder(
      id: data['id'] ?? '',
      vendorName: data['vendorName'] ?? '',
      productId: data['productId'] ?? '',
      qtyInStock: data['qtyInStock']?.toInt() ?? 0,
      currentPrice: data['currentPrice']?.toDouble() ?? 0.0,
      purchasePrice: data['purchasePrice']?.toDouble() ?? 0.0,
      sellingPrice: data['sellingPrice']?.toDouble() ?? 0.0,
      newQty: data['newQty']?.toInt() ?? 0,
      createdAt: data['createdAt'] ?? Timestamp.now(),
      poNumber: data['poNumber'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vendorName': vendorName,
      'productId': productId,
      'qtyInStock': qtyInStock,
      'currentPrice': currentPrice,
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'newQty': newQty,
      'createdAt': createdAt,
      'poNumber': poNumber,
    };
  }
}
