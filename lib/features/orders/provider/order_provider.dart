import 'package:beez_dms/app/providers.dart';
import 'package:beez_dms/core/utils/const.dart';
import 'package:beez_dms/features/orders/models/order_model.dart' as order_models; 
import 'package:beez_dms/features/users/provder/user_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

// Collection name for orders
const String COLLECTION_ORDERS = 'orders';

/// Stream provider for all orders
final ordersStreamProvider = StreamProvider<List<order_models.Order>>((ref) {
  final firestore = ref.read(firestoreProvider);
  final user = ref.watch(userProvider);

  if (user == null) {
    return Stream.value([]);
  }

  Query query = firestore.collection(COLLECTION_ORDERS);

  // Admin sees all orders, salesmen see only their orders
  if (user.role != 'admin') {
    query = query.where('salesmanId', isEqualTo: user.userId);
  }

  return query
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) =>
          snapshot.docs.map((doc) => order_models.Order.fromMap(doc.data() as Map<String, dynamic>)).toList());
});

/// Provider for pending orders only
final pendingOrdersProvider = Provider<List<order_models.Order>>((ref) {
  final orders = ref.watch(ordersStreamProvider).asData?.value ?? [];
  return orders.where((order) => order.orderStatus == order_models.OrderStatus.pending).toList();
});

/// Provider for dispatched orders only
final dispatchedOrdersProvider = Provider<List<order_models.Order>>((ref) {
  final orders = ref.watch(ordersStreamProvider).asData?.value ?? [];
  return orders.where((order) => order.orderStatus == order_models.OrderStatus.dispatched).toList();
});

/// Provider for completed orders only
final completedOrdersProvider = Provider<List<order_models.Order>>((ref) {
  final orders = ref.watch(ordersStreamProvider).asData?.value ?? [];
  return orders.where((order) => order.orderStatus == order_models.OrderStatus.completed).toList();
});

/// Provider for orders by customer ID
final ordersByCustomerProvider = StreamProvider.family<List<order_models.Order>, String>((ref, customerId) {
  final firestore = ref.read(firestoreProvider);
  
  return firestore
      .collection(COLLECTION_ORDERS)
      .where('customerId', isEqualTo: customerId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) =>
          snapshot.docs.map((doc) => order_models.Order.fromMap(doc.data() as Map<String, dynamic>)).toList());
});

/// Provider for a single order by ID
final orderByIdProvider = StreamProvider.family<order_models.Order?, String>((ref, orderId) {
  final firestore = ref.read(firestoreProvider);
  
  return firestore
      .collection(COLLECTION_ORDERS)
      .where('orderId', isEqualTo: orderId)
      .limit(1)
      .snapshots()
      .map((snapshot) {
        if (snapshot.docs.isEmpty) return null;
        return order_models.Order.fromMap(snapshot.docs.first.data() as Map<String, dynamic>);
      });
});

/// Order repository for CRUD operations
class OrderRepository {
  final FirebaseFirestore _firestore;

  OrderRepository(this._firestore);

  /// Create a new order with Pending status
  Future<String> createOrder(order_models.Order order) async {
    try {
      final orderId = const Uuid().v4();
      final now = Timestamp.now();
      
      final newOrder = order.copyWith(
        orderId: orderId,
        orderStatus: order_models.OrderStatus.pending,
        boardTime: now,
        pendingTime: now,
        createdAt: now,
        updatedAt: now,
      );

      await _firestore
          .collection(COLLECTION_ORDERS)
          .doc(orderId)
          .set(newOrder.toMap());

      return orderId;
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  /// Update order status to Dispatched
  Future<void> markAsDispatched(String orderId) async {
    try {
      await _firestore
          .collection(COLLECTION_ORDERS)
          .doc(orderId)
          .update({
        'orderStatus': order_models.OrderStatus.dispatched.name,
        'dispatchTime': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to mark order as dispatched: $e');
    }
  }

  /// Update order status to Completed and generate invoice
  Future<void> markAsCompleted(String orderId, {String? billNo}) async {
    try {
      final updateData = {
        'orderStatus': order_models.OrderStatus.completed.name,
        'completedTime': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      };

      if (billNo != null) {
        updateData['billNo'] = billNo;
      }

      await _firestore
          .collection(COLLECTION_ORDERS)
          .doc(orderId)
          .update(updateData);
    } catch (e) {
      throw Exception('Failed to mark order as completed: $e');
    }
  }

  /// Update order details
  Future<void> updateOrder(order_models.Order order) async {
    try {
      await _firestore
          .collection(COLLECTION_ORDERS)
          .doc(order.orderId)
          .update(order.copyWith(updatedAt: Timestamp.now()).toMap());
    } catch (e) {
      throw Exception('Failed to update order: $e');
    }
  }

  /// Delete an order
  Future<void> deleteOrder(String orderId) async {
    try {
      await _firestore
          .collection(COLLECTION_ORDERS)
          .doc(orderId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete order: $e');
    }
  }

  /// Get today's orders count by salesman
  Future<int> getTodayOrdersCount(String salesmanId) async {
    try {
      final startOfDay = DateTime.now().copyWith(
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0,
      );
      
      final snapshot = await _firestore
          .collection(COLLECTION_ORDERS)
          .where('salesmanId', isEqualTo: salesmanId)
          .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .get();

      return snapshot.docs.length;
    } catch (e) {
      throw Exception('Failed to get today\'s orders count: $e');
    }
  }

  /// Get pending orders for a salesman
  Future<List<order_models.Order>> getPendingOrders(String salesmanId) async {
    try {
      final snapshot = await _firestore
          .collection(COLLECTION_ORDERS)
          .where('salesmanId', isEqualTo: salesmanId)
          .where('orderStatus', isEqualTo: order_models.OrderStatus.pending.name)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => order_models.Order.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to get pending orders: $e');
    }
  }
}

/// Provider for OrderRepository
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  final firestore = ref.read(firestoreProvider);
  return OrderRepository(firestore);
});

/// Dashboard data model for new order lifecycle
class OrderDashboardModel {
  final int totalOrders;
  final int pendingOrders;
  final int dispatchedOrders;
  final int completedOrders;
  final double totalSales;
  final double cashPayments;
  final double upiPayments;
  final double pendingPayments;
  final int shopsVisited;
  final List<order_models.Order> allOrders;

  OrderDashboardModel({
    required this.totalOrders,
    required this.pendingOrders,
    required this.dispatchedOrders,
    required this.completedOrders,
    required this.totalSales,
    required this.cashPayments,
    required this.upiPayments,
    required this.pendingPayments,
    required this.shopsVisited,
    required this.allOrders,
  });

  factory OrderDashboardModel.empty() => OrderDashboardModel(
        totalOrders: 0,
        pendingOrders: 0,
        dispatchedOrders: 0,
        completedOrders: 0,
        totalSales: 0,
        cashPayments: 0,
        upiPayments: 0,
        pendingPayments: 0,
        shopsVisited: 0,
        allOrders: [],
      );
}

/// Provider for order dashboard data
final orderDashboardProvider = Provider<OrderDashboardModel>((ref) {
  try {
    final allOrders = ref.watch(ordersStreamProvider).asData?.value ?? [];
    final today = DateTime.now();
    
    final todaysOrders = allOrders.where((order) {
      final orderDate = order.createdAt.toDate();
      return orderDate.year == today.year &&
          orderDate.month == today.month &&
          orderDate.day == today.day;
    }).toList();

    final pendingCount = todaysOrders
        .where((order) => order.orderStatus == order_models.OrderStatus.pending)
        .length;

    final dispatchedCount = todaysOrders
        .where((order) => order.orderStatus == order_models.OrderStatus.dispatched)
        .length;

    final completedOrders = todaysOrders
        .where((order) => order.orderStatus == order_models.OrderStatus.completed)
        .toList();

    final totalSales = completedOrders.fold<double>(
        0.0, (sum, order) => sum + (order.paidAmount ?? order.totalAmount));

    final cashPayments = completedOrders.fold<double>(0.0, (sum, order) {
      if (order.paymentMode.toLowerCase() == 'cash') {
        return sum + (order.paidAmount ?? 0.0);
      }
      if (order.splitPayments != null) {
        return sum +
            order.splitPayments!
                .where((p) => p.paymentMode.toLowerCase() == 'cash')
                .fold(0.0, (s, p) => s + p.amount);
      }
      return sum;
    });

    final upiPayments = completedOrders.fold<double>(0.0, (sum, order) {
      if (order.paymentMode.toLowerCase() == 'upi') {
        return sum + (order.paidAmount ?? 0.0);
      }
      if (order.splitPayments != null) {
        return sum +
            order.splitPayments!
                .where((p) => p.paymentMode.toLowerCase() == 'upi')
                .fold(0.0, (s, p) => s + p.amount);
      }
      return sum;
    });

    final pendingPayments = todaysOrders
        .where((order) => order.orderStatus == order_models.OrderStatus.pending)
        .fold<double>(0.0, (sum, order) => sum + order.totalAmount);

    final shopsVisited =
        todaysOrders.map((order) => order.customerId).toSet().length;

    return OrderDashboardModel(
      totalOrders: todaysOrders.length,
      pendingOrders: pendingCount,
      dispatchedOrders: dispatchedCount,
      completedOrders: completedOrders.length,
      totalSales: totalSales,
      cashPayments: cashPayments,
      upiPayments: upiPayments,
      pendingPayments: pendingPayments,
      shopsVisited: shopsVisited,
      allOrders: todaysOrders,
    );
  } catch (e) {
    return OrderDashboardModel.empty();
  }
});
