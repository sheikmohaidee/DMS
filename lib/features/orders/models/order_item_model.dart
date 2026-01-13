import 'package:beez_dms/features/products/models/product_model.dart';

/// Represents an item in an order
/// Can be either a paid product or a free product
class OrderItem {
  final String productId;
  final String productName;
  final String categoryName;
  final double unitPrice;
  final int quantity;
  final bool isFreeProduct;
  final List<Taxes> taxes;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.categoryName,
    required this.unitPrice,
    required this.quantity,
    this.isFreeProduct = false,
    this.taxes = const [],
  });

  /// Total price for this line item
  double get totalPrice => isFreeProduct ? 0.0 : (unitPrice * quantity);

  /// Total tax amount for this item
  double get totalTax {
    if (isFreeProduct) return 0.0;
    return taxes.fold(0.0, (sum, tax) => sum + (totalPrice * tax.percentage / 100));
  }

  /// Create OrderItem from JSON
  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] ?? '',
      productName: json['productName'] ?? '',
      categoryName: json['categoryName'] ?? '',
      unitPrice: json['unitPrice'] != null 
          ? double.parse(json['unitPrice'].toString()) 
          : 0.0,
      quantity: json['quantity'] ?? 0,
      isFreeProduct: json['isFreeProduct'] ?? false,
      taxes: json.containsKey('taxes') && json['taxes'] != null
          ? List<Taxes>.from(json['taxes'].map((x) => Taxes.fromJson(x)))
          : [],
    );
  }

  /// Create OrderItem from Map (Firestore)
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      categoryName: map['categoryName'] ?? '',
      unitPrice: map['unitPrice'] != null 
          ? double.parse(map['unitPrice'].toString()) 
          : 0.0,
      quantity: map['quantity'] ?? 0,
      isFreeProduct: map['isFreeProduct'] ?? false,
      taxes: map.containsKey('taxes') && map['taxes'] != null
          ? List<Taxes>.from(map['taxes'].map((x) => Taxes.fromJson(x)))
          : [],
    );
  }

  /// Convert OrderItem to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'categoryName': categoryName,
      'unitPrice': isFreeProduct ? 0.0 : unitPrice,
      'quantity': quantity,
      'isFreeProduct': isFreeProduct,
      'taxes': taxes.map((tax) => tax.toMap()).toList(),
    };
  }

  /// Copy with method for creating modified instances
  OrderItem copyWith({
    String? productId,
    String? productName,
    String? categoryName,
    double? unitPrice,
    int? quantity,
    bool? isFreeProduct,
    List<Taxes>? taxes,
  }) {
    return OrderItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      categoryName: categoryName ?? this.categoryName,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      isFreeProduct: isFreeProduct ?? this.isFreeProduct,
      taxes: taxes ?? this.taxes,
    );
  }

  /// Empty/default OrderItem
  static final empty = OrderItem(
    productId: '',
    productName: '',
    categoryName: '',
    unitPrice: 0.0,
    quantity: 0,
    isFreeProduct: false,
    taxes: [],
  );
}
