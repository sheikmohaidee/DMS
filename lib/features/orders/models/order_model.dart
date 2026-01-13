import 'package:beez_dms/features/orders/models/order_item_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Order status enum for lifecycle tracking
enum OrderStatus {
  pending,    // Order taken, not yet dispatched
  dispatched, // Order dispatched for delivery
  completed,  // Order delivered and completed
}

/// Split payment model for multiple payment modes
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
      paymentMode: json['paymentMode'] ?? '',
      paidAt: json['paidAt'] ?? Timestamp.now(),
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

/// Main Order model representing the complete order lifecycle
class Order {
  final String orderId;
  final String customerId;
  final String customerName;
  final String salesmanId;
  final String routeId;
  
  // Order status and lifecycle
  final OrderStatus orderStatus;
  
  // Automatic time tracking (non-editable)
  final Timestamp boardTime;      // When order was first taken
  final Timestamp pendingTime;    // When order was saved as pending
  final Timestamp? dispatchTime;  // When order was dispatched
  final Timestamp? completedTime; // When order was completed/delivered
  
  // Financial details
  final double totalAmount;
  final double? paidAmount;
  final double? discount;
  final double? subTotal;
  final double? taxAmount;
  final double? dues;
  final double? oldDues;
  
  // Payment details
  final String paymentMode;
  final List<SplitPayment>? splitPayments;
  
  // Order items (paid and free)
  final List<OrderItem> items;
  
  // Metadata
  final String? billNo;
  final Timestamp createdAt;
  final Timestamp? updatedAt;

  Order({
    required this.orderId,
    required this.customerId,
    required this.customerName,
    required this.salesmanId,
    required this.routeId,
    required this.orderStatus,
    required this.boardTime,
    required this.pendingTime,
    this.dispatchTime,
    this.completedTime,
    required this.totalAmount,
    this.paidAmount,
    this.discount,
    this.subTotal,
    this.taxAmount,
    this.dues,
    this.oldDues,
    required this.paymentMode,
    this.splitPayments,
    required this.items,
    this.billNo,
    required this.createdAt,
    this.updatedAt,
  });

  /// Get only paid items
  List<OrderItem> get paidItems => 
      items.where((item) => !item.isFreeProduct).toList();

  /// Get only free items
  List<OrderItem> get freeItems => 
      items.where((item) => item.isFreeProduct).toList();

  /// Calculate total for paid items only
  double get paidItemsTotal => 
      paidItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Calculate total tax
  double get totalTaxAmount => 
      paidItems.fold(0.0, (sum, item) => sum + item.totalTax);

  /// Helper to safe parse Timestamp
  static Timestamp _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value;
    if (value is String) {
      try {
        return Timestamp.fromDate(DateTime.parse(value));
      } catch (e) {
        return Timestamp.now();
      }
    }
    return Timestamp.now();
  }

  /// Create Order from JSON
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderId: json['orderId'] ?? '',
      customerId: json['customerId'] ?? '',
      customerName: json['customerName'] ?? '',
      salesmanId: json['salesmanId'] ?? '',
      routeId: json['routeId'] ?? '',
      orderStatus: _parseOrderStatus(json['orderStatus']),
      boardTime: _parseTimestamp(json['boardTime']),
      pendingTime: _parseTimestamp(json['pendingTime']),
      dispatchTime: json['dispatchTime'] != null ? _parseTimestamp(json['dispatchTime']) : null,
      completedTime: json['completedTime'] != null ? _parseTimestamp(json['completedTime']) : null,
      totalAmount: json['totalAmount'] != null 
          ? double.parse(json['totalAmount'].toString()) 
          : 0.0,
      paidAmount: json.containsKey('paidAmount') && json['paidAmount'] != null
          ? double.parse(json['paidAmount'].toString())
          : null,
      discount: json.containsKey('discount') && json['discount'] != null
          ? double.parse(json['discount'].toString())
          : null,
      subTotal: json.containsKey('subTotal') && json['subTotal'] != null
          ? double.parse(json['subTotal'].toString())
          : null,
      taxAmount: json.containsKey('taxAmount') && json['taxAmount'] != null
          ? double.parse(json['taxAmount'].toString())
          : null,
      dues: json.containsKey('dues') && json['dues'] != null
          ? double.parse(json['dues'].toString())
          : null,
      oldDues: json.containsKey('oldDues') && json['oldDues'] != null
          ? double.parse(json['oldDues'].toString())
          : null,
      paymentMode: json['paymentMode'] ?? '',
      splitPayments: json.containsKey('splitPayments') && json['splitPayments'] != null
          ? List<SplitPayment>.from(
              json['splitPayments'].map((x) => SplitPayment.fromJson(x)))
          : null,
      items: json.containsKey('items') && json['items'] != null
          ? List<OrderItem>.from(
              json['items'].map((x) => OrderItem.fromJson(x)))
          : [],
      billNo: json['billNo'],
      createdAt: _parseTimestamp(json['createdAt']),
      updatedAt: json['updatedAt'] != null ? _parseTimestamp(json['updatedAt']) : null,
    );
  }

  /// Create Order from Map (Firestore)
  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      orderId: map['orderId'] ?? '',
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? '',
      salesmanId: map['salesmanId'] ?? '',
      routeId: map['routeId'] ?? '',
      orderStatus: _parseOrderStatus(map['orderStatus']),
      boardTime: _parseTimestamp(map['boardTime']),
      pendingTime: _parseTimestamp(map['pendingTime']),
      dispatchTime: map['dispatchTime'] != null ? _parseTimestamp(map['dispatchTime']) : null,
      completedTime: map['completedTime'] != null ? _parseTimestamp(map['completedTime']) : null,
      totalAmount: map['totalAmount'] != null 
          ? double.parse(map['totalAmount'].toString()) 
          : 0.0,
      paidAmount: map.containsKey('paidAmount') && map['paidAmount'] != null
          ? double.parse(map['paidAmount'].toString())
          : null,
      discount: map.containsKey('discount') && map['discount'] != null
          ? double.parse(map['discount'].toString())
          : null,
      subTotal: map.containsKey('subTotal') && map['subTotal'] != null
          ? double.parse(map['subTotal'].toString())
          : null,
      taxAmount: map.containsKey('taxAmount') && map['taxAmount'] != null
          ? double.parse(map['taxAmount'].toString())
          : null,
      dues: map.containsKey('dues') && map['dues'] != null
          ? double.parse(map['dues'].toString())
          : null,
      oldDues: map.containsKey('oldDues') && map['oldDues'] != null
          ? double.parse(map['oldDues'].toString())
          : null,
      paymentMode: map['paymentMode'] ?? '',
      splitPayments: map.containsKey('splitPayments') && map['splitPayments'] != null
          ? List<SplitPayment>.from(
              map['splitPayments'].map((x) => SplitPayment.fromJson(x)))
          : null,
      items: map.containsKey('items') && map['items'] != null
          ? List<OrderItem>.from(
              map['items'].map((x) => OrderItem.fromMap(x)))
          : [],
      billNo: map['billNo'],
      createdAt: _parseTimestamp(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? _parseTimestamp(map['updatedAt']) : null,
    );
  }

  /// Convert Order to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'customerId': customerId,
      'customerName': customerName,
      'salesmanId': salesmanId,
      'routeId': routeId,
      'orderStatus': orderStatus.name,
      'boardTime': boardTime,
      'pendingTime': pendingTime,
      'dispatchTime': dispatchTime,
      'completedTime': completedTime,
      'totalAmount': totalAmount,
      'paidAmount': paidAmount,
      'discount': discount,
      'subTotal': subTotal,
      'taxAmount': taxAmount,
      'dues': dues,
      'oldDues': oldDues,
      'paymentMode': paymentMode,
      'splitPayments': splitPayments?.map((x) => x.toMap()).toList(),
      'items': items.map((x) => x.toMap()).toList(),
      'billNo': billNo,
      'createdAt': createdAt,
      'updatedAt': updatedAt ?? Timestamp.now(),
    };
  }

  /// Helper to parse order status string to enum
  static OrderStatus _parseOrderStatus(dynamic status) {
    if (status == null) return OrderStatus.pending;
    
    if (status is OrderStatus) return status;
    
    final statusStr = status.toString().toLowerCase();
    switch (statusStr) {
      case 'pending':
        return OrderStatus.pending;
      case 'dispatched':
        return OrderStatus.dispatched;
      case 'completed':
        return OrderStatus.completed;
      default:
        return OrderStatus.pending;
    }
  }

  /// Copy with method for creating modified instances
  Order copyWith({
    String? orderId,
    String? customerId,
    String? customerName,
    String? salesmanId,
    String? routeId,
    OrderStatus? orderStatus,
    Timestamp? boardTime,
    Timestamp? pendingTime,
    Timestamp? dispatchTime,
    Timestamp? completedTime,
    double? totalAmount,
    double? paidAmount,
    double? discount,
    double? subTotal,
    double? taxAmount,
    double? dues,
    double? oldDues,
    String? paymentMode,
    List<SplitPayment>? splitPayments,
    List<OrderItem>? items,
    String? billNo,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return Order(
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      salesmanId: salesmanId ?? this.salesmanId,
      routeId: routeId ?? this.routeId,
      orderStatus: orderStatus ?? this.orderStatus,
      boardTime: boardTime ?? this.boardTime,
      pendingTime: pendingTime ?? this.pendingTime,
      dispatchTime: dispatchTime ?? this.dispatchTime,
      completedTime: completedTime ?? this.completedTime,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      discount: discount ?? this.discount,
      subTotal: subTotal ?? this.subTotal,
      taxAmount: taxAmount ?? this.taxAmount,
      dues: dues ?? this.dues,
      oldDues: oldDues ?? this.oldDues,
      paymentMode: paymentMode ?? this.paymentMode,
      splitPayments: splitPayments ?? this.splitPayments,
      items: items ?? this.items,
      billNo: billNo ?? this.billNo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Empty/default Order
  static final empty = Order(
    orderId: '',
    customerId: '',
    customerName: '',
    salesmanId: '',
    routeId: '',
    orderStatus: OrderStatus.pending,
    boardTime: Timestamp.now(),
    pendingTime: Timestamp.now(),
    totalAmount: 0.0,
    paymentMode: '',
    items: [],
    createdAt: Timestamp.now(),
  );
}
