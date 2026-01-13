import 'package:cloud_firestore/cloud_firestore.dart';

class SaleItems {
  final String productId;
  final String categoryName;
  final String productName;
  final int quantity;
  final double price;
  final double total;

  SaleItems({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.total,
    required this.categoryName,
  });

  factory SaleItems.fromMap(Map<String, dynamic> map) {
    return SaleItems(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      quantity: map['quantity'] ?? 0,
      price: (map['price'] ?? 0).toDouble(),
      total: (map['total'] ?? 0).toDouble(),
      categoryName: map['categoryName'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'price': price,
      'total': total,
      'categoryName': categoryName,
    };
  }
}

class Invoice {
  final String invoiceId;
  final String date;
  final String customerId;
  final String salesmanId;
  final Timestamp createdAt;
  final Timestamp? updatedAt;
  final double dues;
  final double paidAmount;
  final double orderTotal;
  final String? customerName;
  final List<SaleItems>? items;
  final double? subTotal;
  final double? discount;
  final double? oldDues;

  Invoice({
    required this.invoiceId,
    required this.date,
    required this.customerId,
    required this.salesmanId,
    required this.createdAt,
    this.updatedAt,
    required this.dues,
    required this.paidAmount,
    required this.orderTotal,
    this.customerName,
    this.items,
    this.subTotal,
    this.discount,
    this.oldDues,
  });

  factory Invoice.fromMap(Map<String, dynamic> data) => Invoice(
        invoiceId: data['invoiceId'],
        date: data['date'],
        customerId: data['customerId'],
        salesmanId: data['salesmanId'],
        createdAt: data['createdAt'],
        updatedAt: data['updatedAt'],
        dues: data['dues'].toDouble(),
        paidAmount: data['paidAmount'].toDouble(),
        orderTotal: data['orderTotal'].toDouble(),
        customerName: data['customerName'],
        items: List<SaleItems>.from(
          data['items'] ?? [],
        ),
        subTotal: data['subTotal']?.toDouble(),
        discount: data['discount']?.toDouble(),
        oldDues: data['oldDues']?.toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'invoiceId': invoiceId,
        'date': date,
        'customerId': customerId,
        'salesmanId': salesmanId,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'dues': dues,
        'paidAmount': paidAmount,
        'orderTotal': orderTotal,
        'customerName': customerName,
      };
}

class PrintInvoice extends Invoice {
  PrintInvoice({
    required String invoiceId,
    required String date,
    required String customerId,
    required String salesmanId,
    required Timestamp createdAt,
    Timestamp? updatedAt,
    required double dues,
    required double paidAmount,
    required double orderTotal,
    String? customerName,
    List<SaleItems>? items,
    double? subTotal,
    double? discount,
    double? oldDues,
  }) : super(
          invoiceId: invoiceId,
          date: date,
          customerId: customerId,
          salesmanId: salesmanId,
          createdAt: createdAt,
          updatedAt: updatedAt,
          dues: dues,
          paidAmount: paidAmount,
          orderTotal: orderTotal,
          customerName: customerName,
          items: items,
          subTotal: subTotal,
          discount: discount,
          oldDues: oldDues,
        );
}
