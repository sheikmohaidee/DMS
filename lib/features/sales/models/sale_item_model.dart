import 'package:beez_dms/features/cart/models/cart_item_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../products/models/product_model.dart';

class Sale {
    final String billNo; 

  final String saleId;
  final String routeId;
  final String salesmanId;
  final String customerId;
  final String customerName;
  final Timestamp createdAt;
  Timestamp? updatedAt;
  final String paymentMode;
  final double total;
  final List<SaleItem> items;
  final List<SaleItem> cancelledItems;
  final String status;
  final double? discount;
  final double? dues;
  final double? paidAmount;
  final double? subTotal;
  final double? oldDues;
  List<SplitPayment>? splitPayments; // Add the splitPayments field>
  final double? taxAmount;

  Sale(
      {
          required this.billNo, 

        required this.saleId,
      required this.routeId,
      required this.salesmanId,
      required this.customerId,
      required this.customerName,
      required this.createdAt,
      this.updatedAt,
      required this.paymentMode,
      required this.total,
      required this.items,
      required this.status,
      this.discount,
      this.dues,
      this.paidAmount,
      this.subTotal,
      this.oldDues,
      this.cancelledItems = const [],
      this.splitPayments,
      this.taxAmount});

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
    billNo: json['billNo'] ?? '', 
      saleId: json['saleId'],
      routeId: json['routeId'],
      salesmanId: json['salesmanId'],
      customerId: json['customerId'],
      customerName: json['customerName'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      paymentMode: json['paymentMode'],
      total: double.parse(json['total'].toString()),
      items: (json['items'] as List<dynamic>)
          .map((item) => SaleItem.fromJson(item))
          .toList(),
      cancelledItems: json.containsKey('cancelledItems')
          ? (json['cancelledItems'] as List<dynamic>)
              .map((item) => SaleItem.fromJson(item))
              .toList()
          : [],
      status: json['status'],
      discount: json.containsKey('discount')
          ? double.parse(json['discount'].toString())
          : 0.0,
      dues: json.containsKey('dues')
          ? double.parse(json['dues'].toString())
          : 0.0,
      paidAmount: json.containsKey('paidAmount')
          ? double.parse(json['paidAmount'].toString())
          : 0.0,
      subTotal: json.containsKey('subTotal')
          ? double.parse(json['subTotal'].toString())
          : 0.0,
      oldDues: json.containsKey('oldDues')
          ? double.parse(json['oldDues'].toString())
          : 0.0,
      splitPayments:
          json.containsKey('splitPayments') || json['splitPayments'] != null
              ? List<SplitPayment>.from(json['splitPayments']
                  .map((payment) => SplitPayment.fromJson(payment)))
              : [],
      taxAmount: json.containsKey('taxAmount')
          ? double.parse(json['taxAmount'].toString())
          : 0.0,
    );
  }

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      billNo: map['billNo'] ?? '',
      saleId: map['saleId'],
      routeId: map['routeId'],
      salesmanId: map['salesmanId'],
      customerId: map['customerId'],
      customerName: map['customerName'],
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
      paymentMode: map['paymentMode'],
      total: double.parse(map['total'].toString()),
      items: (map['items'] as List<dynamic>)
          .map((item) => SaleItem.fromMap(item))
          .toList(),
      cancelledItems: map.containsKey('cancelledItems')
          ? (map['cancelledItems'] as List<dynamic>)
              .map((item) => SaleItem.fromMap(item))
              .toList()
          : [],
      status: map['status'],
      discount: map.containsKey('discount')
          ? double.parse(map['discount'].toString())
          : 0.0,
      dues:
          map.containsKey('dues') ? double.parse(map['dues'].toString()) : 0.0,
      paidAmount: map.containsKey('paidAmount')
          ? double.parse(map['paidAmount'].toString())
          : 0.0,
      subTotal: map.containsKey('subTotal')
          ? double.parse(map['subTotal'].toString())
          : 0.0,
      oldDues: map.containsKey('oldDues')
          ? double.parse(map['oldDues'].toString())
          : 0.0,
      splitPayments:
          map.containsKey('splitPayments') || map['splitPayments'] != null
              ? List<SplitPayment>.from(map['splitPayments']
                  .map((payment) => SplitPayment.fromJson(payment)))
              : [],
      taxAmount: map.containsKey('taxAmount')
          ? double.parse(map['taxAmount'].toString())
          : 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
          'billNo': billNo,

      'saleId': saleId,
      'routeId': routeId,
      'salesmanId': salesmanId,
      'customerId': customerId,
      'customerName': customerName,
      'createdAt': createdAt,
      'paymentMode': paymentMode,
      'total': total,
      'items': items.map((item) => item.toMap()).toList(),
      'cancelledItems': cancelledItems.map((item) => item.toMap()).toList(),
      'status': status,
      'updatedAt': Timestamp.now(),
      'discount': discount,
      'dues': dues,
      'paidAmount': paidAmount,
      'subTotal': subTotal,
      'oldDues': oldDues,
      'splitPayments': splitPayments ?? [],
      'taxAmount': taxAmount,
    };
  }

  static Sale emptyModel = Sale(
      billNo: '',
      saleId: '',
      routeId: '',
      salesmanId: '',
      customerId: '',
      customerName: '',
      createdAt: Timestamp.now(),
      updatedAt: Timestamp.now(),
      paymentMode: '',
      total: 0,
      items: [],
      cancelledItems: [],
      status: '',
      discount: 0,
      dues: 0,
      paidAmount: 0,
      splitPayments: [],
      subTotal: 0,
      oldDues: 0,
      taxAmount: 0);
}

class SaleItem {
  final String categoryName;
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  CartItemStatus status;
  final List<Taxes> taxes;

  SaleItem({
    required this.categoryName,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    this.status = CartItemStatus.sold,
    this.taxes = const [],
  });

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    return SaleItem(
      categoryName: json['categoryName'],
      productId: json['productId'],
      productName: json['productName'],
      quantity: json['quantity'],
      price: double.parse(json['price'].toString()),
      status: json.containsKey('status')
          ? CartItemStatus.values.firstWhere(
              (e) => e.name == json['status'],
              orElse: () => CartItemStatus.sold,
            )
          : CartItemStatus.sold,
      taxes: json.containsKey('taxes')
          ? List<Taxes>.from(json['taxes'].map((x) => Taxes.fromJson(x)))
          : [],
    );
  }

  factory SaleItem.fromMap(Map<String, dynamic> map) {
    return SaleItem(
      categoryName: map['categoryName'],
      productId: map['productId'],
      productName: map['productName'],
      quantity: map['quantity'],
      price: double.parse(map['price'].toString()),
      status: map.containsKey('status')
          ? CartItemStatus.values.firstWhere(
              (e) => e.name == map['status'],
              orElse: () => CartItemStatus.sold,
            )
          : CartItemStatus.sold,
      taxes: map.containsKey('taxes')
          ? List<Taxes>.from(map['taxes'].map((x) => Taxes.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categoryName': categoryName,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'price': price,
      'status': status.name.toString(),
      'taxes': taxes.map((tax) => tax.toMap()).toList(),
    };
  }
}

class SplitPayment {
  final double amount;
  final String paymentMode;
  final Timestamp paidAt;

  SplitPayment({
    required this.amount,
    required this.paymentMode,
    required this.paidAt,
  });

  factory SplitPayment.fromJson(Map<String, dynamic> json) {
    return SplitPayment(
      amount: double.parse(json['amount'].toString()),
      paymentMode: json['paymentMode'],
      paidAt: json['paidAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'paymentMode': paymentMode,
      'paidAt': paidAt,
    };
  }
}
